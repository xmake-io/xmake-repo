package("gemmlowp")
    set_homepage("https://github.com/google/gemmlowp")
    set_description("Low-precision matrix multiplication")
    set_license("Apache-2.0")

    add_urls("https://github.com/google/gemmlowp.git")

    add_versions("2023.11.04", "16e8662c34917be0065110bfcd9cc27d30f52fdf")

    add_deps("cmake")

    on_load(function (package)
        package:add("includedirs", "include/gemmlowp")
        package:add("links", "eight_bit_int_gemm")
        if package:is_plat("linux", "bsd", "macosx") then
            package:add("syslinks", "pthread")
        end
        if package:is_plat("windows", "mingw", "msys", "cygwin") then
            package:add("defines", "NOMINMAX")
        end
    end)

    on_install(function (package)
        if package:is_plat("mingw", "msys", "cygwin") then
            -- contrib/CMakeLists.txt adds MSVC-only flags inside if(WIN32)
            io.replace("contrib/CMakeLists.txt",
                "add_definitions(/bigobj /nologo /EHsc /GF /MP /Gm- /wd4800 /wd4805 /wd4244)",
                "", {plain = true})
        end

        os.cd("contrib")
        local configs = {}
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))
        table.insert(configs, "-DBUILD_TESTING=OFF")
        table.insert(configs, "-DCMAKE_POSITION_INDEPENDENT_CODE=ON")
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            #include <cstdint>
            #include "public/gemmlowp.h"
            #include "fixedpoint/fixedpoint.h"
            #include "eight_bit_int_gemm/eight_bit_int_gemm.h"
            void test() {
                gemmlowp::eight_bit_int_gemm::SetMaxNumThreads(0);
                auto v = gemmlowp::FixedPoint<std::int32_t, 0>::FromScalarRaw(1);
                (void)v;
            }
        ]]}, {configs = {languages = "c++11"}}))
    end)