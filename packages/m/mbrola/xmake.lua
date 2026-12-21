package("mbrola")
    set_homepage("https://github.com/numediart/MBROLA")
    set_description("MBROLA speech synthesizer based on diphone concatenation")
    set_license("AGPL-3.0-or-later")

    add_urls("https://github.com/numediart/MBROLA.git")
    add_versions("2025.07.20", "274dead162f2826dc38c208fba92efeddb724c33")

    add_patches("2025.07.20", "patches/2025.07.20/input-fifo-readline-type.patch", "632a5856cb88308645fa26dfaadca0f6723730f39ce02681056ea6fbf7a942e9")
    add_patches("2025.07.20", "patches/2025.07.20/onechannel-nonmsvc-includes.patch", "3e6116b0ad03dd93cba72db7fafe5211846a174cda90df5df31a7dc29bd192ea")
    add_patches("2025.07.20", "patches/2025.07.20/endian-detection.patch", "23b91ed117dec9aef360a2b3a392f0ffb69d0764fd61e24615eb1af49d7fc859")
    add_patches("2025.07.20", "patches/2025.07.20/dll-define.patch", "d4d72b9fdcf9fb85ac06f087b0ad70e50db00b9de6f65df4bf7e6d232079e591")

    add_configs("standalone", {description = "Build standalone mbrola synthesizer", default = false, type = "boolean"})

    on_load(function (package)
        if package:is_plat("windows", "mingw", "msys") then
            package:add("defines", "TARGET_OS_DOS")
            if package:config("shared") then
                package:add("defines", "MBROLA_DLL")
            end
        end
    end)

    on_install(function (package)
        os.cp(path.join(package:scriptdir(), "port", "xmake.lua"), "xmake.lua")
        local configs = {standalone = package:config("standalone")}
        import("package.tools.xmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("init_MBR", {includes = {"common.h", "parser.h", "onechannel.h"}}))
    end)
