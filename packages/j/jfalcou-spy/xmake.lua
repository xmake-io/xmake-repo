package("jfalcou-spy")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/jfalcou/spy")
    set_description("Compile-time detection of compiler, architecture and operating system")
    set_license("BSL-1.0")

    add_urls("https://github.com/jfalcou/spy/archive/refs/tags/$(version).tar.gz",
             "https://github.com/jfalcou/spy.git")
    add_versions("4.0.0", "ce381578e99f300dc79d9a0b03ce140dfef5522a8648b3e0a52a486c9a804bb3")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                constexpr auto compiler = spy::compiler;
                constexpr auto arch = spy::architecture;
                (void)compiler;
                (void)arch;
            }
        ]]}, {configs = {languages = "c++20"}, includes = "spy/spy.hpp"}))
    end)
