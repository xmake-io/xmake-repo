package("ngtcp2")
    set_homepage("https://github.com/ngtcp2/ngtcp2")
    set_description("ngtcp2 project is an effort to implement IETF QUIC protocol")
    set_license("MIT")

    add_urls("https://github.com/ngtcp2/ngtcp2/releases/download/v$(version)/ngtcp2-$(version).tar.gz")
    add_versions("1.27.1", "dc5dce3e5ac1085af046f0d2f1fd8ef8a1e84d697fdad785893c334aba3ed9f8")
    add_versions("1.27.0", "de9ca2a5b23715d465af6345272155a629fff0c4cd61e2cf4d60d1605dd22f77")
    add_versions("1.26.0", "85174d674e7f8fd911a827c6e483fd417b21b1f54d7853dac464cee446c8d35f")
    add_versions("1.25.0", "1c0843076528a87b65e9a9d455100941f4cb65d44f96c5da6ae56df146043955")
    add_versions("1.24.0", "be7bf725d0108cf65a43e7f439ecb7ce791fea0bbe9b51dfaa1f272903b5ef8b")
    add_versions("1.23.0", "364d539c064d37ce0d9a595785d36eecb09926ec308813a6b6550c8adf4a50a4")
    add_versions("1.22.1", "063d80531acac0ddbbc1b9d12829a824edc2abe8dba2e632fd1ce15cfd5632f9")
    add_versions("1.22.0", "9622e2f6606afb6c0a6b2d96584963d47f97b85b7c79f3f9d6adbe1215140e5b")
    add_versions("1.21.0", "cff43747548dc930acdd9f2950ee11422e6897288725081878852abebf978733")
    add_versions("1.20.0", "daa3398640a1fe1823ad8e2b1b88562b8da7888a47edd8c8ba03c75cfd9c8bb6")
    add_versions("1.19.0", "b8aae6b438c3dbc8223bae208e9e2798e0797ecd61d5a945d480896e04307c79")
    add_versions("1.18.0", "3137e6d6f3cf4034ba81f5a43ce2bc5a907f25f9002ed69ad0288717e0a9bbc0")
    add_versions("1.17.0", "a3db48725fb5f96548476d746d29479be1bcd1335648e8e706fca319d78a9fee")
    add_versions("1.15.1", "f99094df888953cf25b4b3bb4a76263f142123b9d99de2efb9c17267361261e4")
    add_versions("1.15.0", "7dee899a05334a10cb4945aff030c0bed7079663ec00d6ebc7d67f1f01b544bf")
    add_versions("1.14.0", "25272473f12eaf7a04f8f437edd892753e5e772f490f469609609b75693d4910")
    add_versions("1.13.0", "a175a6a58313d5736256bf7978d20666f030632a5b6ba80c992d6475690633ea")
    add_versions("1.12.0", "c08af5c9bfc019f36681775ff07f5623587ca352694943f49133e670dea4ef10")
    add_versions("1.11.0", "41fc390d07b89e2285e1107279518e755cdd5cd046630da3301a9cadcfc9e4b6")
    add_versions("1.10.0", "24c79798650222f932ca443ac5af93b7487b5abd7b852a3bc5129f87008b95bc")
    add_versions("1.9.1", "0d8ebc929d5aa444d848ac7ae971cb3cadaba7ccec7db21f3117fc7167e582c3")
    add_versions("1.9.0", "6be7577b96af9f8444e369d7f41fbe0b3182d934807f8fe24554c1ac5054cadb")
    add_versions("1.8.1", "72b544d2509b8fb58c493f9d3d71fe93959f94bca48aa0c87ddd56bf61178cee")
    add_versions("1.8.0", "f39ca500b10c432204dda5621307e29bdbdf26611fabbc90b1718f9f39eb3203")
    add_versions("1.7.0", "59dccb5c9a615eaf9de3e3cc3299134c22a88513b865b78a3e91d873c08a0664")
    add_versions("1.6.0", "0c6f140268ef80a86b146714f7dc7c03a94699d019cd1815870ba222cb112bf0")
    add_versions("1.5.0", "fbd9c40848c235736377ba3fd0b8677a05d39e7c39406769588a6595dda5636f")
    add_versions("1.4.0", "163e26e6e7531b8bbcd7ec53d2c6b4ff3cb7d3654fde37b091e3174d37a8acd7")
    add_versions("1.3.0", "7d4244ac15a83a0f908ff810ba90a3fcd8352fb0020a6f9176e26507c9d3c3e4")
    add_versions("1.2.0", "303ae7d23721b3631ae52dbe3e05cced9ac59aa49d3eb21f8cdb1548a0522be8")
    add_versions("1.1.0", "051d23ce0128453687c240e6fa249e65134350b2b1cb1b5eadf49817849ec74d")
    add_versions("0.1.0", "9a5266544d083c332746450344ebd6c8d6bf3c75c492a54c79abc56f2c47415d")

    add_configs("openssl", {description = "Select the OpenSSL crypto backend.", default = false, values = {false, "openssl3", "openssl4"}})

    add_deps("cmake")

    on_load(function (package)
        local openssl = package:config("openssl")
        if openssl then
            package:add("deps", openssl)
        end
    end)

    on_install("macosx", "linux", "bsd", "windows", "android", "mingw", function (package)
        local configs = {"-DBUILD_TESTING=OFF"}
        local openssl = package:config("openssl")
        if openssl then
            local openssl_dep = package:dep(openssl)
            table.insert(configs, "-DENABLE_OPENSSL=ON")
            if openssl_dep and openssl_dep:version() and openssl_dep:version():ge("3.5.0") then
                -- OpenSSL >= 3.5 always provides this API; the static-link probe can misreport its absence.
                table.insert(configs, "-DHAVE_SSL_SET_QUIC_TLS_CBS=1")
            end
            if package:is_plat("bsd") and openssl_dep and not openssl_dep:config("shared") then
                -- The QUIC API probe links static libssl and libcrypto.
                table.insert(configs, "-DOPENSSL_USE_STATIC_LIBS=TRUE")
                table.insert(configs, "-DCMAKE_REQUIRED_LINK_OPTIONS=-pthread")
            end
            if openssl_dep and not openssl_dep:is_system() then
                table.insert(configs, "-DOPENSSL_ROOT_DIR=" .. openssl_dep:installdir())
            end
        else
            table.insert(configs, "-DENABLE_OPENSSL=OFF")
        end
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:debug() and "Debug" or "Release"))
        table.insert(configs, "-DENABLE_SHARED_LIB=" .. (package:config("shared") and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_STATIC_LIB=" .. (package:config("shared") and "OFF" or "ON"))
        io.replace("CMakeLists.txt", "add_subdirectory(third-party)", "", {plain = true})
        io.replace("CMakeLists.txt", "add_subdirectory(examples)", "", {plain = true})
        io.replace("CMakeLists.txt", "add_subdirectory(tests)", "", {plain = true})
        if not package:config("shared") then
            package:add("defines", "NGTCP2_STATICLIB")
        end
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("ngtcp2_conn_client_new_versioned", {includes = "ngtcp2/ngtcp2.h"}))
    end)
