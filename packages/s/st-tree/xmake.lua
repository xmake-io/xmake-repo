package("st-tree")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/erikerlandson/st_tree")
    set_description("Generic tree containers and traversal iterators for C++")
    set_license("Apache-2.0")

    add_urls("https://github.com/erikerlandson/st_tree/archive/refs/tags/version_$(version).tar.gz",
             "https://github.com/erikerlandson/st_tree.git")
    add_versions("1.4.0", "fca5c74921ddd27ccf068f8ac74acbf7584054a67c33a6f11380b2e99efcf419")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                st_tree::tree<int> tree;
                tree.insert(1);
                tree.root().insert(2);
            }
        ]]}, {configs = {languages = "c++11"}, includes = "st_tree.h"}))
    end)
