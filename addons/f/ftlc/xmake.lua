package("ftlc")
    set_kind("addon")
    set_homepage("https://github.com/Arteiimis/ftlc")
    set_description("FTLC C23/C++23 compiler toolchain support for Xmake")
    set_license("Apache-2.0")

    add_urls("https://github.com/Arteiimis/ftlc/archive/refs/tags/$(version).tar.gz",
             "https://github.com/Arteiimis/ftlc.git")
    add_versions("v1.0.0", "afdb2705ca428f41cea8f002ea599bd2a9e4805061924a6ea726135bbd82358d")

    on_test(function (package)
        assert(package:has_addon({toolchains = "ftlc"}))
    end)
