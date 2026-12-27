package("zug")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/arximboldi/zug")
    set_description("Composable transducers for C++ sequences")
    set_license("BSL-1.0")

    add_urls("https://github.com/arximboldi/zug/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/arximboldi/zug.git")
    add_versions("0.1.2", "75ff666a4ce1615b3ca26abbb17b10f5cb5cf5f86c9c293ec430c34750d3ea27")

    on_install(function (package)
        os.cp("zug", package:installdir("include"))
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                auto twice = zug::map([](int value) { return value * 2; });
                (void)twice;
            }
        ]]}, {configs = {languages = "c++17"}, includes = "zug/transducer/map.hpp"}))
    end)
