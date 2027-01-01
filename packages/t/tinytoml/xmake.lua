package("tinytoml")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/mayah/tinytoml")
    set_description("A C++11 library for parsing and writing TOML documents")
    set_license("BSD-2-Clause")

    add_urls("https://github.com/mayah/tinytoml/archive/refs/tags/$(version).tar.gz",
             "https://github.com/mayah/tinytoml.git")
    add_versions("0.4", "bd5e330dcddceba26a2794f543071e0ef2a62ea52afb322d23674c36060e0afa")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                toml::Value config;
                config["port"] = 8080;
                (void)config["port"].as<int>();
            }
        ]]}, {configs = {languages = "c++11"}, includes = "toml/toml.h"}))
    end)
