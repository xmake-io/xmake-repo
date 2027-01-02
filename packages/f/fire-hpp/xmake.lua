package("fire-hpp")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/kongaskristjan/fire-hpp")
    set_description("A C++ library for building command-line interfaces from function parameters")
    set_license("BSL-1.0")

    add_urls("https://github.com/kongaskristjan/fire-hpp/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/kongaskristjan/fire-hpp.git")
    add_versions("1.0", "73086d72a785a57bac8833d4f92799e8e769fef1d2ca46399cfbdb82a5c22f84")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                auto option = fire::arg("-n", "Number");
                (void)option;
            }
        ]]}, {configs = {languages = "c++11"}, includes = "fire-hpp/fire.hpp"}))
    end)
