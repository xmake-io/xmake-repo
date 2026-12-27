package("ctml")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/tinfoilboy/CTML")
    set_description("A C++ library for constructing HTML documents")
    set_license("MIT")

    add_urls("https://github.com/tinfoilboy/CTML/archive/refs/tags/$(version).tar.gz",
             "https://github.com/tinfoilboy/CTML.git")
    add_versions("2.0.0", "e13b3bb04903f47b90b286f8a4695232179e28474a0a33f1a3f333552338d132")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                CTML::Node paragraph("p", "Hello");
                (void)paragraph.ToString();
            }
        ]]}, {configs = {languages = "c++11"}, includes = "ctml.hpp"}))
    end)
