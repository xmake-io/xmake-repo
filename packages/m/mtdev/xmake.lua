package("mtdev")
    set_homepage("https://bitmath.org/code/mtdev/")
    set_description("Multitouch Protocol Translation Library")
    set_license("MIT")

    add_urls("https://bitmath.se/org/code/mtdev/mtdev-$(version).tar.gz",
             "https://github.com/whot/mtdev.git")
    add_versions("1.1.7", "a55bd02a9af4dd266c0042ec608744fff3a017577614c057da09f1f4566ea32c")

    if is_plat("linux") then
        add_extsources("apt::libmtdev-dev", "pacman::mtdev")
    end

    on_install("linux", function (package)
        io.replace("Makefile.in", "SUBDIRS = src test", "SUBDIRS = src", {plain = true})
        import("package.tools.autoconf").install(package)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("mtdev_new_open", {includes = "mtdev.h"}))
    end)
