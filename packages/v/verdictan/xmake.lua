package("verdictan")
    set_homepage("https://github.com/verdictan/sdk")
    set_description("C and C++ clients for the Verdictan gateway and control-plane API")
    set_license("MIT")

    add_urls("https://github.com/verdictan/sdk/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/verdictan/sdk.git")
    add_versions("0.1.0", "83ba16c19ebfbe0c829cce09d4b46e0513d0eb9ce1208dea1929e3536b0403f0")

    add_deps("libcurl")

    on_install("linux", "macosx", function (package)
        os.cp(path.join(package:scriptdir(), "port", "xmake.lua"), "xmake.lua")
        import("package.tools.xmake").install(package)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("vd_request", {includes = "verdictan/c/verdictan.h"}))
        assert(package:check_cxxsnippets({test = [[
            void test() {
                verdictan::Client client("https://example.com", "test");
                client.request("GET", "agents");
            }
        ]]}, {configs = {languages = "c++17"}, includes = "verdictan/cpp/verdictan.hpp"}))
    end)
