package("libseat")
    set_homepage("https://git.sr.ht/~kennylevinsen/seatd")
    set_description("Seat management library")
    set_license("MIT")

    add_urls("https://github.com/kennylevinsen/seatd/archive/refs/tags/$(version).tar.gz",
             "https://github.com/kennylevinsen/seatd.git")
    add_versions("0.9.3", "302564d54d8e28191fadfd734f2675ecb0c9e0615a58011b89ef15dfa4dbaa96")

    if is_plat("linux") then
        add_extsources("apt::libseat-dev", "pacman::seatd")
    end

    add_deps("meson", "ninja", "pkg-config")

    on_install("linux", function (package)
        local configs = {
            "-Dlibseat-logind=disabled",
            "-Dserver=disabled",
            "-Dexamples=disabled",
            "-Dman-pages=disabled",
        }
        import("package.tools.meson").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("libseat_open_seat", {includes = "libseat.h"}))
    end)
