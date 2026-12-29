add_rules("mode.debug", "mode.release")
set_languages("c11")

option("x86_rtcd", {default = false})

target("rnnoise")
    set_kind("$(kind)")
    add_includedirs("include", "src", {public = false})
    add_headerfiles("include/(rnnoise.h)")
    add_files(
        "src/denoise.c",
        "src/rnn.c",
        "src/pitch.c",
        "src/kiss_fft.c",
        "src/celt_lpc.c",
        "src/nnet.c",
        "src/nnet_default.c",
        "src/parse_lpcnet_weights.c",
        "src/rnnoise_data.c",
        "src/rnnoise_tables.c")

    add_defines("RNNOISE_BUILD", "DISABLE_DEBUG_FLOAT")

    if is_plat("windows", "mingw") and is_kind("shared") then
        add_defines("WIN32", "DLL_EXPORT")
    end

    if has_config("x86_rtcd") and is_arch("i386", "x86", "x64", "x86_64") then
        add_defines("RNN_ENABLE_X86_RTCD", "CPU_INFO_BY_ASM")
        add_files("src/x86/x86_dnn_map.c", "src/x86/x86cpu.c")
        add_files("src/x86/nnet_sse4_1.c", {vectorexts = "sse4.1"})
        add_files("src/x86/nnet_avx2.c", {vectorexts = "avx2"})
    end
target_end()
