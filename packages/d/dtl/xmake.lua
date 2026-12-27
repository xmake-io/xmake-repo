package("dtl")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/cubicdaiya/dtl")
    set_description("A generic C++ library for computing sequence differences")
    set_license("BSD-3-Clause")

    add_urls("https://github.com/cubicdaiya/dtl/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/cubicdaiya/dtl.git")
    add_versions("1.21", "90ed2dbf4e6d687737fe25f118bbcb6aed778cecc3f2115d191a032bf8643dbd")

    on_install(function (package)
        os.cp("dtl/*.hpp", package:installdir("include", "dtl"))
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                dtl::Diff<char, std::string> diff("cat", "cut");
                diff.compose();
                (void)diff.getEditDistance();
            }
        ]]}, {configs = {languages = "c++11"}, includes = "dtl/dtl.hpp"}))
    end)
