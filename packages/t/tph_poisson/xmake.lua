package("tph_poisson")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/thinks/tph_poisson")
    set_description("Single-header C library for Poisson disk sampling in arbitrary dimensions")
    set_license("MIT")

    add_urls("https://github.com/thinks/tph_poisson/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/thinks/tph_poisson.git")
    add_versions("0.4.0", "3be4a705ca234ec0dbcc8115e8ac31e9f4dae02423e07e75929d75ed70db0a2d")

    if is_plat("linux", "bsd", "android", "cross") then
        add_syslinks("m")
    end

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_csnippets({test = [[
            #define TPH_POISSON_IMPLEMENTATION
            #include <thinks/tph_poisson.h>
            int main(void) {
                const tph_poisson_real lo[] = {0, 0}, hi[] = {1, 1};
                tph_poisson_args args = {lo, hi, 42, 0.2f, 2, 30};
                tph_poisson_sampling sampling = {0};
                int status = tph_poisson_create(&args, NULL, &sampling);
                tph_poisson_destroy(&sampling);
                return status;
            }
        ]]}, {configs = {languages = "c11"}}))
    end)
