import("lib.detect.find_path")
import("lib.detect.find_library")
import("lib.detect.find_program")
import("lib.detect.find_programver")

function get_stable_abi(package)
    local stable_abi = package:config("stable_abi")
    if not stable_abi or stable_abi == 0 then
        return
    end
    if type(stable_abi) ~= "number" or stable_abi % 1 ~= 0 or stable_abi < 0x03020000 or stable_abi >= 0x04000000 or stable_abi % 0x10000 ~= 0 then
        return nil, ("package(python): invalid stable_abi=%s, expected an integer version number such as 0x030C0000"):format(tostring(stable_abi))
    end
    return stable_abi
end

function check_stable_abi(package)
    local stable_abi, err = get_stable_abi(package)
    if err or not stable_abi then
        return stable_abi, err
    end
    if not package:is_system() and not package:is_binary() then
        local version = package:version()
        if version then
            local current = version:major() * 0x01000000 + version:minor() * 0x00010000
            if stable_abi > current then
                return nil, ("package(python): stable_abi=0x%08X requires Python %d.%d or newer"):format(stable_abi, math.floor(stable_abi / 0x01000000), math.floor(stable_abi / 0x10000) % 0x100)
            end
        end
    end
    return stable_abi
end

function apply_stable_abi(package, stable_abi)
    package:add("defines", ("Py_LIMITED_API=0x%08X"):format(stable_abi))
    if package:is_plat("windows", "mingw", "msys", "cygwin") then
        -- PE/COFF targets link the stable ABI import library.
        package:set("links", "python3")
    else
        -- Extension modules on ELF/Mach-O resolve Python symbols from the interpreter at load time.
        package:set("links", "")
        if package:is_plat("macosx") then
            package:add("shflags", "-undefined dynamic_lookup", {force = true})
        end
    end
end

function _find_binary(package, opt)
    local result = package:find_tool("python3", opt)
    if not result then
        result = package:find_tool("python", opt)
    end
    if result then
        -- check if pip, setuptools and wheel are installed
        local ok = try { function()
            os.vrunv(result.program, { "-c", "import pip" })
            os.vrunv(result.program, { "-c", "import setuptools" })
            os.vrunv(result.program, { "-c", "import wheel" })
            return true
        end }
        if not ok then
            return false
        end
    end
end

function _find_library(package, opt)
    -- init search options
    opt = opt or {}
    opt.paths = opt.paths or {}
    table.insert(opt.paths, "$(env PATH)")
    table.insert(opt.paths, "$(env CONDA_PREFIX)")

    -- find python
    local program = find_program("python3", opt)
    if not program then
        program = find_program("python", opt)
    end

    local version = nil
    if program then
        opt.command = function()
            local outs, errs = os.iorunv(program, { "--version" })
            return ((outs or "") .. (errs or "")):trim()
        end
        version = find_programver(program, opt)
    end
    if not program or not version then
        return false
    end

    local stable_abi, err = get_stable_abi(package)
    if err then
        raise(err)
    end
    if stable_abi then
        local ver = version:split("%.")
        local major, minor = tonumber(ver[1]), tonumber(ver[2])
        if not major or not minor or major * 0x01000000 + minor * 0x00010000 < stable_abi then
            wprint("package(python): system Python %s is older than stable_abi=0x%08X (requires Python %d.%d or newer), skipping it",
                version, stable_abi, math.floor(stable_abi / 0x01000000), math.floor(stable_abi / 0x10000) % 0x100)
            -- Return false (not nil) to skip generic system finders that ignore stable_abi,
            -- while still allowing the outer package manager to build a suitable python.
            return false
        end
    end

    -- find library and header
    local exepath = path.directory(program)
    local link = nil
    local libpath = nil
    local includepath = nil
    if package:is_plat("windows") then
        if stable_abi then
            link = "python3"
        else
            link = format("python" .. table.concat(table.slice(version:split("%."), 1, 2), ""))
        end
        local out = try { function () return os.iorunv(program, { "-c", "import sys; print(sys.base_prefix, end='')" }) end }
        libpath = find_library(link, { exepath, out }, { suffixes = { "libs" }, plat = package:plat() })
        linkdirs = {}
        includepath = find_path("Python.h", { exepath, out }, { suffixes = { "include" } })
    else
        local pyver = table.concat(table.slice(version:split("%."), 1, 2), ".")
        if stable_abi and package:is_plat("mingw", "msys", "cygwin") then
            link = "python3"
        else
            link = format("python" .. pyver)
        end
        local out = try { function () return os.iorunv(program, { "-c", "import sys; print(sys.base_prefix, end='')" }) end }
        local suffixes = stable_abi and { "lib", "lib64", "libs", "lib/x86_64-linux-gnu" } or { "lib", "lib64", "lib/x86_64-linux-gnu" }
        libpath = find_library(link, { path.directory(exepath), out }, { suffixes = suffixes, plat = package:plat() })
        includepath = find_path("Python.h", { path.directory(exepath), out }, { suffixes = { "include/python" .. pyver } })
    end

    if not includepath then
        if stable_abi then
            return false
        end
        return
    end
    local result = {
        version = version,
        includedirs = includepath
    }

    if stable_abi then
        result.defines = ("Py_LIMITED_API=0x%08X"):format(stable_abi)
        if package:is_plat("macosx") then
            result.shflags = "-undefined dynamic_lookup"
        end
        if package:is_plat("windows", "mingw", "msys", "cygwin") then
            if libpath then
                result.links = libpath.link
                result.linkdirs = libpath.linkdir
                return result
            end
            return false
        end
        return result
    end

    if package:config("headeronly") then
        return result
    end
    if libpath then
        result.links = libpath.link
        result.linkdirs = libpath.linkdir
        return result
    end
end

function main(package, opt)
    if opt.system then
        if package:is_binary() then
            return _find_binary(package, opt)
        else
            return _find_library(package, opt)
        end
    end
end
