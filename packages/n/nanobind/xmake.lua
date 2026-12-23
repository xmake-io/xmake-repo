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

    add_configs("stable_abi", {description = "Use the Python stable ABI with the given version.", default = 0, type = "number"})

    add_deps("cmake", "robin-map")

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
            if stable_abi < 0x030C0000 then
                raise("stable_abi=0x%08X is too old, requires >= 0x030C0000", stable_abi)
            elseif stable_abi >= 0x04000000 then
                raise("stable_abi=0x%08X is unsupported, requires Python 3.x", stable_abi)
            elseif stable_abi % 0x10000 ~= 0 then
                raise("stable_abi=0x%08X is invalid, expected a version such as 0x030C0000", stable_abi)
            end
            local python_minor = math.floor(stable_abi / 0x10000) % 0x100
            python_version = (">=3.%d"):format(python_minor)
            package:add("defines", ("Py_LIMITED_API=0x%08X"):format(stable_abi))
            dep_opts = {configs = {stable_abi = stable_abi}}
        end
        package:add("deps", "python " .. python_version, dep_opts)
    end)

    on_install("windows|x64", "linux", "macosx", "bsd", function (package)
        local builddir = path.join(os.curdir(), "build")

        local configs = {
            "-DNB_TEST=OFF",
            "-DNB_CREATE_INSTALL_RULES=ON",
            "-DNB_USE_SUBMODULE_DEPS=OFF",
            "-DNB_INSTALL_DATADIR=" .. builddir,
        }
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        import("package.tools.cmake").install(package, configs)

        os.cp(path.join(package:scriptdir(), "port", "xmake.lua"), path.join(builddir, "xmake.lua"))
        import("package.tools.xmake").install(package, {"--project=" .. builddir})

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
        assert(package:check_cxxsnippets({test = [[
            #include <nanobind/nanobind.h>

            namespace nb = nanobind;
            using namespace nb::literals;

            int add(int a, int b = 1) { return a + b; }

            NB_MODULE(my_ext, m) {
                m.def("add", &add, "a"_a, "b"_a = 1,
                    "This function adds two numbers and increments if only one is provided.");
            }
            void test() {}
        ]]}, {configs = {languages = "c++17"}, includes = "nanobind/nanobind.h"}))
    end)
