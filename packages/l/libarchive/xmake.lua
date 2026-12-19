package("libarchive")
    set_homepage("https://libarchive.org/")
    set_description("Multi-format archive and compression library")
    set_license("BSD-2-Clause")

    add_urls("https://libarchive.org/downloads/libarchive-$(version).tar.gz")
    add_urls("https://github.com/libarchive/libarchive/releases/download/v$(version)/libarchive-$(version).tar.gz")

    add_versions("3.8.11", "900fe9fc7237c2b04f090f3c3648de8fe597525771f5035016537ce2d667d12b")
    add_versions("3.8.9", "f5a6539059cf5e597dbeda37bfa4874b1e8dea063c8d93bf85a2b44af90a5bd4")
    add_versions("3.8.8", "038918ea315cdd446cc63acfe880d6011832bbe1711c887de5de5441b306c190")
    add_versions("3.8.7", "4b787cca6697a95c7725e45293c973c208cbdc71ae2279f30ef09f52472b9166")
    add_versions("3.8.6", "213269b05aac957c98f6e944774bb438d0bd168a2ec60b9e4f8d92035925821c")
    add_versions("3.8.5", "8a60f3a7bfd59c54ce82ae805a93dba65defd04148c3333b7eaa2102f03b7ffd")
    add_versions("3.8.4", "b2c75b132a0ec43274d2867221befcb425034cd038e465afbfad09911abb1abb")
    add_versions("3.7.7", "4cc540a3e9a1eebdefa1045d2e4184831100667e6d7d5b315bb1cbc951f8ddff")
    add_versions("3.7.2", "df404eb7222cf30b4f8f93828677890a2986b66ff8bf39dac32a804e96ddf104")
    add_versions("3.6.2", "ba6d02f15ba04aba9c23fd5f236bb234eab9d5209e95d1c4df85c44d5f19b9b3")
    add_versions("3.5.2", "5f245bd5176bc5f67428eb0aa497e09979264a153a074d35416521a5b8e86189")
    add_versions("3.5.1", "9015d109ec00bb9ae1a384b172bf2fc1dff41e2c66e5a9eeddf933af9db37f5a")

    add_deps("cmake")

    add_configs("openssl3", {description = "Enable use of OpenSSL.", default = true, type = "boolean"})
    add_configs("lzma",     {description = "Deprecated, use xz config instead", type = "boolean"})
    add_configs("xz",       {description = "Enable use of XZ/LZMA.", default = true, type = "boolean"})
    add_configs("zlib",     {description = "Enable use of GZIP/ZIP.",default = true, type = "boolean"})
    add_configs("bzip2",    {description = "Enable use of BZIP2.",   default = true, type = "boolean"})
    add_configs("lz4",      {description = "Enable use of LZ4.",     default = true, type = "boolean"})
    add_configs("lzo",      {description = "Enable use of LZO.",     default = true, type = "boolean"})
    add_configs("zstd",     {description = "Enable use of ZSTD.",    default = true, type = "boolean"})

    if is_plat("windows") then
        add_syslinks("advapi32", "bcrypt", "ws2_32", "shlwapi", "user32", "crypt32")
    end

    on_load(function (package)
        if package:config("lzma") ~= nil then
            wprint("package(libarchive): config 'lzma' is deprecated, use 'xz' instead")
        end

        if package:config("openssl3") then
            package:add("deps", "openssl3", {configs = {shared = package:config("shared")}})
        end
        if package:config("xz") then
            package:add("deps", "xz")
        end
        if package:config("zlib") then
            package:add("deps", "zlib")
        end
        if package:config("bzip2") then
            package:add("deps", "bzip2")
        end
        if package:config("lz4") then
            package:add("deps", "lz4")
        end
        if package:config("lzo") then
            package:add("deps", "lzo")
        end
        if package:config("zstd") then
            package:add("deps", "zstd")
        end
    end)

    on_install("windows", "linux", "macosx", function (package)
        local configs = {"-DENABLE_TEST=OFF",
                         "-DENABLE_WERROR=OFF",
                         "-DENABLE_CAT=OFF",
                         "-DENABLE_TAR=OFF",
                         "-DENABLE_CPIO=OFF",
                         "-DENABLE_PCREPOSIX=OFF",
                         "-DENABLE_LibGCC=OFF",
                         "-DENABLE_LIBGCC=OFF",
                         "-DENABLE_ICONV=OFF",
                         "-DENABLE_ACL=OFF",
                         "-DENABLE_EXPAT=OFF",
                         "-DENABLE_LIBXML2=OFF",
                         "-DENABLE_LIBB2=OFF"}

        table.insert(configs, "-DENABLE_OPENSSL=" .. (package:config("openssl3") and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_LZMA="    .. (package:config("xz")       and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_ZLIB="    .. (package:config("zlib")     and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_BZip2="   .. (package:config("bzip2")    and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_LZ4="     .. (package:config("lz4")      and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_LZO="     .. (package:config("lzo")      and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_ZSTD="    .. (package:config("zstd")     and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_CNG="     .. (package:is_plat("windows") and "ON" or "OFF"))

        table.insert(configs, "-DCMAKE_BUILD_TYPE="  .. (package:debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))

        if package:is_plat("windows") then
            table.insert(configs, "-DPOSIX_REGEX_LIB=NONE")
        end
        if not package:config("shared") then
            package:add("defines", "LIBARCHIVE_STATIC")
        end
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("archive_version_number", {includes = "archive.h"}))
    end)
