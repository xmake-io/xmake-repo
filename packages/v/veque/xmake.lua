package("veque")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/Shmoopty/veque")
    set_description("A double-ended sequence container with contiguous storage")
    set_license("BSL-1.0")

    add_urls("https://github.com/Shmoopty/veque/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/Shmoopty/veque.git")
    add_versions("1.4.0", "e2af7fd5ab998404abe3af670bb3804bf0bff95abd100ae6f3fd5b030d9ea27a")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                veque::veque<int> values;
                values.push_front(1);
                values.push_back(2);
            }
        ]]}, {configs = {languages = "c++17"}, includes = "veque.hpp"}))
    end)
