package("lerc")
    set_homepage("https://github.com/esri/lerc")
    set_description("Limited Error Raster Compression")
    set_license("Apache-2.0")

    add_urls("https://github.com/Esri/lerc/archive/refs/tags/$(version).tar.gz",
             "https://github.com/Esri/lerc.git")

    add_versions("v4.3.0", "28d74992e0bc0f13ecdda1dd9ca3b40b1a87009369b9ec5a599853f6f311fee7")
    add_versions("v4.2.0", "a1fb593ed1fcb5b38800caf3c4454f872745202e961d00d745e53d81447e17c9")
    add_versions("v4.1.1", "fe2860e10635166cd9f2144e429ec6b870d471e9957f5812ba2da0973770b022")
    add_versions("v4.1.0", "f05b24d2368becab9144873878655bb718910631550d4f786262378c16ab94a7")
    add_versions("v4.0.0", "91431c2b16d0e3de6cbaea188603359f87caed08259a645fd5a3805784ee30a0")

    add_deps("cmake")

    if is_plat("wasm") then
        add_configs("shared", {description = "Build shared library.", default = false, type = "boolean", readonly = true})
    end

    on_install(function (package)
        local configs = {}
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        if package:config("shared") then
            table.insert(configs, "-DBUILD_SHARED_LIBS=ON")
        else
            table.insert(configs, "-DBUILD_SHARED_LIBS=OFF")
            if package:is_plat("windows", "mingw") then
                package:add("defines", "LERC_STATIC")
            end
        end
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("lerc_computeCompressedSize", {includes = "Lerc_c_api.h"}))
    end)
