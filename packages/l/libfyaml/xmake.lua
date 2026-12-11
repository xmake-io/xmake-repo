package("libfyaml")
    set_homepage("https://github.com/pantoniou/libfyaml")
    set_description("Fully feature complete YAML parser and emitter, supporting the latest YAML spec and passing the full YAML testsuite.")
    set_license("MIT")

    add_urls("https://github.com/pantoniou/libfyaml/archive/refs/tags/$(version).tar.gz",
             "https://github.com/pantoniou/libfyaml.git")

    add_versions("v0.9.6", "2d016379a69f6cf6beaf06d12bcefe1ad1784bab28fbb41a6fa8d49d25f1bc0a")
    add_versions("v0.9.5", "bbb0ce413003e665b8bce1c167640f069ad10491a0c05937b41aa7a2c3f1d139")
    add_versions("v0.9.2", "979be4f6ba463c6d1a5b0d25c780486ae09c78477228e0af9368690e90a95698")
    add_versions("v0.9", "927306fc85c7566904751766d36178650766b34e59ce56882eaa5b60f791668c")

    -- Fix 32-bit builds and size decoding.
    add_patches("v0.9.6", "https://github.com/pantoniou/libfyaml/commit/0982fcefc6a16d4c8cb5b06747d3fc8e630de3ae.patch", "012679e4c2e5b3d02ef3fdc7b5d55202d90b4ab5ab022e96086702fb1d5da3b9")
    add_patches("v0.9.6", "https://github.com/pantoniou/libfyaml/commit/9192deaac095f9881cc1e5756dede683f36b09d6.patch", "8c8ed909c365761291345801746303c85948c373258c7a4f5dd57cfee647bb01")

    add_deps("cmake")

    on_load("linux", "android", "cross", function (package)
        package:add("syslinks", "m")
    end)

    if on_check then
        on_check("android", function (package)
            local ndk = package:toolchain("ndk")
            local ndk_sdkver = ndk:config("ndk_sdkver")
            assert(ndk_sdkver and tonumber(ndk_sdkver) > 21, "package(libfyaml) require ndk api level > 21")
        end)
    end

    on_install("linux", "macosx", "android", "iphoneos", "cross", function (package)
        io.replace("CMakeLists.txt", "-fPIC", "", {plain = true})

        local configs = {"-DBUILD_TESTING=OFF", "-DENABLE_LIBCLANG=OFF"}
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_ASAN=" .. (package:config("asan") and "ON" or "OFF"))
        if package:is_plat("linux", "android", "cross") then
            -- Keep the library name when CMake cannot locate libm for cross-compilers.
            table.insert(configs, "-DLIBM:STRING=m")
        end
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("fy_node_by_path", {includes = "libfyaml.h"}))
    end)
