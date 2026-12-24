package("wolfssl")
    set_homepage("https://www.wolfssl.com")
    set_description("The wolfSSL library is a small, fast, portable implementation of TLS/SSL for embedded devices to the cloud.  wolfSSL supports up to TLS 1.3!")
    set_license("GPL-2.0")

    add_urls("https://github.com/wolfSSL/wolfssl/archive/refs/tags/v$(version)-stable.tar.gz",
             "https://github.com/wolfSSL/wolfssl.git")

    add_versions("5.7.2", "0f2ed82e345b833242705bbc4b08a2a2037a33f7bf9c610efae6464f6b10e305")
    add_versions("5.6.6", "3d2ca672d41c2c2fa667885a80d6fa03c3e91f0f4f72f87aef2bc947e8c87237")
    add_versions("5.6.4", "031691906794ff45e1e792561cf31759f5d29ac74936bc8dffb8b14f16d820b4")
    add_versions("5.6.3", "2e74a397fa797c2902d7467d500de904907666afb4ff80f6464f6efd5afb114a")
    add_versions("5.6.2", "eb252f6ca8d8dcc2a05926dfafbc42250fea78e5e07b4689c3fc26ad69d2dd73")
    add_versions("5.3.0", "1a3bb310dc01d3e73d9ad91b6ea8249d081016f8eef4ae8f21d3421f91ef1de9")

    add_configs("quic", {description = "Enable QUIC support", default = false, type = "boolean"})
    add_configs("curl", {description = "Enable CURL support", default = false, type = "boolean"})
    add_configs("asio", {description = "Enable asio support", default = false, type = "boolean"})
    add_configs("oqs", {description = "Enable integration with the OQS (Open Quantum Safe) liboqs library", default = false, type = "boolean"})
    add_configs("openssl_extra", {description = "Enable extra OpenSSL API, size+", default = false, type = "boolean"})
    add_configs("openssl_all", {description = "Enable all OpenSSL API, size++", default = false, type = "boolean"})
    add_configs("tls13", {description = "Enable TLS 1.3", default = true, type = "boolean"})
    add_configs("sni", {description = "Enable Server Name Indication (SNI) extension", default = true, type = "boolean"})
    add_configs("alt_cert_chains", {description = "Enable alternative certificate chains (cross-signed roots)", default = false, type = "boolean"})

    if is_plat("windows", "mingw") then
        add_syslinks("ws2_32", "crypt32", "advapi32")
    elseif is_plat("linux", "bsd") then
        add_syslinks("pthread", "m")
    elseif is_plat("macosx", "iphoneos") then
        add_frameworks("CoreFoundation", "Security")
    end

    add_deps("cmake")

    -- wolfSSL's CMakeLists.txt names its OpenSSL compatibility switches
    -- WOLFSSL_OPENSSLEXTRA / WOLFSSL_OPENSSLALL (no underscore before EXTRA/ALL),
    -- so map package configs explicitly instead of blindly upper-casing names.
    local function _cmake_option_map(package)
        local map = {
            quic            = "WOLFSSL_QUIC",
            curl            = "WOLFSSL_CURL",
            asio            = "WOLFSSL_ASIO",
            oqs             = "WOLFSSL_OQS",
            openssl_extra   = "WOLFSSL_OPENSSLEXTRA",
            openssl_all     = "WOLFSSL_OPENSSLALL",
            tls13           = "WOLFSSL_TLS13",
            sni             = "WOLFSSL_SNI",
            alt_cert_chains = "WOLFSSL_ALT_CERT_CHAINS",
        }
        local version = package:version()
        -- Options introduced after 5.3.0
        if version and version:lt("5.6.0") then
            map.quic = nil
            map.curl = nil
            map.asio = nil
            map.oqs = nil
            map.alt_cert_chains = nil
        end
        return map
    end

    local function _add_public_options_defines(package)
        -- Mirror the feature macros CMake exports PUBLIC on wolfssl so consumers
        -- including <wolfssl/ssl.h> see matching declarations and structure layouts.
        if package:config("tls13") then
            package:add("defines", "WOLFSSL_TLS13")
        end
        if package:config("sni") then
            package:add("defines", "HAVE_SNI", "HAVE_TLS_EXTENSIONS")
        end
        if package:config("alt_cert_chains") then
            package:add("defines", "WOLFSSL_ALT_CERT_CHAINS")
        end
        if package:config("openssl_all") then
            package:add("defines", "OPENSSL_ALL", "OPENSSL_EXTRA")
        elseif package:config("openssl_extra") or package:config("asio")
            or package:config("curl") or package:config("quic") or package:config("oqs") then
            package:add("defines", "OPENSSL_EXTRA")
        end
    end

    local function _add_installed_interface_defines(package, io, os, path)
        -- The full PUBLIC compile definitions are recorded by CMake in
        -- wolfssl-targets.cmake (e.g. OPENSSL_EXTRA, HAVE_ECC, NO_DSA, WOLFSSL_TLS13).
        -- Replay them for consumers since downstream code does not include options.h
        -- automatically unless EXTERNAL_OPTS_OPENVPN is defined.
        local target_files = os.files(path.join(package:installdir(), "lib/**/wolfssl-targets.cmake"))
        table.join2(target_files, os.files(path.join(package:installdir(), "lib64/**/wolfssl-targets.cmake")))
        local found
        for _, target_file in ipairs(target_files) do
            local content = io.readfile(target_file) or ""
            local defs = content:match('INTERFACE_COMPILE_DEFINITIONS%s+"([^"]+)"')
            if defs then
                for _, def in ipairs(defs:split(";")) do
                    if #def > 0 and def ~= "BUILDING_WOLFSSL" then
                        package:add("defines", def)
                    end
                end
                found = true
            end
        end
        if not found then
            -- Fallback: parse generated options.h for enabled macros
            local options_h = path.join(package:installdir(), "include", "wolfssl", "options.h")
            if os.isfile(options_h) then
                for macro in io.readfile(options_h):gmatch("#define%s+([%w_]+)%s*\n") do
                    if macro ~= "WOLFSSL_OPTIONS_H" then
                        package:add("defines", macro)
                    end
                end
            end
        end
    end

    on_load(function (package)
        _add_public_options_defines(package)
        if package:config("shared") then
            package:add("defines", "WOLFSSL_DLL")
        end
        if package:config("oqs") then
            package:add("deps", "liboqs")
            package:add("defines", "OPENSSL_EXTRA", "HAVE_LIBOQS", "WOLFSSL_EXPERIMENTAL_SETTINGS")
        end
        _add_installed_interface_defines(package, io, os, path)
    end)

    on_install("!windows or windows|!arm64", function (package)
        io.replace("CMakeLists.txt", "-Werror", "", {plain = true})

        local configs = {"-DWOLFSSL_EXAMPLES=no", "-DWOLFSSL_CRYPT_TESTS=no"}
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DWOLFSSL_DEBUG=" .. (package:is_debug() and "yes" or "no"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))

        for name, cmake_name in pairs(_cmake_option_map(package)) do
            table.insert(configs, format("-D%s=%s", cmake_name, package:config(name) and "yes" or "no"))
        end
        -- OQS (and other presets) try to append OPENSSL_EXTRA via set_wolfssl_definitions(),
        -- which misses list(APPEND ... PARENT_SCOPE) in upstream 5.7.2 and leaves src/ssl.c
        -- compiled without OPENSSL_EXTRA while options.h defines it. Pass the explicit
        -- top-level switch so library objects and exported PUBLIC definitions agree.
        local openssl_extra = package:config("openssl_extra") or package:config("openssl_all")
            or package:config("asio") or package:config("curl") or package:config("quic") or package:config("oqs")
        table.insert(configs, "-DWOLFSSL_OPENSSLEXTRA=" .. (openssl_extra and "yes" or "no"))
        if package:config("oqs") then
            table.insert(configs, "-DWOLFSSL_EXPERIMENTAL=yes")
            local liboqs = package:dep("liboqs")
            if liboqs and not liboqs:is_system() then
                table.insert(configs, "-DOQS_INCLUDE_DIR=" .. path.join(liboqs:installdir(), "include"))
                local libs = os.files(path.join(liboqs:installdir(), "lib/liboqs.*"))
                if #libs == 0 then
                    libs = os.files(path.join(liboqs:installdir(), "lib64/liboqs.*"))
                end
                for _, lib in ipairs(libs) do
                    if lib:endswith(".a") or lib:endswith(".lib") or lib:endswith(".so") or lib:endswith(".dylib") then
                        table.insert(configs, "-DOQS_LIBRARY=" .. lib)
                        break
                    end
                end
            end
        else
            table.insert(configs, "-DWOLFSSL_EXPERIMENTAL=no")
        end

        local opt = {}
        if package:is_plat("android") then
            opt.ldflags = "-llog"
        end
        import("package.tools.cmake").install(package, configs, opt)

        if package:is_plat("windows") and package:is_debug() then
            local dir = package:installdir(package:config("shared") and "bin" or "lib")
            os.vcp(path.join(package:buildir(), "*.pdb"), dir)
        end

        _add_installed_interface_defines(package, io, os, path)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("wolfSSL_Init", {includes = "wolfssl/ssl.h"}))
        if package:config("openssl_extra") or package:config("openssl_all")
            or package:config("asio") or package:config("curl") or package:config("quic") or package:config("oqs") then
            assert(package:check_csnippets({test = [[
                #ifndef OPENSSL_EXTRA
                #error OPENSSL_EXTRA must be defined for consumers when openssl_extra is enabled
                #endif
                #include <wolfssl/ssl.h>
                void test_openssl_extra() {
                    SSL_CTX* ctx = SSL_CTX_new(TLS_client_method());
                    SSL_CTX_set_min_proto_version(ctx, TLS1_2_VERSION);
                    SSL_CTX_free(ctx);
                }
            ]]}, {includes = "wolfssl/ssl.h"}))
        end
        if package:config("sni") then
            assert(package:has_cfuncs("wolfSSL_UseSNI", {includes = "wolfssl/ssl.h"}))
        end
    end)
package_end()
