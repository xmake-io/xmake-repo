package("libeconf")
    set_homepage("https://github.com/openSUSE/libeconf")
    set_description("A highly flexible and extensible library for parsing and managing configuration files.")
    set_license("MIT")

    add_urls("https://github.com/openSUSE/libeconf/archive/refs/tags/$(version).tar.gz",
             "https://github.com/openSUSE/libeconf.git")

    add_versions("v0.8.8", "5a11e1153a9b1d8c0b514d9c341b7509c35ebc2a5b2dcfdff82b925a46b6bbd9")
    add_versions("v0.8.6", "0d4ae78a5924e1af0e1c4fe9e538cb62d507dfb6f50b827654f89caabe83a33b")
    add_versions("v0.8.4", "7c311d55237f1fc6ac437caca194d170c9cae314235d60a9fbf11e980114e25e")
    add_versions("v0.8.3", "c8855f08d64c06b57a5028a14eec6ddde5e35124f9718031d592b44d8e091f83")
    add_versions("v0.8.2", "00f1f5d6a053e7934375eb7a9faddf5eec26ddc6c702b579cf50ef598dead9df")
    add_versions("v0.8.0", "d50b7135483f13c1a6229a293bd5fdac77b1d827607c72cc61d13be56f58aaa2")
    add_versions("v0.7.10", "e8fee300cbbae11287d2682d185d946a1ffbd23bf02b4f97d68f2df34d8de07f")

    add_configs("tools", {description = "Build tools", default = false, type = "boolean"})
    if is_plat("wasm") then
        add_configs("shared", {description = "Build shared library.", default = false, type = "boolean", readonly = true})
    end

    add_deps("cmake")

    on_install("!windows and !mingw", function (package)
        io.replace("CMakeLists.txt", "add_subdirectory(doc)", "", {plain = true})
        if not package:config("tools") then
            io.replace("CMakeLists.txt", "add_subdirectory(util)", "", {plain = true})
        end
        if package:is_plat("macosx") then
            io.replace("lib/CMakeLists.txt", [[LINK_FLAGS "-Wl,--no-undefined -Wl,--no-undefined-version -Wl,--version-script,\"${PROJECT_SOURCE_DIR}/lib/libeconf.map\""]], "", {plain = true})
        end

        local configs = {}
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("econf_readFile", {includes = "libeconf.h"}))
    end)
