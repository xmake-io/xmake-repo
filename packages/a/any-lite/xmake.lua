package("any-lite")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/martinmoene/any-lite")
    set_description("A portable implementation of a type-erased value container")
    set_license("BSL-1.0")

    add_urls("https://github.com/martinmoene/any-lite/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/martinmoene/any-lite.git")
    add_versions("0.5.0", "5d2ae830e21096686ae4b69a40f0ace7c45d855ba6735aa5cd0a61a33e4c9551")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                nonstd::any value = 42;
                (void)nonstd::any_cast<int>(value);
            }
        ]]}, {configs = {languages = "c++11"}, includes = "nonstd/any.hpp"}))
    end)
