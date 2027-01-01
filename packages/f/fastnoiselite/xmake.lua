package("fastnoiselite")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/Auburn/FastNoiseLite")
    set_description("Portable 2D and 3D procedural noise generation for C++ and C")
    set_license("MIT")

    add_urls("https://github.com/Auburn/FastNoiseLite/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/Auburn/FastNoiseLite.git")

    add_versions("1.1.1", "8b1d439af1ae88eaf8d3d0838540796dfc92ddd216230b2816f0c5bcbb3c9824")

    add_configs("c_api", {description = "Install the C header instead of the C++ header.", default = false, type = "boolean"})

    if is_plat("linux", "bsd", "android", "cross") then
        add_syslinks("m")
    end

    on_install(function (package)
        local dir = package:config("c_api") and "C" or "Cpp"
        os.cp(path.join(dir, "FastNoiseLite.h"), package:installdir("include"))
    end)

    on_test(function (package)
        if package:config("c_api") then
            assert(package:check_csnippets({test = [[
                void test(void) {
                    fnl_state noise = fnlCreateState();
                    fnlGetNoise2D(&noise, 1.0f, 2.0f);
                }
            ]]}, {configs = {languages = "c99", defines = "FNL_IMPL"}, includes = "FastNoiseLite.h"}))
        else
            assert(package:check_cxxsnippets({test = [[
                void test() {
                    FastNoiseLite noise;
                    noise.GetNoise(1.0f, 2.0f);
                }
            ]]}, {configs = {languages = "c++98"}, includes = "FastNoiseLite.h"}))
        end
    end)
