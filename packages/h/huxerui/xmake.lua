package("huxerui")
    set_homepage("https://github.com/HuxerUI/HuxerUI")
    set_description("A C++20 declarative UI framework with native platform backends")
    set_license("MIT")

    add_urls("https://github.com/HuxerUI/HuxerUI/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/HuxerUI/HuxerUI.git")

    add_versions("0.9.7", "aa5eeb879c157029d02b60b6abbd678952cbfdd3e5642597daf0f6598d4ea3e3")

    add_deps("cmake >=3.20", "pkg-config")

    on_load(function (package)
        if package:is_plat("linux") and not package:config("shared") then
            package:add("syslinks", "gtk-4", "epoxy", "pangoft2-1.0", "pangocairo-1.0", "pango-1.0", "fontconfig",
                        "cairo", "gdk_pixbuf-2.0", "graphene-1.0", "soup-3.0", "gio-2.0", "gobject-2.0", "glib-2.0")
        end
    end)

    on_check("linux", function (package)
        os.vrunv("pkg-config", {"--print-errors", "--exists", "gtk4 >= 4.14", "epoxy >= 1.5", "gio-2.0",
                                 "pangoft2", "fontconfig", "libsoup-3.0 >= 3.0"})
    end)

    on_install("linux|native", function (package)
        local configs = {"-DHUXERUI_BUILD_TESTS=OFF", "-DHUXERUI_BUILD_TESTING_LIBRARY=OFF",
                         "-DHUXERUI_BUILD_EXAMPLES=OFF", "-DHUXERUI_BUILD_CLI=OFF"}
        table.insert(configs, "-DHUXERUI_BUILD_SHARED=" .. (package:config("shared") and "ON" or "OFF"))
        table.insert(configs, "-DHUXERUI_BUILD_STATIC=" .. (package:config("shared") and "OFF" or "ON"))
        import("package.tools.cmake").install(package, configs, {builddir = "build"})
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets([[
            void test() {
                huxerui::Text label("Hello");
            }
        ]], {includes = "huxerui/huxerui.h", configs = {languages = "c++20"}}))
    end)
