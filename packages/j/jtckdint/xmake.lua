package("jtckdint")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/jart/jtckdint")
    set_description("Checked addition, subtraction and multiplication for C and C++")
    set_license("ISC")

    add_urls("https://github.com/jart/jtckdint/archive/refs/tags/$(version).tar.gz",
             "https://github.com/jart/jtckdint.git")
    add_versions("1.0", "a117f12bfe41f17d947c8ccc122d18b162d634c5ae9059391a6d36cee83a000f")

    on_install(function (package)
        os.cp("jtckdint.h", package:installdir("include"))
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                int result;
                (void)ckd_add(&result, 20, 22);
            }
        ]]}, {configs = {languages = "c++11"}, includes = "jtckdint.h"}))
    end)
