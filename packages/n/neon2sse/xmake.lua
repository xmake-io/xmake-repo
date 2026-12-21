package("neon2sse")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/intel/ARM_NEON_2_x86_SSE")
    set_description("The platform independent header allowing to compile any C/C++ code containing ARM NEON intrinsic functions for x86 target systems using SIMD up to AVX2 intrinsic functions")
    set_license("BSD-Source-Code")

    add_urls("https://github.com/intel/ARM_NEON_2_x86_SSE.git")
    add_versions("2026.11.23", "8d623bb834cbd65b22dfe352800490223d78d32c")

    local function needs_msse2(package)
        return package:is_arch("x86", "i386", "i686")
            and package:has_tool("cxx", "gcc", "clang")
    end

    on_load(function (package)
        if needs_msse2(package) then
            package:add("cxflags", "-msse2")
        end
    end)

    on_check(function (package)
        assert(package:is_arch("x86", "i386", "i686", "x64", "x86_64"),
            "package(neon2sse): only supports x86/x64")
    end)

    on_install(function (package)
        os.cp("NEON_2_SSE.h", package:installdir("include"))
    end)

    on_test(function (package)
        local configs = {languages = "c++11"}
        if needs_msse2(package) then
            configs.cxflags = "-msse2"
        end
        assert(package:check_cxxsnippets({test = [[
            #define NEON2SSE_DISABLE_PERFORMANCE_WARNING
            #include <NEON_2_SSE.h>
            void test() {
                float32x4_t a = vdupq_n_f32(1.0f);
                float32x4_t b = vdupq_n_f32(2.0f);
                float out[4];
                vst1q_f32(out, vaddq_f32(a, b));
            }
        ]]}, {configs = configs}))
    end)
