package("fp16")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/Maratyszcza/FP16")
    set_description("Header-only library for conversion to/from half-precision floating-point formats")
    set_license("MIT")

    add_urls("https://github.com/Maratyszcza/FP16.git")
    add_versions("2026.06.20", "782eea126dc5c755827be751a099eb01826175cf")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            #include <cstdint>
            #include <fp16.h>
            void test() {
                std::uint16_t h = fp16_ieee_from_fp32_value(3.14159265f);
                volatile float f = fp16_ieee_to_fp32_value(h);
            }
        ]]}, {configs = {languages = "c++11"}}))
    end)