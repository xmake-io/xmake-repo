package("cld2")
    set_homepage("https://github.com/CLD2Owners/cld2")
    set_description("Compact Language Detector 2")
    set_license("Apache-2.0")

    add_urls("https://github.com/CLD2Owners/cld2.git")
    add_versions("2015.08.21", "b56fa78a2fe44ac2851bae5bf4f4693a0644da7b")

    add_patches("2015.08.21", "patches/2015.08.21/fix-cstdio.patch", "865619cf17c8706c4df887f041a63f0e4251dd26a713e85187f258eb41beecfc")

    add_configs("full", {description = "Use full language tables", default = false, type = "boolean"})

    add_includedirs("include", "include/cld2/public")

    on_install(function (package)
        os.cp(path.join(package:scriptdir(), "port", "xmake.lua"), "xmake.lua")
        import("package.tools.xmake").install(package, {full = package:config("full")})
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            #include "cld2/public/compact_lang_det.h"
            void test() {
                bool reliable = false;
                CLD2::DetectLanguage("hello world", 11, true, &reliable);
            }
        ]]}, {configs = {languages = "c++14"}}))
    end)
