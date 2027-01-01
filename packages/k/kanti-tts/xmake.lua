package("kanti-tts")
    set_homepage("https://github.com/kantiai/kanti-tts-c")
    set_description("Offline English text to speech with the voice included, in 254 KB")
    set_license("Apache-2.0")

    add_urls("https://github.com/kantiai/kanti-tts-c/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/kantiai/kanti-tts-c.git")
    add_versions("1.0.1", "7aff6204f446ee272c07d986d8cb2e11e6a0cdd4b71182cb569c640f9bd741c0")

    add_deps("cmake")

    if is_plat("linux", "bsd") then
        add_syslinks("m", "pthread")
    end

    on_load("windows", "mingw", function (package)
        if package:config("shared") then
            package:add("defines", "KANTI_USE_DLL")
        end
    end)

    on_install(function (package)
        local configs = {"-DKANTI_BUILD_TESTS=OFF", "-DKANTI_BUILD_EXAMPLES=OFF"}
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("kanti_wav_to_file", {includes = "kanti.h"}))
    end)
