package("aixlog")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/badaix/aixlog")
    set_description("A header-only C++11 logging library with configurable output sinks")
    set_license("MIT")

    add_urls("https://github.com/badaix/aixlog/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/badaix/aixlog.git")
    add_versions("1.5.0", "c32b2b2e7ed2632fab53aba01f731fce1e7b150fe7d08bccdafc250e5cb836a8")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                AixLog::Filter filter(AixLog::Severity::info);
                (void)filter;
            }
        ]]}, {configs = {languages = "c++11"}, includes = "aixlog.hpp"}))
    end)
