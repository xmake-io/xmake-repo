package("fkyaml")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/fktn-k/fkYAML")
    set_description("A header-only YAML parser and emitter for C++")
    set_license("MIT")

    add_urls("https://github.com/fktn-k/fkYAML/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/fktn-k/fkYAML.git")
    add_versions("0.5.0", "eaab648ff79d4688a8fb41f36a83211e56df3287e1d7ccfb2d09c5daed318143")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                auto node = fkyaml::node::deserialize("value: 42");
                (void)node["value"].get_value<int>();
            }
        ]]}, {configs = {languages = "c++11"}, includes = "fkYAML/node.hpp"}))
    end)
