package("tsl-array-hash")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/Tessil/array-hash")
    set_description("Memory-efficient associative containers for string keys")
    set_license("MIT")

    add_urls("https://github.com/Tessil/array-hash/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/Tessil/array-hash.git")
    add_versions("0.7.2", "0f360be97fe21a3d6dc4e843559a3f7011e90cb31b483875802205209766591e")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                tsl::array_map<char, int> scores;
                scores["blue"] = 1;
                (void)scores.find("blue");
            }
        ]]}, {configs = {languages = "c++11"}, includes = "tsl/array_map.h"}))
    end)
