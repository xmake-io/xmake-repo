package("ssplitcpp")
    set_description("Sentence splitter derived from Moses")
    set_license("Apache-2.0")

    add_urls("https://github.com/browsermt/ssplit-cpp.git")

    add_versions("2023.08.07", "a311f9865ade34db1e8e080e6cc146f55dafb067")

    add_deps("pcre2")

    if on_check then
        on_check("android", function (package)
            if package:is_arch("armeabi-v7a") then
                local ndk = package:toolchain("ndk")
                local ndkver = ndk:config("ndkver")
                assert(ndkver and tonumber(ndkver) > 22, "package(ssplitcpp/armeabi-v7a): need ndk version > 22 (due to pcre2 dependency)")
            end
        end)
    end

    on_install(function (package)
        os.mv("src/ssplit/typedefs.h", "src/ssplit/ssplit_typedefs.h")
        io.replace("src/ssplit/ssplit.h", '#include "typedefs.h"', '#include "ssplit_typedefs.h"', {plain = true})
        io.replace("src/ssplit/regex.h",  '#include "typedefs.h"', '#include "ssplit_typedefs.h"', {plain = true})

        io.writefile("xmake.lua", [[
            add_rules("mode.debug", "mode.release")
            add_requires("pcre2")

            target("ssplit")
                set_kind("$(kind)")
                set_languages("c++17")
                add_includedirs("src/ssplit", {public = true})
                add_files("src/ssplit/ssplit.cpp", "src/ssplit/regex.cpp")
                add_headerfiles("src/ssplit/ssplit.h", "src/ssplit/ssplit_typedefs.h")
                add_packages("pcre2")
                if is_plat("windows") and is_kind("shared") then
                    add_rules("utils.symbols.export_all", {export_classes = true})
                end
        ]])
        import("package.tools.xmake").install(package)
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            #include "ssplit.h"
            void test() {
                ug::ssplit::SentenceSplitter splitter;
                (void)splitter;
            }
        ]]}, {configs = {languages = "c++17"}}))
    end)
