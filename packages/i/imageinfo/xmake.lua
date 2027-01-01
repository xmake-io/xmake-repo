package("imageinfo")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/xiaozhuai/imageinfo")
    set_description("A C++ library for reading image dimensions and format metadata")
    set_license("MIT")

    add_urls("https://github.com/xiaozhuai/imageinfo/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/xiaozhuai/imageinfo.git")
    add_versions("2.0.0", "ca033b939dae24e990389781728ce948e09665f45a2be70d4ac1aff83931d0eb")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                imageinfo::ImageInfo info;
                (void)info.size();
            }
        ]]}, {configs = {languages = "c++11"}, includes = "imageinfo.hpp"}))
    end)
