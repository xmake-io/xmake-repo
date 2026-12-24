package("bearssl")
    set_homepage("https://www.bearssl.org/")
    set_description("BearSSL is an implementation of the SSL/TLS protocol written in C")
    set_license("MIT")

    add_urls("https://www.bearssl.org/bearssl-$(version).tar.gz")
    add_versions("0.6", "6705bba1714961b41a728dfc5debbe348d2966c117649392f8c8139efc83ff14")

    on_install(function (package)
        io.writefile("xmake.lua", [[
        add_rules("mode.debug", "mode.release")

        target("bearssl")
            set_kind("$(kind)")
            set_languages("c99")
            add_files("src/**.c")
            add_includedirs("src", "inc")
            add_headerfiles("inc/(bearssl*.h)")
            if is_plat("windows") and is_kind("shared") then
                add_rules("utils.symbols.export_all")
            end
        ]])
        import("package.tools.xmake").install(package)
    end)

    on_test(function (package)
        assert(package:check_csnippets({test = [[
            void test() {
                br_sha256_context ctx;
                br_sha256_init(&ctx);
                br_sha256_update(&ctx, "abc", 3);
                unsigned char digest[br_sha256_SIZE];
                br_sha256_out(&ctx, digest);
            }
        ]]}, {includes = "bearssl.h"}))
    end)