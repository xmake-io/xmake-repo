package("lest")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/martinmoene/lest")
    set_description("A lightweight specification-based C++ testing framework")
    set_license("BSL-1.0")

    add_urls("https://github.com/martinmoene/lest/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/martinmoene/lest.git")
    add_versions("1.37.0", "ff31a4ded6589387d029d7d10ec1d787420adf1ccdb2ec96ab2da92b4d5993a7")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                lest::location where("example.cpp", 1);
                (void)where;
            }
        ]]}, {configs = {languages = "c++11"}, includes = "lest/lest.hpp"}))
    end)
