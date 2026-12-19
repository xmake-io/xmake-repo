package("sonic")
    set_homepage("https://github.com/waywardgeek/sonic")
    set_description("Simple library to speed up or slow down speech")
    set_license("Apache-2.0")

    add_urls("https://github.com/waywardgeek/sonic.git")
    add_versions("2026.03.14", "b93885dcb70aae50c6f76b0fe4e0868f029a077e")

    add_configs("spectrogram", {description = "Enable spectrogram support (requires fftw)", default = false, type = "boolean"})

    if is_plat("linux", "bsd", "android") then
        add_syslinks("m")
    end

    on_load(function (package)
        if package:config("spectrogram") then
            package:add("deps", "fftw")
            package:add("defines", "SONIC_SPECTROGRAM")
        end
    end)

    on_install(function (package)
        io.writefile("xmake.lua", [[
            add_rules("mode.debug", "mode.release")
            option("spectrogram", {default = false, defines = "SONIC_SPECTROGRAM"})
            if has_config("spectrogram") then
                add_requires("fftw")
            end

            target("sonic")
                set_kind("$(kind)")
                set_languages("ansi")
                add_files("sonic.c")
                add_headerfiles("sonic.h")
                add_options("spectrogram")
                if is_plat("windows", "mingw") and is_kind("shared") then
                    add_rules("utils.symbols.export_all")
                end
                if is_plat("linux", "bsd", "android") then
                    add_syslinks("m")
                end
                if has_config("spectrogram") then
                    add_files("spectrogram.c")
                    add_packages("fftw")
                end
        ]])
        import("package.tools.xmake").install(package, {spectrogram = package:config("spectrogram")})
    end)

    on_test(function (package)
        assert(package:has_cfuncs("sonicCreateStream", {includes = "sonic.h"}))
    end)