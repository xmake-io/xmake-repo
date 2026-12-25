package("mongoose")

    set_kind("library", {headeronly = true})
    set_homepage("https://mongoose.ws")
    set_description("Embedded Web Server")
    set_license("GPL-2.0")

    add_urls("https://github.com/cesanta/mongoose/archive/refs/tags/$(version).tar.gz",
             "https://github.com/cesanta/mongoose.git")

    add_versions("7.24", "0b21cc2ac2a094600d58f2bd20d42aa21ce88375adefc32af481fe89997285fb")
    add_versions("7.23", "93208f164038b05d156935b8b725063e1afb3984a362dbcf3a9ea37b6f1f2255")
    add_versions("7.22", "87727cd2c240ff559b16e9710d44b61ba3513dbee50428bd8ee1596d7c58460a")
    add_versions("7.21", "d4ddbd12c12f223abefcc0a74417a638ae5c118d7cf10ba546553c6b0e0b5ada")
    add_versions("7.20", "ede2371ff4e41e95fd7b2de83a7df727388307a64d3706046ead320defe35e7e")
    add_versions("7.19", "7ae38c9d673559d1d9c1bd72c0bdd4a98a2cae995e87cae98b4604d5951762b8")
    add_versions("7.18", "8b661e8aceb00528fc21993afe218b1da0f0154575a61b63ce0791ad8b66b112")
    add_versions("7.17", "b6a6f69912c2cd0c67f85633c6b578d4dcdf385c3628acdcd21de28787c676e5")
    add_versions("7.16", "f2c42135f7bc34b3d10b6401e9326a20ba5dd42d4721b6a526826ba31c1679fd")
    add_versions("7.15", "efcb5aa89b85d40373dcff3241316ddc0f2f130ad7f05c9c964f8cc1e2078a0b")
    add_versions("7.14", "7c4aecf92f7f27f1cbb2cbda3c185c385f2b7af84f6bd7c0ce31b84742b15691")
    add_versions("7.13", "5c9dc8d1d1762ef483b6d2fbf5234e421ca944b722225bb533d2d0507b118a0f")
    add_versions("7.11", "cb2a746505827d3225abdb1c8d508950aa3d769abb0cda59065b1628608efb2e")

    add_configs("ssl", {description = "Enable SSL", default = nil, type = "string", values = {"openssl", "mbedtls"}})

    on_load(function (package)
        if package:config("ssl") == "openssl" then
            package:add("deps", "openssl")
            package:add("defines", "MG_ENABLE_OPENSSL=1")
        elseif package:config("ssl") == "mbedtls" then
            package:add("deps", "mbedtls")
            package:add("defines", "MG_ENABLE_MBEDTLS=1")
        end
    end)

    on_install(function (package)
        -- Let users custom build because there are too many build options
        -- https://mongoose.ws/documentation/#build-options
        os.cp("mongoose.c", package:installdir("include"))
        os.cp("mongoose.h", package:installdir("include"))
    end)

    on_test(function (package)
        assert(package:check_csnippets({test = [[
            #include "mongoose.c"
            void test() {
                struct mg_mgr mgr;
                mg_mgr_init(&mgr);
            }
        ]]}))
    end)
