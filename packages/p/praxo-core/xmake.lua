package("praxo-core")
    set_homepage("https://github.com/axisvela/praxo-core")
    set_description("Embeddable C agent runtime with policy, tools, streaming, and plugin hosts")
    set_license("MIT")

    add_urls("https://github.com/axisvela/praxo-core/archive/refs/tags/c/v$(version).tar.gz")
    add_versions("0.29.0", "b2797e11ea769c6f6c652a1d9205c5e0a74772922f53fd59b14e0bb3be050dad")
    add_versions("0.21.0", "a8215004552a16494d359b8c88fbc2458d31beecb4afaac0ea7dbe24471f0446")
    add_versions("0.20.1", "27cbfcdd160f0ec4f0826195a8ea08839a7ab0ea92f540579b103d70bbfe817a")
    add_versions("0.20.0", "c13d99c8d7c7cdcf6bbd53d119875dea5377de50c4108890bf490d8c1b7410dc")
    add_versions("0.18.0", "64046f2251d5a9e0c44276307ef16ff5036538cf45b88fd5337b71ef8ae798cd")
    add_versions("0.17.0", "3180b76f7d1a713e1bb406823517303c61e851f60060179e0884ab532781376a")
    add_versions("0.16.0", "9942a9fce2f80145d8411138da53ff9dcf32027526fa7b2a6d6d8f47abf186c7")
    add_versions("0.13.0", "ec14a35a635da7569ccc3d3a986cfbcd93d210c2a8e1c74f078654b18c92b136")
    add_patches("0.13.0", "patches/0.13.0/mingw-time.patch", "a568b06946594effec7dca08f440ecdf09a2b788ddc9c79f95a05cc3b45ffe6a")

    add_configs("shared", {description = "Build shared library.", default = false, type = "boolean", readonly = true})

    add_deps("cmake")
    add_links("praxo_core")

    if is_plat("windows", "mingw") then
        add_syslinks("bcrypt")
    else
        add_syslinks("m")
    end

    if is_plat("linux", "bsd") then
        add_syslinks("pthread")
    end

    if on_check then
        on_check("android", function (package)
            local ndk_sdkver = package:toolchain("ndk"):config("ndk_sdkver")
            assert(ndk_sdkver and tonumber(ndk_sdkver) >= 28, "package(praxo-core): requires Android API level >= 28 for posix_spawn")
        end)
    end

    on_install("!wasm", function (package)
        os.cd("language/c")
        import("package.tools.cmake").install(package, {"-DBUILD_TESTING=OFF"})
    end)

    on_test(function (package)
        assert(package:has_cfuncs("px_plugin_process_start_simple", {includes = "praxo_plugin_process.h"}))
    end)
