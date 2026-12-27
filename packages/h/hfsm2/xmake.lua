package("hfsm2")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/andrew-gresyk/HFSM2")
    set_description("A hierarchical finite state machine framework for C++")
    set_license("MIT")

    add_urls("https://github.com/andrew-gresyk/HFSM2/archive/refs/tags/$(version).tar.gz",
             "https://github.com/andrew-gresyk/HFSM2.git")
    add_versions("2.12.1", "655176e7ad376ef9ee88f758ec1384463264f48e3798e981de965a76895799ab")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                using States = hfsm2::Machine::PeerRoot<struct Idle, struct Running>;
                (void)States::stateId<Idle>();
            }
        ]]}, {configs = {languages = "c++11"}, includes = "hfsm2/machine.hpp"}))
    end)
