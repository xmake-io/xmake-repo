package("libinput")
    set_homepage("https://www.freedesktop.org/wiki/Software/libinput/")
    set_description("Library to handle input devices in Wayland compositors and to provide a complete X.Org input driver")
    set_license("MIT")

    add_urls("https://gitlab.freedesktop.org/libinput/libinput/-/archive/$(version)/libinput-$(version).tar.gz",
             "https://gitlab.freedesktop.org/libinput/libinput.git")
    add_versions("1.33.1", "53639c9cfb7b7d8f61fa9e8e15b741eae8d224e3b819d7aa9ebfd6efda1fec98")

    if is_plat("linux") then
        add_extsources("apt::libinput-dev", "pacman::libinput")
    end

    add_configs("shared", {description = "Build shared library.", default = true, type = "boolean", readonly = true})

    add_deps("libevdev", "mtdev", "libudev", "meson", "ninja", "pkg-config")

    on_install("linux", function (package)
        local configs = {
            "-Dlibwacom=false",
            "-Dmtdev=true",
            "-Ddebug-gui=false",
            "-Dtests=false",
            "-Ddocumentation=false",
            "-Dlua-plugins=disabled",
            "-Dzshcompletiondir=no",
        }
        import("package.tools.meson").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("libinput_unref", {includes = "libinput.h"}))
    end)
