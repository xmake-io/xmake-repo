package("libusb")
    set_homepage("https://libusb.info")
    set_description("A cross-platform library to access USB devices ")
    set_license("LGPL-2.1")

    add_urls("https://github.com/libusb/libusb/archive/refs/tags/$(version).tar.gz",
             "https://github.com/libusb/libusb.git")

    add_versions("v1.0.30", "2ae28adb0bb9558c86135c4e1c11b320b0805461e207a64a6e520a114094bf07")
    add_versions("v1.0.29", "7c2dd39c0b2589236e48c93247c986ae272e27570942b4163cb00a060fcf1b74")
    add_versions("v1.0.28", "378b3709a405065f8f9fb9f35e82d666defde4d342c2a1b181a9ac134d23c6fe")
    add_versions("v1.0.27", "e8f18a7a36ecbb11fb820bd71540350d8f61bcd9db0d2e8c18a6fb80b214a3de")
    add_versions("v1.0.26", "a09bff99c74e03e582aa30759cada218ea8fa03580517e52d463c59c0b25e240")

    add_resources(">=1.0.26", "libusb-cmake", "https://github.com/libusb/libusb-cmake.git", "c8477c10ac2ac6b1718d4d498e102b9f18b776f5")

    add_patches("v1.0.26", "patches/windows-add-clock-gettime-check.patch", "38cc23fd5a9c2445951dbe6c6f19e677d333f82332ff5be18a4f362637265f0d")
    -- https://github.com/libusb/libusb/commit/9b2913977f7af7354301badd7412a910c510e178
    add_patches(">=1.0.27 <=1.0.30", "patches/emscripten-atomic-headers.patch", "e766201e8477a401ae60a281ab5547167c63e10bc3382d027221a6f2a1904fbe")

    if is_plat("macosx") then
        add_extsources("brew::libusb")
    elseif is_plat("linux") then
        add_extsources("apt::libusb-dev", "pacman::libusb")
    elseif is_plat("mingw") and is_subhost("msys") then
        add_extsources("pacman::libusb")
    end

    if is_plat("windows", "mingw") then
        add_syslinks("kernel32", "user32")
    elseif is_plat("macosx") then
        add_frameworks("CoreFoundation", "IOKit", "Security")
    elseif is_plat("android") then
        add_syslinks("android", "log")
    elseif is_plat("linux", "cross", "bsd", "wasm") then
        add_syslinks("pthread")
    end

    add_deps("cmake")
    if is_plat("linux", "cross") then
        add_deps("eudev")
        add_syslinks("udev")
    end

    add_includedirs("include", "include/libusb-1.0")
    -- https://github.com/emscripten-core/emscripten/issues/13017
    if is_plat("wasm") then
        add_ldflags("--bind", "-s ASYNCIFY=1")
    end

    on_check("wasm", function (package)
        if package:version() and package:version():le("1.0.26") then
            raise("package(libusb <=1.0.26) unsupported platform!")
        end
    end)

    -- @see https://github.com/libusb/libusb-cmake/issues/33#issuecomment-3028680966
    on_install("!iphoneos and !bsd", function (package)
        local dir = package:resourcefile("libusb-cmake")
        os.cp(path.join(dir, "CMakeLists.txt"), os.curdir())
        os.cp(path.join(dir, "config.h.in"), os.curdir())
        io.replace("CMakeLists.txt",
            [[get_filename_component(LIBUSB_ROOT "libusb/libusb" ABSOLUTE)]],
            [[get_filename_component(LIBUSB_ROOT "libusb" ABSOLUTE)]], {plain = true})

        import("devel.git").apply(path.join(package:scriptdir(), "patches", "libusb-cmake-pkgconfig.patch"))

        local configs = {}
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))

        local opt = {}
        if package:is_plat("linux", "cross") then
            opt.packagedeps = {"eudev"}
        end
        if package:config("shared") and package:is_plat("macosx") then
            opt.shflags = {"-framework", "CoreFoundation", "-framework", "IOKit", "-framework", "Security"}
        end
        import("package.tools.cmake").install(package, configs, opt)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("libusb_init", {includes = "libusb-1.0/libusb.h"}))
    end)
