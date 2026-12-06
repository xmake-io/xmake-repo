package("iniparser")
    set_homepage("http://ndevilla.free.fr/iniparser")
    set_description("ini file parser")
    set_license("MIT")

    add_urls("https://github.com/ndevilla/iniparser/archive/refs/tags/$(version).tar.gz",
             "https://github.com/ndevilla/iniparser.git")

    add_versions("v4.3.2", "e9eb6be555c30fbef87e5a07333fcff6ef8c5bbbdc5710321bbad7ebae0612a7")
    add_versions("v4.2.6", "a0bd370713a744b1fa8ec27bba889ebf9dbd43060ec92e07fbe91fb43e3cb3ac")

    on_install(function (package)
        if os.isfile("cmake/version.h.in") then
            local major, minor, patch = io.readfile("CMakeLists.txt"):match("VERSION%s+(%d+)%.(%d+)%.(%d+)")
            assert(major and minor and patch, "package(iniparser): cannot determine upstream version")
            local version_header = io.readfile("cmake/version.h.in")
            version_header = version_header:gsub("@PROJECT_VERSION_MAJOR@", major)
            version_header = version_header:gsub("@PROJECT_VERSION_MINOR@", minor)
            version_header = version_header:gsub("@PROJECT_VERSION_PATCH@", patch)
            io.writefile("src/version.h", version_header)
        end
        io.writefile("xmake.lua", [[
            add_rules("mode.release", "mode.debug")
            target("iniparser")
                set_kind("$(kind)")
                add_files("src/*.c")
                add_headerfiles("src/*.h", {prefixdir = "iniparser"})
                if is_plat("windows") and is_kind("shared") then
                    add_rules("utils.symbols.export_all")
                end
        ]])
        import("package.tools.xmake").install(package)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("iniparser_dump_ini", {includes = "iniparser/iniparser.h"}))
    end)
