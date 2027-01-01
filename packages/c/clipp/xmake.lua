package("clipp")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/muellan/clipp")
    set_description("Composable command-line parsing and help generation for C++")
    set_license("MIT")

    add_urls("https://github.com/muellan/clipp/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/muellan/clipp.git")
    add_versions("1.5.0", "ec25108868658bb7a614264c32abaa3bccd1167a4c92b9e458e3edd6eee8651e")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                bool verbose = false;
                auto cli = clipp::option("-v").set(verbose);
                (void)clipp::make_man_page(clipp::group{cli});
            }
        ]]}, {configs = {languages = "c++11"}, includes = "clipp.h"}))
    end)
