package("nlohmann-fifo-map")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/nlohmann/fifo_map")
    set_description("An associative container that iterates in insertion order")
    set_license("MIT")

    add_urls("https://github.com/nlohmann/fifo_map/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/nlohmann/fifo_map.git")
    add_versions("1.0.1", "cbf8ed2551a16989e5cf25b74d0fb98cb5828f25acbebe3825c992d13dd37f13")

    on_install(function (package)
        os.cp("src/fifo_map.hpp", package:installdir("include"))
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                nlohmann::fifo_map<int, int> values;
                values[3] = 1;
                values[1] = 2;
                (void)values.begin()->first;
            }
        ]]}, {configs = {languages = "c++11"}, includes = "fifo_map.hpp"}))
    end)
