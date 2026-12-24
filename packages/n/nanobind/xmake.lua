package("nanobind")
    set_homepage("https://github.com/wjakob/nanobind")
    set_description("nanobind: tiny and efficient C++/Python bindings")
    set_license("BSD-3-Clause")

    set_urls("https://github.com/wjakob/nanobind/archive/refs/tags/$(version).tar.gz",
             "https://github.com/wjakob/nanobind.git", {submodules = false})

    add_versions("v3.1.0", "39659890a112e84e7263e4a263c71dd2621f866f7a4386ce95ef410e6c0e5c2f")
    add_versions("v3.0.1", "34ded7cf2292f08a92c45490a095e76334a57751bbae03a8c83241803bf19623")
    add_versions("v3.0.0", "1e6d9c2b2e746301b5cca1eec9a83338f3412cdec4ffae169fb7a2b2b2a9c734")
    add_versions("v2.15.0", "36c8760b3acb25643cd89d549782d8c67bd82ce54c6238608787c22a34fd490f")
    add_versions("v2.14.0", "937b08801b9b61c98192d9ec5ddb712256961fbe8ccc1122d6ee3d574600287c")
    add_versions("v2.13.0", "cb25a582ccade4b6067bc73c78b84ad9dbd0bbe0e537320711d18015ccafc4ef")
    add_versions("v2.12.0", "01f1f0cd0398743c18f33d07ae36ad410bd7f4a1e90683b508504de897d6e629")
    add_versions("v2.11.0", "62ba05e5f720c76c510d6ab2a77f8ccc17a76c5cea951bea47355a7dfa460449")
    add_versions("v2.10.2", "5bb7f866f6c9c64405308b69de7e7681d8f779323e345bd71a00199c1eaec073")
    add_versions("v2.9.2", "8ce3667dce3e64fc06bfb9b778b6f48731482362fb89a43da156632266cd5a90")
    add_versions("v2.8.0", "17506f1ef5c92491183ab28242fa4f658d9625fe4f91ccd1d1358cb6e5f5acb6")
    add_versions("v2.7.0", "6c8c6bf0435b9d8da9312801686affcf34b6dbba142db60feec8d8e220830499")
    add_versions("v2.6.1", "519c6dd56581ad6db9aab814105c2666a0491096487cb384dd20216f80d1a291")
    add_versions("v2.2.0", "bfbfc7e5759f1669e4ddb48752b1ddc5647d1430e94614d6f8626df1d508e65a")

    add_configs("stable_abi", {description = "Use the Python stable ABI (0 disables it, or 0x030C0000 for Python 3.12).", default = 0, type = "number"})

    add_deps("cmake", "robin-map")

    local function _check_python_stable_abi(package)
        local stable_abi = package:config("stable_abi")
        if not stable_abi or stable_abi == 0 then
            return
        end
        local pydep = package:dep("python")
        if not pydep or pydep:config("stable_abi") ~= stable_abi then
            return nil, ("package(nanobind): python dependency must support and enable stable_abi=0x%08X (requires python package with the stable_abi option)"):format(stable_abi)
        end
        return true
    end

    on_load(function (package)
        local version = package:version()
        local python_version
        if not version or version:major() >= 3 then
            python_version = ">=3.10"
        elseif version:ge("2.10.0") then
            python_version = ">=3.9"
        else
            python_version = ">=3.8"
        end

        local stable_abi = package:config("stable_abi")
        local dep_opts
        if stable_abi and stable_abi ~= 0 then
            if type(stable_abi) ~= "number" or stable_abi % 1 ~= 0 then
                raise("stable_abi=%s must be an integer version number such as 0x030C0000", tostring(stable_abi))
            end
            -- Upstream linked-mode nanobind builds its backend with Py_LIMITED_API=0x030C0000
            -- and only supports custom STABLE_ABI_VERSION in split mode (BACKEND_MODULE).
            if stable_abi < 0x030C0000 then
                raise("stable_abi=0x%08X is too old, requires >= 0x030C0000", stable_abi)
            elseif stable_abi ~= 0x030C0000 then
                raise("stable_abi=0x%08X is unsupported by nanobind's linked backend, expected 0x030C0000", stable_abi)
            end
            python_version = ">=3.12"
            package:add("defines", ("Py_LIMITED_API=0x%08X"):format(stable_abi))
            dep_opts = {configs = {stable_abi = stable_abi}}
        end
        package:add("deps", "python " .. python_version, dep_opts)
    end)

    on_install("windows|x64", "linux", "macosx", "bsd", function (package)
        local ok, err = _check_python_stable_abi(package)
        if err then
            raise(err)
        end
        local builddir = path.join(os.curdir(), "build")

        local configs = {
            "-DNB_TEST=OFF",
            "-DNB_CREATE_INSTALL_RULES=ON",
            "-DNB_USE_SUBMODULE_DEPS=OFF",
            "-DNB_INSTALL_DATADIR=" .. builddir,
        }
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        import("package.tools.cmake").install(package, configs)

        local xmake_tool = import("package.tools.xmake")
        local buildenvs = xmake_tool.buildenvs(package)
        local pydep = package:dep("python")
        local python_requireinfo = pydep and pydep:requireinfo() or {}
        if python_requireinfo.system ~= nil then
            buildenvs.NB_PYTHON_SYSTEM = tostring(python_requireinfo.system)
        end

        os.cp(path.join(package:scriptdir(), "port", "xmake.lua"), path.join(builddir, "xmake.lua"))
        xmake_tool.install(package, {"--project=" .. builddir}, {envs = buildenvs})

        if package:config("shared") then
            package:add("defines", "NB_SHARED")

            if package:is_plat("macosx") then
                local response = path.join(package:installdir("cmake"), "darwin-ld-cpython.sym")
                package:add("shflags", "-Wl,-dead_strip", "-Wl,x", "-Wl,-S", "-Wl,@" .. response)
            elseif not package:is_plat("windows") then
                package:add("shflags", "-Wl,-s")
            end
        else
            if not package:is_plat("windows", "macosx") then
                package:add("cxflags", "-ffunction-sections", "-fdata-sections")
                package:add("ldflags", "-Wl,--gc-sections")
            end
        end
    end)

    on_test(function (package)
        local ok, err = _check_python_stable_abi(package)
        if err then
            raise(err)
        end
        local test = [[
            #include <nanobind/nanobind.h>

            namespace nb = nanobind;
            using namespace nb::literals;

            int add(int a, int b = 1) { return a + b; }

            NB_MODULE(my_ext, m) {
                m.def("add", &add, "a"_a, "b"_a = 1,
                    "This function adds two numbers and increments if only one is provided.");
            }
            void test() {}
        ]]
        local stable_abi = package:config("stable_abi")
        if stable_abi and stable_abi ~= 0 then
            test = ([[
                #if !defined(Py_LIMITED_API) || Py_LIMITED_API != 0x%08X
                #error "Py_LIMITED_API does not match the requested stable ABI"
                #endif
            ]]):format(stable_abi) .. test
        end
        assert(package:check_cxxsnippets({test = test}, {configs = {languages = "c++17"}, includes = "nanobind/nanobind.h"}))
    end)
