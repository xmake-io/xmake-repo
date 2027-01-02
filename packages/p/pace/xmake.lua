package("pace")
    set_homepage("https://github.com/TabNahida/PACE")
    set_description("Parallel Async Coroutine Engine: C++20 coroutine networking from sockets to HTTP/3.")
    set_license("MIT")

    add_urls("https://github.com/TabNahida/PACE/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/TabNahida/PACE.git")
    add_versions("1.4.1", "735266c9c884a9b52d138abc232c03ef20c87cdb02cfe814dcd27581e2cede29")
    add_versions("1.4.0", "9c7bc5f71f8b85565881974ad7fcaa89a2a1ef3d06ab0dc536ba811eefea206c")
    add_versions("1.3.11", "fbc738b4c51326af98248eafe018873362a056768ac2af0ed4e6ddd4f70389cd")
    add_versions("1.3.10", "88946fb9cb65db73bea0692354d26b200188c03fd26b980988b9e16c9347ac3e")
    add_versions("1.3.9", "0334dfdfed3a72a89935a2a5be218ec754ac3b00bd1237193e3cbf3f3fdf0ae7")
    add_versions("1.3.8", "5e9b767219b8fc1a64c8460333c2620316391cc054f1340f8a50e884aa38c4d7")
    add_versions("1.3.7", "6fd3846ed1a6d9268114f8160e68843b4b0631c1a336bb1df189d7b71c7ff5fd")
    add_versions("1.3.6", "01962baa538396baba54f8487ffeae892efa440f5b8854da931fbde948b667ae")
    add_versions("1.3.5", "40b6947d3d61f73eab84400f9d394500458910624ec59064370a79891e09f937")
    add_versions("1.3.4", "239faad5936ae130852f985654d11e91e764750d8ca18a9170c6ce5f076d5196")
    add_versions("1.3.3", "1728ec18ebe232e26c8fcb35ed6f80149dc0c88477555bcd3cdd847df6f76ef5")
    add_versions("1.3.2", "539b424a531dc518dd4e1586ea92e696a9f0b741e309bf80215c1d6b098e4f5a")
    add_versions("1.3.1", "60a009e93f842707dc9d1834d528fb8fea7e238b54ec3f24176d6667aa59696a")
    add_versions("1.3.0", "8690ab445d206eb8ac7a857412cdfe1345d05a95c3ae7eebb5303bbeb6f05e21")
    add_versions("1.2.3", "83e801414fb58451d5af3d64307bb7368057cdb9ed003b23d9924715a4b6ef98")
    add_versions("1.2.2", "1da36ad66257f12a5364a6cde17ef433f0b60f3143c984b0810b1e0d0a6d2645")
    add_versions("1.2.1", "59435a5fa60ce23c58f2eff9d710206ec1861f7665eedfa32f37e288b5248db2")
    add_versions("1.2.0", "35f573d0ea81500ea2184956e7aa5135a5b79a0e682731839516909583f85e3b")
    add_versions("1.1.2", "10fadb11b3fce13304a962310b0d75850e846c8565647e6fd5a11dae5089ff87")
    add_versions("1.1.1", "55ae924773b16646a5512b37a6c6fb4cf763e85ad84ee85c46f88a19ef7340a8")
    add_versions("1.1.0", "336631509aeedf3d9cb09862b4f74f92e6cc7511d9fd13cf3b574cd371766c6c")
    add_versions("1.0.0", "0af1f0854d74e16d176fce65557fb277d59b07105288b61ebbd84a18f24fa1c0")
    add_versions("0.6.1", "d321789bc9c4156098ad8f638584a3fb75e880d548f4643d5b60bd6a823712ee")
    add_versions("0.6.0", "0e3ef6b154c0727c4eff241d1ad94df953465848e499d35d121ac04ac81317ec")
    add_versions("0.5.0", "cb5e24bb2fbf0667d5783afa46b9ede52f6dcbf74fb4920551eca0732126423b")
    add_versions("0.4.0", "46957eec8edaecc1d0806810f9114a8bfd3af685dad44018579288151afbeed6")
    add_versions("0.3.1", "8688313d3051cfa9f034ae1ec34d0def94677754fb4336ccf7881ebfa3b95d39")
    add_versions("0.3.0", "b55a2ffeb917295159de7c8e753a7c8735a51a3ab7429612dde1a0f5b526a831")

    add_configs("shared", {description = "Build shared libraries.", default = false, type = "boolean", readonly = true})
    add_configs("cxxstandard", {description = "C++ standard to build PACE with.", default = "cxx20", values = {"cxx20", "cxx23", "cxxlatest"}})
    add_configs("http_client", {description = "Enable the unified client for the enabled HTTP protocols (PACE >= 1.0.0).", default = true, type = "boolean"})
    add_configs("http_regex", {description = "Enable RE2 routes and inline path constraints (PACE >= 1.3.3).", default = false, type = "boolean"})
    add_configs("http1", {description = "Enable HTTP/1.0 and HTTP/1.1.", default = true, type = "boolean"})
    add_configs("websocket", {description = "Enable WebSocket.", default = true, type = "boolean"})
    add_configs("tls", {description = "Enable TLS/HTTPS.", default = false, type = "boolean"})
    add_configs("dns", {description = "Enable the asynchronous DNS resolver.", default = false, type = "boolean"})
    add_configs("p2p", {description = "Enable standalone UDP ICE, TURN/UDP and direct TCP peers (PACE >= 1.3.0).", default = false, type = "boolean"})
    add_configs("webrtc", {description = "Enable experimental WebRTC DataChannels with P2P and DNS (PACE >= 1.3.0).", default = false, type = "boolean"})
    add_configs("proxy", {description = "Enable SOCKS5 and outbound proxy chains (PACE >= 1.0.0).", default = false, type = "boolean"})
    add_configs("socks5_gssapi", {description = "Enable GSS-API authentication for SOCKS5, with the proxy (PACE >= 1.0.0).", default = false, type = "boolean"})
    add_configs("modules", {description = "Provide the C++20 named module (PACE >= 0.6.0).", default = false, type = "boolean"})
    add_configs("quic_backend", {description = "Select the QUIC transport of PACE 0.x (auto uses the release default).", default = "auto", values = {"auto", "ngtcp2", "openssl"}})
    add_configs("quic", {description = "Enable QUIC.", default = false, type = "boolean"})
    add_configs("http2", {description = "Enable HTTP/2.", default = false, type = "boolean"})
    add_configs("http3", {description = "Enable HTTP/3 and QUIC.", default = false, type = "boolean"})
    add_configs("webtransport", {description = "Enable WebTransport with HTTP/3 (PACE >= 1.1.0).", default = true, type = "boolean"})
    add_configs("resource_profile", {description = "Default resource profile (PACE >= 1.2.0).", default = "throughput", values = {"throughput", "balanced", "low-memory", "low-cpu"}})
    add_configs("crypto", {description = "Select the cryptographic provider (PACE >= 1.0.0).", default = "openssl", values = {"openssl", "aws-lc", "openssl4"}})
    add_configs("mldsa_backend", {description = "Provider for deterministic ML-DSA-65 signing (PACE >= 1.3.0).", default = "native", values = {"native", "botan"}})
    add_configs("certificate_compression", {description = "TLS 1.3 certificate compression codecs: none, or zlib, brotli and zstd separated by commas (PACE >= 1.0.0).", default = "none", type = "string"})
    add_configs("uring", {description = "Enable the Linux io_uring readiness backend (PACE >= 0.5.0).", default = false, type = "boolean"})
    add_configs("profiling", {description = "Enable intrusive per-thread stage timings.", default = false, type = "boolean"})

    on_load(function (package)
        if package:config("http_regex") then
            if package:version() and package:version():lt("1.3.3") then
                raise("package(pace): http_regex requires PACE >= 1.3.3")
            end
            package:add("deps", "re2 2026.12.08", {system = false})
            package:add("defines", "PACE_HAS_HTTP_REGEX")
        end
        local webrtc = package:config("webrtc")
        local p2p = package:config("p2p") or webrtc
        if p2p and package:version() and package:version():lt("1.3.0") then
            raise("package(pace): p2p and webrtc require PACE >= 1.3.0")
        end
        local quic = package:config("quic") or package:config("http3")
        if package:config("uring") and package:is_plat("linux") then
            package:add("deps", "liburing 2.12")
            package:add("defines", "PACE_HAS_IO_URING")
        end
        if package:config("profiling") then
            package:add("defines", "PACE_ENABLE_PROFILING")
        end

        -- 0.x releases use libssl, c-ares, nghttp2, nghttp3 and ngtcp2.
        if package:version() and package:version():lt("1.0.0") then
            if package:config("tls") or quic then
                package:add("deps", "openssl3 3.5.7")
            end
            if package:config("modules") then
                package:add("links", "pace_module")
            end
            if quic and package:version():ge("0.6.0") and package:config("quic_backend") ~= "openssl" then
                package:add("deps", "ngtcp2 1.26.0", {configs = {openssl = "openssl3"}})
                package:add("defines", "PACE_QUIC_NGTCP2")
            end
            if package:config("dns") then
                package:add("deps", "c-ares 1.34.8")
            end
            if package:config("http2") then
                package:add("deps", "nghttp2 1.70.0")
            end
            if package:config("http3") then
                package:add("deps", "nghttp3 v1.18.0")
            end

            -- Static libraries must precede the PACE modules they depend on.
            for _, name in ipairs({"http3", "http2", "http1", "websocket", "quic", "tls", "dns"}) do
                if package:config(name) or (name == "quic" and quic) then
                    package:add("links", "pace_" .. name)
                    package:add("defines", "PACE_HAS_" .. name:upper())
                end
            end
            package:add("links", "pace_net", "pace_runtime")
            if package:is_plat("windows", "mingw") then
                package:add("syslinks", "ws2_32", "bcrypt")
                package:add("defines", "WIN32_LEAN_AND_MEAN", "NOMINMAX", "_WIN32_WINNT=0x0A00")
            else
                package:add("syslinks", "pthread")
            end
            return
        end

        -- 1.0 implements TLS, QUIC, HTTP/2, HTTP/3 and DNS itself and takes only libcrypto from the provider.
        local tls = package:config("tls") or quic
        local gssapi = package:config("socks5_gssapi")
        local proxy = package:config("proxy") or gssapi
        local dns = package:config("dns") or proxy or webrtc
        local crypto = tls or p2p
        if crypto then
            local providers = {["aws-lc"] = "aws-lc v5.12.0", openssl = "openssl3 3.5.7", openssl4 = "openssl4 4.0.3"}
            package:add("deps", providers[package:config("crypto")])
        end
        if crypto and package:config("mldsa_backend") == "botan" then
            package:add("deps", "botan 3.14.0", {system = false, configs = {minimal = true, modules = {"ml_dsa", "system_rng", "hex"}}})
        end
        if tls then
            local codecs = {zlib = "zlib v1.3.2", brotli = "brotli v1.2.1", zstd = "zstd v1.5.7"}
            for _, codec in ipairs(package:config("certificate_compression"):split(",", {plain = true})) do
                if codecs[codec] then
                    package:add("deps", codecs[codec])
                end
            end
        end

        local enabled = {
            module = package:config("modules"),
            http_client = package:config("http_client") and
                          (package:config("http1") or package:config("http2") or package:config("http3")),
            websocket = package:config("websocket"),
            http1 = package:config("http1"),
            dns_encrypted = package:config("dns") and tls,
            proxy = proxy,
            webrtc = webrtc,
            p2p = p2p,
            webtransport = (not package:version() or package:version():ge("1.1.0")) and package:config("http3") and package:config("webtransport"),
            http3 = package:config("http3"),
            http2 = package:config("http2"),
            quic = quic,
            dns = dns,
            tls = tls,
            crypto = crypto
        }
        -- Static libraries must precede the PACE modules they depend on.
        for _, name in ipairs({"module", "http_client", "websocket", "http1", "dns_encrypted", "webtransport", "proxy", "http3", "http2",
                               "quic", "webrtc", "p2p", "dns", "tls", "crypto"}) do
            if enabled[name] then
                package:add("links", "pace_" .. name)
                if name ~= "module" then
                    package:add("defines", "PACE_HAS_" .. name:upper())
                end
            end
        end
        package:add("links", "pace_http", "pace_net", "pace_runtime")
        if enabled.dns_encrypted then
            if enabled.http3 or enabled.http2 then
                package:add("defines", "PACE_HAS_DOH")
            end
            if quic then
                package:add("defines", "PACE_HAS_DOQ")
            end
        end
        if gssapi then
            package:add("defines", "PACE_HAS_SOCKS5_GSSAPI")
            if package:is_plat("macosx", "iphoneos") then
                package:add("frameworks", "GSS")
            elseif package:is_plat("windows", "mingw") then
                package:add("syslinks", "secur32")
            elseif package:is_plat("bsd") then
                package:add("syslinks", "gssapi")
            elseif package:is_plat("linux") then
                package:add("syslinks", "gssapi_krb5")
            end
        end

        if package:is_plat("macosx", "iphoneos") then
            if dns then
                if package:is_plat("macosx") then
                    package:add("frameworks", "SystemConfiguration")
                end
                package:add("syslinks", "resolv")
            end
            if crypto then
                package:add("frameworks", "Security")
            end
            if crypto or (dns and package:is_plat("macosx")) then
                package:add("frameworks", "CoreFoundation")
            end
        end
        if package:is_plat("windows", "mingw") then
            if crypto then
                package:add("syslinks", "crypt32")
            end
            if dns then
                package:add("syslinks", "iphlpapi", "advapi32")
            end
            package:add("syslinks", "ws2_32", "bcrypt")
            package:add("defines", "WIN32_LEAN_AND_MEAN", "NOMINMAX", "_WIN32_WINNT=0x0A00")
        elseif not package:is_plat("android") then
            -- Bionic's libc includes the threads API; the NDK has no separate libpthread.
            package:add("syslinks", "pthread")
        end
    end)

    if on_check then
        on_check(function (package)
            local quic = package:config("quic") or package:config("http3")
            local version = package:version()
            if package:config("mldsa_backend") == "botan" then
                assert(not version or version:ge("1.3.0"), "package(pace): mldsa_backend = botan requires PACE >= 1.3.0")
                assert(package:config("tls") or quic or package:config("p2p") or package:config("webrtc"),
                       "package(pace): mldsa_backend = botan requires TLS, QUIC, P2P or WebRTC")
            end
            if package:config("resource_profile") ~= "throughput" then
                assert(not version or version:ge("1.2.0"), "package(pace): resource profiles require PACE >= 1.2.0")
            end
            if package:config("crypto") == "openssl4" then
                assert(not version or version:ge("1.1.0"), "package(pace): OpenSSL 4 requires PACE >= 1.1.0")
                assert(not (package:is_plat("windows") and package:is_arch("arm64")),
                       "package(pace): OpenSSL 4 is not supported on Windows ARM64")
            end
            if version and version:lt("1.0.0") then
                assert(not package:is_plat("android", "iphoneos"), "package(pace <1.0.0): Android and iOS require PACE >= 1.0.0")
                assert(not package:config("proxy") and not package:config("socks5_gssapi"),
                       "package(pace <1.0.0): proxy and socks5_gssapi require PACE >= 1.0.0")
                assert(package:config("crypto") == "openssl", "package(pace <1.0.0): crypto = aws-lc requires PACE >= 1.0.0")
                assert(package:config("certificate_compression") == "none",
                       "package(pace <1.0.0): certificate_compression requires PACE >= 1.0.0")
                if package:config("uring") then
                    assert(package:is_plat("linux") and version:ge("0.5.0"),
                           "package(pace <1.0.0): uring requires Linux and PACE >= 0.5.0")
                end
                assert(not (quic and package:is_plat("windows", "mingw")),
                       "package(pace <1.0.0): QUIC and HTTP/3 require a POSIX platform before PACE 1.0.0")
                assert(not (package:is_plat("windows") and package:is_arch("arm64") and package:config("tls")),
                       "package(pace <1.0.0): TLS on Windows ARM64 requires PACE >= 1.0.0")
                if package:config("modules") then
                    assert(version:ge("0.6.0"), "package(pace <0.6.0): named modules require PACE >= 0.6.0")
                end
                if quic and package:config("quic_backend") == "ngtcp2" then
                    assert(version:ge("0.6.0"), "package(pace <0.6.0): ngtcp2 requires PACE >= 0.6.0")
                end
                return
            end

            assert(package:config("quic_backend") == "auto",
                   "package(pace >=1.0.0): quic_backend was removed, PACE implements QUIC itself; enable quic and omit quic_backend")
            assert(package:check_cxxsnippets({test = [[
                #if defined(__clang__)
                #  if __clang_major__ < 16
                #      error "package(pace >=1.0.0): Clang version too low, need at least Clang 16 or Apple Clang 16"
                #  endif
                #elif defined(__GNUC__)
                #  if __GNUC__ < 13
                #      error "package(pace >=1.0.0): GCC version too low, need at least 13"
                #  endif
                #elif defined(_MSC_VER)
                #  if _MSC_VER < 1938
                #      error "package(pace >=1.0.0): MSVC version too low, need at least 19.38"
                #  endif
                #endif
                #include <coroutine>
            ]]}, {configs = {languages = "c++20"}}),
                   "package(pace >=1.0.0): need C++20 and at least GCC 13, Clang 16, Apple Clang 16 or MSVC 19.38")
            if package:config("modules") then
                assert(package:check_cxxsnippets({test = [[
                    #if defined(__GNUC__) && !defined(__clang__) && __GNUC__ < 16
                    #  error "package(pace >=1.0.0): named modules need Clang or at least GCC 16"
                    #endif
                ]]}, {configs = {languages = "c++20"}}), "package(pace >=1.0.0): named modules need Clang or at least GCC 16")
            end
            if package:is_plat("android") then
                local ndk = package:toolchain("ndk")
                local ndkver = ndk:config("ndkver")
                local ndk_sdkver = ndk:config("ndk_sdkver")
                assert(ndkver and tonumber(ndkver) >= 27, "package(pace >=1.0.0): need ndk version >= 27")
                assert(ndk_sdkver and tonumber(ndk_sdkver) >= 30, "package(pace >=1.0.0): need ndk api level >= 30")
                assert(not package:config("socks5_gssapi"), "package(pace): socks5_gssapi is not available on Android")
            end
            if package:config("uring") then
                assert(package:is_plat("linux") and not package:is_cross(), "package(pace): uring requires native Linux")
            end
            if package:config("crypto") == "aws-lc" then
                assert(not package:is_plat("mingw") and not (package:is_plat("windows") and package:is_arch("arm64")),
                       "package(pace): crypto = aws-lc is not available on MinGW and Windows ARM64")
            end
            local compression = package:config("certificate_compression")
            if compression ~= "none" then
                local seen = {}
                for _, codec in ipairs(compression:split(",", {plain = true})) do
                    assert((codec == "zlib" or codec == "brotli" or codec == "zstd") and not seen[codec],
                           "package(pace): certificate_compression takes none or a comma-separated list of zlib, brotli and zstd")
                    seen[codec] = true
                end
            end
        end)
    end

    on_install("linux", "macosx", "bsd", "windows", "mingw", "android", "iphoneos", function (package)
        local configs = {
            cxxstandard = package:config("cxxstandard"),
            tests = false,
            examples = false,
            benchmarks = false,
            components = false,
            scaling = false
        }
        for _, name in ipairs({"http1", "websocket", "tls", "dns", "quic", "http2", "http3", "profiling"}) do
            configs[name] = package:config(name)
        end
        if package:version() and package:version():lt("1.0.0") then
            if package:version():ge("0.5.0") then
                configs.uring = package:config("uring")
            end
            if package:version():ge("0.6.0") then
                configs.modules = package:config("modules")
                if package:config("quic_backend") ~= "auto" then
                    configs.quic_backend = package:config("quic_backend")
                end
            end
        else
            for _, name in ipairs({"http_client", "proxy", "socks5_gssapi", "crypto", "certificate_compression", "uring", "modules"}) do
                configs[name] = package:config(name)
            end
            if not package:version() or package:version():ge("1.1.0") then
                configs.webtransport = package:config("webtransport")
            end
            if not package:version() or package:version():ge("1.2.0") then
                configs.resource_profile = package:config("resource_profile")
            end
            if package:version() and package:version():lt("1.1.0") then
                -- PACE 1.0 builds a separate openssl3 with its own cflags.
                io.replace("xmake/packages.lua", "{configs = openssl_configs}", "{}", {plain = true})
            end
        end
        if package:config("mldsa_backend") == "botan" then
            configs.mldsa_backend = "botan"
            -- Keep the target's local name while using the same Botan package as the consumer.
            io.replace("xmake/packages.lua", 'add_requires("pace-botan 3.14.0", {',
                       'add_requires("botan 3.14.0", {alias = "pace-botan", ', {plain = true})
        end
        if package:config("http_regex") then configs.http_regex = true end
        if package:config("p2p") then configs.p2p = true end
        if package:config("webrtc") then configs.webrtc = true end
        import("package.tools.xmake").install(package, configs)
    end)

    on_test(function (package)
        if package:version() and package:version():lt("1.0.0") then
            local gateway = package:version():ge("0.5.0") and 'app.proxy("/api", {"http://127.0.0.1:9000"});' or ""
            assert(package:check_cxxsnippets({test = ([[
                void test() {
                    pace::run([]() -> pace::task<void> { co_await pace::yield(); });
                #ifdef PACE_HAS_QUIC
                    pace::quic::context context;
                #endif
                #ifdef PACE_HAS_HTTP1
                    pace::http::app app;
                    app.get("/", [] { return pace::http::text("ok"); });
                    auto request = pace::http::get("http://127.0.0.1/");
                    %s
                #endif
                }
            ]]):format(gateway)}, {configs = {languages = "c++20"}, includes = "pace/pace.hpp"}))
            return
        end
        if package:config("mldsa_backend") == "botan" then
            assert(package:check_cxxsnippets({signer = [[
                int main() {
                    using namespace pace::crypto;
                    return supports_mldsa65_signing(mldsa_signing::deterministic) ? 0 : 1;
                }
            ]]}, {configs = {languages = "c++20"}, includes = "pace/crypto/mldsa.hpp", tryrun = not package:is_cross()}))
        end
        assert(package:check_cxxsnippets({test = [[
            void test() {
                pace::run([]() -> pace::task<void> { co_await pace::yield(); });
            #ifdef PACE_HAS_HTTP1
                pace::http::app app;
                app.get("/", [] { return pace::http::text("ok"); });
            #endif
            #ifdef PACE_HAS_HTTP_REGEX
                pace::http::router routes;
                routes.get("/users/{id:[0-9]+}", [] { return pace::http::response{}; });
                routes.get_regex("/files/(.*)", [] { return pace::http::response{}; });
            #endif
            #ifdef PACE_HAS_P2P
                (void)pace::p2p::make_credentials();
            #endif
            #ifdef PACE_HAS_WEBRTC
                const std::byte der[]{std::byte{1}};
                (void)pace::webrtc::certificate_fingerprint(der);
            #endif
            #ifdef PACE_HAS_QUIC
                pace::io_context io;
                pace::quic::connection quic(io, pace::tls::config{});
            #endif
            }
        ]]}, {configs = {languages = "c++20"}, includes = "pace/pace.hpp"}))
    end)
