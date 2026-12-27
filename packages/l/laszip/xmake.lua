package("laszip")
    set_homepage("https://laszip.org/")
    set_description("Lossless compression and decompression of LAS point clouds.")
    set_license("Apache-2.0")

    add_urls("https://github.com/LASzip/LASzip/archive/refs/tags/$(version).tar.gz",
             "https://github.com/LASzip/LASzip.git")

    add_versions("3.5.0", "6e9baac8689dfd2e1502ceafabb20c62b6cd572744d240fb755503fd57c2a6af")

    -- Fix the version, keep C++17 and xmake's MSVC runtime, and skip the runtime loader.
    add_patches("3.5.0", "patches/3.5.0/cmake.patch", "520f526324a3f7390d38be823d7e2f0d1c55e42369347b9f69306900ee1ab5c2")
    -- Backport the FileDelete and <cstdint> changes from LASzip/LASzip@93e26e2 for iOS and MinGW.
    add_patches("3.5.0", "patches/3.5.0/mydefs.patch", "e3349a8f8ab096c5e27ac66fdbf8783dafe36e6458895592afbebf2f75453b53")
    -- Backport PR LASzip/LASzip#132 to match _stat64() with MinGW's struct _stat64.
    add_patches("3.5.0", "patches/3.5.0/mingw.patch", "499088a10b97967ce2943adc78b59655ec4b22d145b482c1c109346cddc45766")

    add_deps("cmake")
    add_includedirs("include", "include/laszip")
    add_links(is_plat("windows", "mingw") and "laszip3" or "laszip")

    on_load("windows", "mingw", function (package)
        if package:config("shared") then
            package:add("defines", "LASZIP_DYN_LINK")
        end
    end)

    on_install(function (package)
        local configs = {}
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DLASZIP_BUILD_STATIC=" .. (package:config("shared") and "OFF" or "ON"))
        if package:is_plat("windows", "mingw") and not package:config("shared") then
            -- Prevent consumers of the static library from exporting the LASzip API.
            io.replace("src/laszip_dll.cpp", "#define LASZIP_DYN_LINK", "", {plain = true})
        end
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                laszip_POINTER handle = nullptr;
                laszip_create(&handle);
                laszip_destroy(handle);
            }
        ]]}, {configs = {languages = "c++17"}, includes = "laszip/laszip_api.h"}))
    end)
