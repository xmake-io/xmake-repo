package("si")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/bernedom/SI")
    set_description("Type-safe arithmetic and conversions for physical quantities in C++")
    set_license("MIT")

    add_urls("https://github.com/bernedom/SI/archive/refs/tags/$(version).tar.gz",
             "https://github.com/bernedom/SI.git")
    add_versions("2.5.3", "5c06f9f471474b97ed16e0f63f301d41702d27f6b9f340f0420eb0cfb928d0c6")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                using namespace SI::literals;
                constexpr auto mass = 1.0_kg;
                constexpr auto grams = mass.as<SI::gram_t>();
                (void)grams;
            }
        ]]}, {configs = {languages = "c++17"}, includes = "SI/mass.h"}))
    end)
