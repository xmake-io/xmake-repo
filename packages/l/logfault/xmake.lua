package("logfault")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/jgaa/logfault")
    set_description("A header-only logging library with configurable handlers")
    set_license("MIT")

    add_urls("https://github.com/jgaa/logfault/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/jgaa/logfault.git")
    add_versions("0.8.5", "0cb8b83eff06f34f4dea8b61926a2c63796569728f898efd618e166949b0e808")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                (void)logfault::LogManager::Instance().IsRelevant(logfault::LogLevel::INFO);
            }
        ]]}, {configs = {languages = "c++17"}, includes = "logfault/logfault.h"}))
    end)
