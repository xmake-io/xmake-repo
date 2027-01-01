package("srm")
    set_homepage("https://github.com/CuarzoSoftware/SRM")
    set_description("Simple Rendering Manager")
    set_license("LGPL-2.1-or-later")

    add_urls("https://github.com/CuarzoSoftware/SRM/archive/refs/tags/v0.13.0-1.tar.gz",
             "https://github.com/CuarzoSoftware/SRM.git")
    add_versions("0.13.0+1", "13b9dcad0d41b3e1351992317f77fe33b36d3ce576584d6e0ba7b14434fb82f9")

    add_deps("libglvnd", "libdisplay-info", "libdrm", "libudev", "libgbm", "meson", "ninja", "pkg-config")

    add_includedirs("include", "include/SRM")

    on_install("linux", function (package)
        os.cd("src")
        local configs = {
            "-Dbuild_examples=false",
            "-Dbuild_tests=false",
        }
        import("package.tools.meson").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("srmCoreCreate", {includes = "SRM/SRMCore.h"}))
    end)
