package("libcap-ng")
    set_homepage("https://github.com/stevegrubb/libcap-ng")
    set_description("Libcap-ng is a library for Linux that makes using posix capabilities easy.")

    add_urls("https://github.com/stevegrubb/libcap-ng/archive/refs/tags/$(version).tar.gz",
             "https://github.com/stevegrubb/libcap-ng.git")
    add_versions("v1.0", "c6d1d1bff16023846300bf73b6b06339a1c0753a9c0557500bc3d71e7764f865")
    add_versions("v0.9.3", "fe11ebbb55904763b3532f19069f13ec319042634620180a03bd4653d301563e")
    add_versions("v0.9.2", "df6910d996818848de92db9c05f96492e008c4e35f96a8673f9b7cc44f5cf813")
    add_versions("v0.9.1", "52418b8940f83dcc00dcd01d187e67c3399ff65f3fa558442e3a21b415cc46c0")
    add_versions("v0.8.5", "e4be07fdd234f10b866433f224d183626003c65634ed0552b02e654a380244c2")

    add_configs("utils", {description = "Build utilities.", default = true, type = "boolean"})

    add_deps("autotools")
    on_install("linux", function (package)
        local configs = {
            "--disable-dependency-tracking",
            "--without-python3"
        }
        table.insert(configs, "--with-debug=" .. (package:is_debug() and "yes" or "no"))

        local subdirs = {"src", "m4"}
        if package:config("utils") then
            table.insert(subdirs, "utils")
        end
        io.replace("Makefile.am", "SUBDIRS = src utils m4 docs", "SUBDIRS = " .. table.concat(subdirs, " "), {plain = true})
        io.replace("src/Makefile.am", "SUBDIRS = test", "SUBDIRS =", {plain = true})

        import("package.tools.autoconf").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("capng_setpid", {includes = "cap-ng.h"}))
    end)
