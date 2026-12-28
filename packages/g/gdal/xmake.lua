package("gdal")
    set_homepage("https://gdal.org/")
    set_description("GDAL is a translator library for raster and vector geospatial data formats by the Open Source Geospatial Foundation")
    set_license("MIT")

    add_urls("https://github.com/OSGeo/gdal/releases/download/v$(version)/gdal-$(version).tar.gz")
    add_versions("3.13.4", "5322358853bffd5d62f1123cfffb54197cfef71fb750fc5b5d549ad795f005ca")
    add_versions("3.13.3", "5e0c388d83da2d686cc00a40272882432cdb54edff43d4af173e532844a0a0ea")
    add_versions("3.13.2", "1051c33db1d9e6a05907ac07cd06f5ce8ac0658f317c3229774cc2198a6c1252")
    add_versions("3.13.1", "e04e9813bd215b56753d5554330c53be25f3df2d7ed7e6413a19e6b66751c675")
    add_versions("3.12.3", "1fdfe51181d08b9b83037b611da4de4a7cf1fca69e6564945ac99d3f7d0367dd")
    add_versions("3.12.2", "458a899feea38000258144517fedc6662ebba255971669d2901ba77e9e8fbf79")
    add_versions("3.12.1", "266cbadf8534d1de831db8834374afd95603e0a6af4f53d0547ae0d46bd3d2d1")
    add_versions("3.11.3", "54638f6990f84c16142d93c9daaafaf1eab0a6a61538162095c334de086ef91f")
    add_versions("3.11.1", "21f1806070ccff697946ba5df5a0ec9ee9ecfcbb7e7e6163f2c61466883e23f8")
    add_versions("3.10.2", "ca710aab81eb4d638f5dbd4f03d4d4b902aeb6ee73a3d4a8c5e966b6b648b0da")
    add_versions("3.10.0", "946ef444489bedbc1b04bd4c115d67ae8d3f3e4a5798d5a2f1cb2a11014105b2")
    add_versions("3.9.3", "f293d8ccc6b98f617db88f8593eae37f7e4b32d49a615b2cba5ced12c7bebdae")
    add_versions("3.9.2", "c9767e79ca7245f704bfbcb47d771b2dc317d743536b78d648c3e92b95fbc21e")
    add_versions("3.9.1", "46cd95ad0f270af0cd317ddc28fa5e0a7ad0b0fd160a7bd22909150df53e3418")
    add_versions("3.9.0", "3b29b573b60d156cf160805290474b625c4197ca36a79fd14f83ec8f77f29ba0")
    add_versions("3.8.5", "0c865c7931c7e9bb4832f50fb53aec8676cbbaccd6e55945011b737fb89a49c2")
    add_versions("3.5.1", "7c4406ca010dc8632703a0a326f39e9db25d9f1f6ebaaeca64a963e3fac123d1")

    -- Fix for libc++
    -- OSGeo/gdal#15302
    add_patches(">=3.13.1 <=3.13.4", "patches/3.13.1/missing-cstdlib.patch", "eb17aaa63c3e2df9a3cc39db0665780fb89bbec009e3391b12e39b2ca82a37d9")
    -- OSGeo/gdal#15444 (clang-cl and libc++)
    add_patches(">=3.13.1 <=3.13.4", "patches/3.13.1/clang-cl-simd.patch", "2a156cc71aff9910cfd34f43215a9f5b0f706b438208e9c3762b135c66cac394")
    -- Backport OSGeo/gdal#14743 for incomplete GeoTIFF overview types with older libc++.
    add_patches(">=3.13.1 <=3.13.4", "patches/3.13.1/gtiff-jpeg-overview.patch", "eee17698dea3d5ecc3cedd31c9deddb022398cbd9b68f9bc75570d7983f58716")

    if is_plat("android") then
        -- NDK r22 needs explicit stream headers and ARMv7 link checks for lseek64 and __aeabi_d2h.
        add_patches(">=3.13.1 <=3.13.4", "patches/3.13.1/android-armv7.patch", "8dd89814dad7f0ffa016447f1b84245d5d7df682f12a36b38d165b90935ac520")
    end

    add_deps("cmake")
    add_configs("apps", {description = "Build GDAL applications.", default = false, type = "boolean"})
    add_configs("curl", {description = "Use CURL.", default = false, type = "boolean"})
    add_configs("geos", {description = "Use GEOS.", default = false, type = "boolean"})
    add_configs("gif", {description = "Use GIF.", default = false, type = "boolean"})
    add_configs("iconv", {description = "Use Iconv.", default = false, type = "boolean"})
    add_configs("jpeg", {description = "Use JPEG.", default = false, type = "boolean"})
    add_configs("openjpeg", {description = "Use OpenJPEG.", default = true, type = "boolean"})
    add_configs("openssl", {description = "Use OpenSSL.", default = false, type = "boolean"})
    add_configs("png", {description = "Use PNG.", default = false, type = "boolean"})
    add_configs("sqlite3", {description = "Use SQLite3.", default = false, type = "boolean"})
    add_configs("tiff", {description = "Use libtiff.", default = false, type = "boolean"})
    add_configs("xercesc", {description = "Use Xerces-C.", default = false, type = "boolean"})

    if is_plat("windows") then
        add_syslinks("wsock32", "ws2_32")
    end

    on_load(function (package)
        package:add("deps", "proj", {configs = {curl = package:config("curl"), shared = package:config("shared")}})

        if package:config("sqlite3") then
            -- The GeoPackage driver requires SQLite's R*Tree module.
            package:add("deps", "sqlite3", {configs = {rtree = true}})
        end

        local configdeps = {
            curl = "libcurl",
            geos = "geos",
            gif = "giflib",
            iconv = "libiconv",
            jpeg = "libjpeg-turbo",
            openjpeg = "openjpeg",
            openssl = "openssl3",
            png = "libpng",
            tiff = "libtiff",
            xercesc = "xerces-c",
        }

        for name, dep in pairs(configdeps) do
            if package:config(name) then
                package:add("deps", dep)
            end
        end
    end)

    on_install("windows|x86", "windows|x64", "macosx", "linux", "android", function (package)
        local configs = {
            "-DBUILD_TESTING=OFF",
            "-DGDAL_USE_EXTERNAL_LIBS=OFF",
            "-DBUILD_JAVA_BINDINGS=OFF", "-DBUILD_CSHARP_BINDINGS=OFF", "-DBUILD_PYTHON_BINDINGS=OFF"
        }
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))
        table.insert(configs, "-DBUILD_APPS=" .. (package:config("apps") and "ON" or "OFF"))

        if package:is_plat("android") then
            -- GDAL's CMakeLists.txt probes Python even with bindings off, which fails under CMP0190.
            -- TODO: Remove when a clean configure skips find_package(Python) with bindings disabled.
            table.insert(configs, "-DCMAKE_DISABLE_FIND_PACKAGE_Python=ON")
        end

        -- Earlier releases need SSSE3 but lack the AVX2 helpers patched by OSGeo/gdal#15444.
        if package:version() and package:version():lt("3.13.1") and
           package:is_plat("windows") and package:has_tool("cxx", "clang_cl") then
            table.insert(configs, "-DGDAL_SSSE3_FLAG=/clang:-mssse3")
        end

        local packagedeps = {"proj"}
        if package:config("curl") then
            table.insert(packagedeps, "libcurl")
            table.insert(configs, "-DGDAL_USE_CURL=ON")

            if not package:dep("libcurl"):config("shared") then
                table.insert(configs, "-DCURL_USE_STATIC_LIBS=ON")
            end
        end
        if package:config("geos") then
            table.insert(packagedeps, "geos")
            table.insert(configs, "-DGDAL_USE_GEOS=ON")
        end
        if package:config("gif") then
            table.insert(packagedeps, "giflib")
            table.insert(configs, "-DGDAL_USE_GIF=ON")
        end
        if package:config("iconv") then
            table.insert(packagedeps, "libiconv")
            table.insert(configs, "-DGDAL_USE_ICONV=ON")
        end
        if package:config("jpeg") then
            table.insert(packagedeps, "libjpeg-turbo")
            table.insert(configs, "-DGDAL_USE_JPEG=ON")
        end
        if package:config("openjpeg") then
            table.insert(packagedeps, "openjpeg")
            table.insert(configs, "-DGDAL_USE_OPENJPEG=ON")
        end
        if package:config("openssl") then
            table.insert(packagedeps, "openssl3")
            table.insert(configs, "-DGDAL_USE_OPENSSL=ON")
        end
        if package:config("png") then
            table.insert(packagedeps, "libpng")
            table.insert(configs, "-DGDAL_USE_PNG=ON")
        end
        if package:config("sqlite3") then
            table.insert(packagedeps, "sqlite3")
            table.insert(configs, "-DGDAL_USE_SQLITE3=ON")
        end
        if package:config("tiff") then
            table.insert(packagedeps, "libtiff")
            table.insert(configs, "-DGDAL_USE_TIFF=ON")
        end
        if package:config("xercesc") then
            table.insert(packagedeps, "xerces-c")
            table.insert(configs, "-DGDAL_USE_XERCESC=ON")
        end

        -- GDAL 3.12.0 and later enable /MP, which implies /FS on MSVC.
        local cxflags
        if package:debug() and package:is_plat("windows") and package:has_tool("cxx", "cl") and
           package:version() and package:version():lt("3.12.0") then
            cxflags = "/FS"
        end
        import("package.tools.cmake").install(package, configs,
            {cxflags = cxflags, packagedeps = packagedeps})
        if package:config("apps") then
            package:addenv("PATH", "bin")
        end
    end)

    on_test(function (package)
        assert(package:has_cxxfuncs("GDALAllRegister", {configs = {languages = "c++11"}, includes = "ogrsf_frmts.h"}))
    end)
