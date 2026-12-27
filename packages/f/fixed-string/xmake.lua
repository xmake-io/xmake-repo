package("fixed-string")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/unterumarmung/fixed_string")
    set_description("A fixed-size string type for compile-time C++ strings")
    set_license("MIT")

    add_urls("https://github.com/unterumarmung/fixed_string/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/unterumarmung/fixed_string.git")
    add_versions("0.1.1", "358509cb08c0ff99083c9e1e1c5caf8dbfdafdd8760b72681a4eefff8c414159")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                constexpr fixstr::fixed_string text = "abc";
                static_assert(text.size() == 3);
            }
        ]]}, {configs = {languages = "c++20"}, includes = "fixed_string.hpp"}))
    end)
