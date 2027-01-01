add_rules("mode.debug", "mode.release")
add_requires("libcurl")

target("verdictan")
    set_kind("$(kind)")
    set_languages("c11")
    add_files("c/verdictan.c", "c/bindings.c")
    add_headerfiles("(c/verdictan.h)", "(cpp/verdictan.hpp)", {prefixdir = "verdictan"})
    add_packages("libcurl", {public = true})
