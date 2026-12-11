package("hidpp")
    set_homepage("https://github.com/sekzerd/hidpp")
    set_description("A modern C++20 USB HID library for Windows, Linux and macOS")
    set_license("BSD-3-Clause")

    add_urls("https://github.com/sekzerd/hidpp/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/sekzerd/hidpp.git")
    add_versions("1.0.0", "f9f3f7b3e60e3c55e70f77a3f03de3e57360b1db956dc2c6befdf5616f4e9e1e")

    if is_plat("windows", "mingw", "msys") then
        add_syslinks("setupapi", "hid", "cfgmgr32", "advapi32")
    elseif is_plat("linux") then
        add_syslinks("pthread")
    elseif is_plat("macosx") then
        add_frameworks("IOKit", "CoreFoundation")
    end

    if on_check then
        on_check(function (package)
            assert(package:check_cxxsnippets({test = [[
                #include <concepts>
                template <std::integral T>
                void test(T value) {
                    (void)value;
                }
            ]]}, {configs = {languages = "c++20"}}), "package(hidpp): require at least C++20.")
        end)
    end

    on_install("windows|x86", "windows|x64", "mingw", "msys", "linux", "macosx", function (package)
        import("package.tools.xmake").install(package, {"--tests=n", "--examples=n"})
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                auto devices = hidpp::enumerate();
                (void)devices;
            }
        ]]}, {configs = {languages = "c++20"}, includes = "hidpp/hidpp.hpp"}))
    end)
package_end()
