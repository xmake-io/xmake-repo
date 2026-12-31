package("libseccomp")
    set_homepage("https://github.com/seccomp/libseccomp")
    set_description("The libseccomp library provides an easy to use, platform independent, interface to the Linux Kernel's syscall filtering mechanism.")
    set_license("LGPL-2.1")

    add_urls("https://github.com/seccomp/libseccomp/releases/download/v$(version)/libseccomp-$(version).tar.gz",
             "https://github.com/seccomp/libseccomp.git")
    add_versions("2.6.2", "6b845d352c6d7887d8d134c43d86850d40f5dcee11ad1675c18197ae4d869d42")
    add_versions("2.6.1", "501f66c667225d53791b97e1d7cf85ab764c297d04881f60f38f451c4b0ee1be")
    add_versions("2.6.0", "83b6085232d1588c379dc9b9cae47bb37407cf262e6e74993c61ba72d2a784dc")

    add_configs("tools", {description = "Build tools.", default = false, type = "boolean"})

    add_deps("gperf")
    on_load(function (package)
        if package:gitref() then
            package:add("deps", "autotools")
        end
    end)

    on_install("linux", function (package)
        local configs = {
            "--disable-dependency-tracking",
            "--disable-python"
        }

        local subdirs = {"include", "src"}
        if package:config("tools") then
            table.insert(subdirs, "tools")
        end
        io.replace("Makefile.in", "include src tools tests doc", table.concat(subdirs, " "), {plain = true})

        import("package.tools.autoconf").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("seccomp_version", {includes = "seccomp.h"}))
    end)
