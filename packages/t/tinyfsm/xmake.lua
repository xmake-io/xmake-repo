package("tinyfsm")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/digint/tinyfsm")
    set_description("A lightweight finite state machine framework for C++")
    set_license("MIT")

    add_urls("https://github.com/digint/tinyfsm/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/digint/tinyfsm.git")
    add_versions("0.3.3", "99aaad53ddb9b9b3fbb535a6983e9c86a0b8c8ef112181cddcb6f3857b440d09")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                struct Start : tinyfsm::Event {};
                struct Machine : tinyfsm::Fsm<Machine> {};
                (void)sizeof(Machine);
            }
        ]]}, {configs = {languages = "c++11"}, includes = "tinyfsm.hpp"}))
    end)
