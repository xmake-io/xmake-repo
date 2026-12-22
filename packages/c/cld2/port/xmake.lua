add_rules("mode.debug", "mode.release")

option("full", {default = false, description = "Use full language tables"})

local common = {
    "internal/cldutil.cc",
    "internal/cldutil_shared.cc",
    "internal/compact_lang_det.cc",
    "internal/compact_lang_det_hint_code.cc",
    "internal/compact_lang_det_impl.cc",
    "internal/debug.cc",
    "internal/fixunicodevalue.cc",
    "internal/generated_entities.cc",
    "internal/generated_language.cc",
    "internal/generated_ulscript.cc",
    "internal/getonescriptspan.cc",
    "internal/lang_script.cc",
    "internal/offsetmap.cc",
    "internal/scoreonescriptspan.cc",
    "internal/tote.cc",
    "internal/utf8statetable.cc",
    "internal/cld_generated_cjk_uni_prop_80.cc",
    "internal/cld2_generated_cjk_compatible.cc",
    "internal/generated_distinct_bi_0.cc"
}

target("cld2")
    set_kind("$(kind)")
    set_languages("c++14")
    add_includedirs("internal", "public")
    add_cxxflags("/wd4838", "/wd5208", "/wd4477", {tools = {"cl", "clang_cl"}})
    add_cxflags("-Wno-narrowing", {tools = {"gcc", "clang", "emcc"}})
    if is_kind("shared") and is_plat("windows") then
        add_rules("utils.symbols.export_all", {export_classes = true})
    end
    add_files(table.unpack(common))

    if has_config("full") then
        add_files(
            "internal/cld_generated_cjk_delta_bi_32.cc",
            "internal/cld2_generated_quad0122.cc",
            "internal/cld2_generated_deltaocta0122.cc",
            "internal/cld2_generated_distinctocta0122.cc",
            "internal/cld_generated_score_quad_octa_0122.cc")
    else
        add_files(
            "internal/cld_generated_cjk_delta_bi_4.cc",
            "internal/cld2_generated_quadchrome_2.cc",
            "internal/cld2_generated_deltaoctachrome.cc",
            "internal/cld2_generated_distinctoctachrome.cc",
            "internal/cld_generated_score_quad_octa_2.cc")
    end

    add_headerfiles("public/(*.h)", {prefixdir = "cld2/public"})
    add_headerfiles("internal/(*.h)", {prefixdir = "cld2/internal"})
