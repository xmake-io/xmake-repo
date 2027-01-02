package("mpark-patterns")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/mpark/patterns")
    set_description("Pattern matching for C++ values and tuples")
    set_license("BSL-1.0")

    add_urls("https://github.com/mpark/patterns/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/mpark/patterns.git")
    add_versions("0.3.0", "80e6af808a4d74d5d7358666303eb1dbfc5582313ff9fa31d1c0d3280d3bd9e7")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                using namespace mpark::patterns;
                (void)match(42)(pattern(42) = [] { return 1; },
                                pattern(_) = [] { return 0; });
            }
        ]]}, {configs = {languages = "c++17"}, includes = "mpark/patterns.hpp"}))
    end)
