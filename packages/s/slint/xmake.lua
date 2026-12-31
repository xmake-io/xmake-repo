package("slint")
    set_homepage("https://slint.dev/")
    set_description("Declarative GUI toolkit for building native user interfaces")
    set_license("GPL-3.0-only OR LicenseRef-Slint-Royalty-free-2.0 OR LicenseRef-Slint-Software-3.0")

    add_urls("https://github.com/slint-ui/slint/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/slint-ui/slint.git")
    add_versions("1.19.1", "9c921f375de12fcf8647ddf076cf13af579b5cff61db5800e378cbedea9bff19")

    add_deps("cmake")
    add_deps("rust >=1.95.0", {private = true})

    on_load(function (package)
        package:add("includedirs", "include", "include/slint")
        package:add("links", "slint_cpp")
        package:add("linkdirs", "lib")
        package:addenv("PATH", "bin")

        if package:is_plat("linux") then
            package:add("deps", "fontconfig")
        elseif package:is_plat("macosx") then
            package:add("frameworks", "AppKit", "CoreFoundation", "CoreText", "Foundation")
            package:add("syslinks", "objc")
        elseif package:is_plat("windows") then
            package:add("syslinks", "ntdll", "ws2_32")
        end
    end)

    on_install("linux|native", "windows|native", "macosx|native", function (package)
        local configs = {"-DSLINT_BUILD_EXAMPLES=OFF", "-DSLINT_BUILD_TESTING=OFF"}
        local packagedeps = {}
        if package:is_plat("linux") then
            table.insert(packagedeps, "fontconfig")
        elseif package:is_plat("windows") then
            table.insert(configs, "-DCMAKE_RC_COMPILER=rc")
        end
        local builddir = path.join(package:buildir(), package:plat() .. "_" .. package:arch())
        import("package.tools.cmake").install(package, configs, {builddir = builddir, packagedeps = packagedeps})
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                slint::SharedString text("Hello, Slint!");
            }
        ]]}, {configs = {languages = "c++20"}, includes = "slint/slint.h"}))
    end)
