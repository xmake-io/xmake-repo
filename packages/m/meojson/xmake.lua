package("meojson")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/MistEO/meojson")
    set_description("A header-only JSON serialization library for C++17")
    set_license("MIT")

    add_urls("https://github.com/MistEO/meojson/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/MistEO/meojson.git")
    add_versions("5.1.2", "bc30c4175dd30453d2f0ae0d7e499b86f86585727469edfe7f96f39266dc0288")

    on_install(function (package)
        os.cp("include/*", package:installdir("include", "meojson"))
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                json::value record;
                record["score"] = 42;
                (void)record.dumps();
            }
        ]]}, {configs = {languages = "c++17"}, includes = "meojson/json.hpp"}))
    end)
