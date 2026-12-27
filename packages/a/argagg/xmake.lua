package("argagg")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/vietjtnguyen/argagg")
    set_description("A small command-line argument parser for C++11")
    set_license("MIT")

    add_urls("https://github.com/vietjtnguyen/argagg/archive/refs/tags/$(version).tar.gz",
             "https://github.com/vietjtnguyen/argagg.git")
    add_versions("0.4.7", "5e740b904128eb2716750c72f19d33da49d904d34f1734f7e9113e9943cf3f7c")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                argagg::parser parser{{{"help", {"-h", "--help"}, "Show help", 0}}};
                (void)parser;
            }
        ]]}, {configs = {languages = "c++11"}, includes = "argagg/argagg.hpp"}))
    end)
