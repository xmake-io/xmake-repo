package("rnnoise")
    set_homepage("https://gitlab.xiph.org/xiph/rnnoise")
    set_description("Recurrent neural network for audio noise reduction")
    set_license("BSD-3-Clause")

    add_urls("https://github.com/xiph/rnnoise.git")
    add_versions("2025.02.23", "70f1d256acd4b34a572f999a05c87bf00b67730d")

    add_resources("2025.02.23", "model",
        "https://media.xiph.org/rnnoise/models/rnnoise_data-0a8755f8e2d834eff6a54714ecc7d75f9932e845df35f8b59bc52a7cfe6e8b37.tar.gz",
        "0a8755f8e2d834eff6a54714ecc7d75f9932e845df35f8b59bc52a7cfe6e8b37")

    add_configs("x86_rtcd", {description = "Enable x86 runtime CPU detection (SSE4.1/AVX2)", default = false, type = "boolean"})

    on_install(function (package)
        -- Model files required by build
        os.cp(package:resourcedir("model") .. "/src/rnnoise_data.*", "src")
        os.cp(path.join(package:scriptdir(), "port", "xmake.lua"), "xmake.lua")

        local configs = {}
        if package:config("x86_rtcd") and package:is_arch("i386", "x86", "x64", "x86_64") then
            configs.x86_rtcd = true
        end
        import("package.tools.xmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("rnnoise_create", {includes = "rnnoise.h"}))
    end)
