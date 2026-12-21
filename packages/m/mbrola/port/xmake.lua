add_rules("mode.debug", "mode.release")

option("standalone", {default = false, description = "Build standalone mbrola synthesizer"})

local common_includedirs = {
    "Parser",
    "Standalone",
    "Misc",
    "LibOneChannel",
    "LibMultiChannel",
    "Engine",
    "Database"
}

target("mbrola")
    set_kind("$(kind)")
    add_includedirs(common_includedirs)

    add_files("Engine/*.c", "Database/*.c", "Misc/*.c", "Parser/*.c")
    add_files("LibOneChannel/onechannel.c")

    add_headerfiles("Engine/(*.h)")
    add_headerfiles("Database/(*.h)")
    add_headerfiles("Misc/(*.h)")
    add_headerfiles("Parser/(*.h)")
    add_headerfiles("LibOneChannel/(onechannel.h)")

    -- enabled by default in upstream Makefile
    add_defines("ROMDATABASE_STORE", "ROMDATABASE_INIT")

    if is_plat("windows", "mingw", "msys") then
        add_defines("TARGET_OS_DOS")
    end

    if is_plat("windows", "mingw", "msys") or is_arch("i386", "x86", "x64", "x86_64") then
        add_defines("LITTLE_ENDIAN")
    end

    if is_kind("shared") then
        if is_plat("windows", "mingw", "msys") then
            add_defines("DLL")
            add_files("VisualC/mbrolalib/dllmain.c")
            add_files("VisualC/mbrolalib/mbrola.def")
        else
            add_defines("LIBRARY")
        end
    else
        add_defines("LIBRARY")
    end

    if not is_plat("windows", "mingw", "msys") then
        add_syslinks("m")
    end

    if is_plat("linux", "bsd", "android", "cross") then
        add_defines("_XOPEN_SOURCE=600")
    end

if has_config("standalone") then
    target("mbrola-bin")
        set_kind("binary")
        set_basename("mbrola")
        add_includedirs(common_includedirs)

        add_files("Engine/*.c", "Database/*.c", "Misc/*.c", "Parser/*.c")
        add_files("Standalone/synth.c")

        add_defines("ROMDATABASE_STORE", "ROMDATABASE_INIT")

        if is_plat("windows", "mingw", "msys") then
            add_defines("TARGET_OS_DOS")
        else
            add_defines("SIGNAL")
            add_syslinks("m")
        end

        if is_plat("windows", "mingw", "msys") or is_arch("i386", "x86", "x64", "x86_64") then
            add_defines("LITTLE_ENDIAN")
        end

        if is_plat("linux", "bsd", "android", "cross") then
            add_defines("_XOPEN_SOURCE=600")
        end
end
