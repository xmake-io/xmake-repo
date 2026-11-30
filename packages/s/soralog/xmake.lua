package("soralog")
    set_homepage("https://github.com/xDimon/soralog")
    set_description("Fast and flexible C++ logger with low-overhead logging calls")
    set_license("Apache-2.0")

    add_urls("https://github.com/xDimon/soralog/archive/refs/tags/$(version).tar.gz",
             "https://github.com/xDimon/soralog.git")

    add_versions("v0.5.0", "54651498972eb2fda0b0e23da6a86c3f9d8868ef356e86cffcd2e4f8a204ecd2")
    add_versions("v0.4.1", "1fdf89cf921f7416fc23b75d84fe4a442d5260c38852d3447ac8f9930aeea352")
    add_versions("v0.4.0", "ac8657a1cbe34873032b30e24037a40abaf19a50523942dc97e248ed270197da")

    if is_plat("windows", "mingw") then
        add_syslinks("advapi32")
    end
    if is_plat("linux", "bsd", "cross") then
        add_syslinks("pthread")
    end

    add_deps("cmake")
    add_deps("fmt", "yaml-cpp")

    on_load(function (package)
        -- In dependency order; since 0.5.0 `simple_logger` links the logging system and the sinks.
        -- The syslog sink is built everywhere but on Windows, the Event Log sink on Windows only
        local links = {"configurator_yaml", "fallback_configurator", "soralog"}
        if package:version():ge("0.5.0") then
            table.insert(links, "simple_logger")
        end
        table.join2(links, {"logging_system", "sink_to_nowhere", "sink_to_console", "sink_to_file",
                            package:is_plat("windows", "mingw") and "sink_to_eventlog" or "sink_to_syslog",
                            "multisink", "sink"})
        package:add("links", links)
    end)

    if on_check then
        on_check("mingw", function (package)
            assert(not package:is_arch("i386", "x86"), "package(soralog) unsupported on mingw/i386: package(fmt) does not support it")
        end)
    end

    on_install("linux", "macosx", "bsd", "cross", "windows", "mingw", function (package)
        local configs = {
            "-DPACKAGE_MANAGER=none",
            "-DBUILD_TESTS=OFF",
            "-DBUILD_BENCHMARKS=OFF",
            "-DEXAMPLES=OFF"
        }
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                auto configurator = std::make_shared<soralog::ConfiguratorFromYAML>(std::string("groups: []"));
                soralog::LoggingSystem system(configurator);
                auto result = system.configure();
            }
        ]]}, {configs = {languages = "c++20"}, includes = {"soralog/impl/configurator_from_yaml.hpp", "soralog/logging_system.hpp"}}))
    end)
