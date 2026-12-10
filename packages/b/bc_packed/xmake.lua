package("bc_packed")
    set_homepage("https://github.com/Geolm/bc_packed")
    set_description("An asymmetric lossless compressor for already-compressed BC textures, designed for full GPU decompression.")
    set_license("zlib")

    add_urls("https://github.com/Geolm/bc_packed/archive/refs/tags/$(version).tar.gz", {excludes = "*/images/*"})
    add_urls("https://github.com/Geolm/bc_packed.git")

    add_versions("v2.1.5", "5b1ee32da4845afa17eeb274262f38f2c311e0735f57d4f6556db388c74f449b")

    on_install("*|*64*", function (package)
        io.writefile("xmake.lua", [[
            add_rules("mode.debug", "mode.release")
            target("bc_packed")
                set_kind("$(kind)")
                add_files("src/bc_packed.c")
                add_headerfiles("src/bc_packed.h")
                if is_plat("windows", "mingw") and is_kind("shared") then
                    add_rules("utils.symbols.export_all")
                end
        ]])
        import("package.tools.xmake").install(package)
    end)

    on_test(function (package)
        assert(package:check_csnippets({test = [[
            #include <stdlib.h>
            void test(const void* pixels, uint32_t width, uint32_t height, void* output, size_t outputlength, uint32_t stripcount) {
                bcp_compress_bc1(bcp_init(NULL), pixels, width, height, output, outputlength, &stripcount);
            }
        ]]}, {includes = "bc_packed.h"}))
    end)
