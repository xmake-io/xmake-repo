package("safeint")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/dcleblanc/SafeInt")
    set_description("Checked integer arithmetic and conversions for C++")
    set_license("MIT")

    add_urls("https://github.com/dcleblanc/SafeInt/archive/refs/tags/$(version).tar.gz",
             "https://github.com/dcleblanc/SafeInt.git")
    add_versions("3.0.30", "aab29ea979302574e8fa61e6d9008c45c6b4208387faa3a64eabee2ea22241cf")

    on_install(function (package)
        os.cp("SafeInt.hpp", package:installdir("include"))
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                SafeInt<int> value(40);
                value += 2;
                (void)static_cast<int>(value);
            }
        ]]}, {configs = {languages = "c++11"}, includes = "SafeInt.hpp"}))
    end)
