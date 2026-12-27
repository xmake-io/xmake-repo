package("libcuckoo")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/efficient/libcuckoo")
    set_description("A concurrent hash table using cuckoo hashing for C++")
    set_license("Apache-2.0")

    add_urls("https://github.com/efficient/libcuckoo/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/efficient/libcuckoo.git")
    add_versions("0.3.1", "a87122b963ef6b7eadca3e41cb4b533f3b6ad9b588ab2f2140eb6ab0db9a7ba8")

    on_install(function (package)
        os.cp("libcuckoo/*.hh", package:installdir("include", "libcuckoo"))
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                libcuckoo::cuckoohash_map<int, int> table;
                table.insert(1, 2);
                (void)table.find(1);
            }
        ]]}, {configs = {languages = "c++17"}, includes = "libcuckoo/cuckoohash_map.hh"}))
    end)
