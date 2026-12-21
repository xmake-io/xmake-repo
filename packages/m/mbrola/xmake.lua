package("mbrola")
    set_homepage("https://github.com/numediart/MBROLA")
    set_description("MBROLA speech synthesizer based on diphone concatenation")
    set_license("AGPL-3.0-or-later")

    add_urls("https://github.com/numediart/MBROLA.git")
    add_versions("2025.07.20", "274dead162f2826dc38c208fba92efeddb724c33")

    add_configs("standalone", {description = "Build standalone mbrola synthesizer", default = false, type = "boolean"})

    on_load(function (package)
        if package:is_plat("windows", "mingw", "msys") then
            package:add("defines", "TARGET_OS_DOS")
        end
        if package:is_plat("windows", "mingw", "msys") or package:is_arch("i386", "x86", "x64", "x86_64") then
            package:add("defines", "LITTLE_ENDIAN")
        end
    end)

    on_install(function (package)
        io.replace("Parser/input_fifo.c",
            "static int readline_InputFifo(Input* in, char *line, int size)",
            "static long readline_InputFifo(Input* in, char *line, int size)", {plain = true})
        os.cp(path.join(package:scriptdir(), "port", "xmake.lua"), "xmake.lua")
        local configs = {standalone = package:config("standalone")}
        import("package.tools.xmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("init_MBR", {includes = {"common.h", "parser.h", "onechannel.h"}}))
    end)
