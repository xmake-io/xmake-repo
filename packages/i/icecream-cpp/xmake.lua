package("icecream-cpp")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/renatoGarcia/icecream-cpp")
    set_description("A single-header debugging utility for printing expressions and their values")
    set_license("MIT")

    add_urls("https://github.com/renatoGarcia/icecream-cpp/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/renatoGarcia/icecream-cpp.git")
    add_versions("1.1.0", "efad02e4fec7173fe87ae36f6179cbcee1dd3aa48240c7a02fcb80c5e956805e")

    on_install(function (package)
        os.cp("icecream.hpp", package:installdir("include"))
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                int value = 42;
                IC(value);
            }
        ]]}, {configs = {languages = "c++17"}, includes = "icecream.hpp"}))
    end)
