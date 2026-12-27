package("jthread-lite")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/martinmoene/jthread-lite")
    set_description("A portable joining thread and stop token implementation")
    set_license("BSL-1.0")

    add_urls("https://github.com/martinmoene/jthread-lite/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/martinmoene/jthread-lite.git")
    add_versions("0.1.0", "05d8f591a83b5c3ea7361c178ddad6cb91ab7ab4c07a792c273667a004843ecd")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                nonstd::jthread worker;
                (void)worker.joinable();
            }
        ]]}, {configs = {languages = "c++14"}, includes = "nonstd/jthread.hpp"}))
    end)
