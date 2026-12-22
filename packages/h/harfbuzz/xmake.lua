package("harfbuzz")
    set_homepage("https://harfbuzz.github.io/")
    set_description("HarfBuzz is a text shaping library.")
    set_license("MIT")

    add_urls("https://github.com/harfbuzz/harfbuzz/archive/refs/tags/$(version).tar.gz", {excludes = "**/README", "**/test"})
    add_urls("https://github.com/harfbuzz/harfbuzz.git")

    add_versions("15.2.0", "4e0a74d85b38a5ade5e4556e00d07fbfb9fa6b0ef24816949d46518fea89e2df")
    add_versions("15.0.0", "fe4b8bad7afbbae75d61b2095c267c98f4ed04fe4a117680130ed253d2732efe")
    add_versions("13.1.1", "8497968914f415d633c7ff885f58862667c40b79d2f04031951a5d04e91d1090")
    add_versions("11.3.3", "5563e1eeea7399c37dc7f0f92a89bbc79d8741bbdd134d22d2885ddb95944314")
    add_versions("11.2.1", "057d5754c3ac0c499bbf4d729d52acf134c7bb4ba8868ba22e84ae96bc272816")
    add_versions("10.4.0", "0d25a3f74af4e8744700ac19050af5a80ae330378a5802a5cd71e523bb6fda1f")
    add_versions("10.3.0", "39cd3df7217f2477cf31f3c9d3a002e4d5ef0ba6822151e82ea6b46e42ea1cb2")
    add_versions("10.2.0", "11749926914fd488e08e744538f19329332487a6243eec39ef3c63efa154a578")
    add_versions("10.1.0", "c758fdce8587641b00403ee0df2cd5d30cbea7803d43c65fddd76224f7b49b88")
    add_versions("10.0.1", "e7358ea86fe10fb9261931af6f010d4358dac64f7074420ca9bc94aae2bdd542")
    add_versions("9.0.0", "b7e481b109d19aefdba31e9f5888aa0cdfbe7608fed9a43494c060ce1f8a34d2")
    add_versions("8.5.0", "7ad8e4e23ce776efb6a322f653978b3eb763128fd56a90252775edb9fd327956")
    add_versions("8.4.0", "9f1ca089813b05944ad1ce8c7e018213026d35dc9bab480a21eb876838396556")
    add_versions("8.3.0", "6a093165442348d99f3307480ea87ed83bdabaf642cdd9548cff6b329e93bfac")
    add_versions("8.1.1", "b16e6bc0fc7e6a218583f40c7d201771f2e3072f85ef6e9217b36c1dc6b2aa25")
    add_versions("8.1.0", "8d544f1b74797b7b4d88f586e3b9202528b3e8c17968d28b7cdde02041bff5a0")
    add_versions("8.0.1", "d54ca67b6a0bf732b66a343566446d7f93df2bb850133f886c0082fb618a06b2")
    add_versions("8.0.0", "a8e8ec6f0befce0bd5345dd741d2f88534685a798002e343a38b7f9b2e00c884")
    add_versions("7.3.0", "7cefc6cc161e9d5c88210dafc43bc733ca3e383fd3dd4f1e6178f81bd41cfaae")
    add_versions("6.0.0", "6d753948587db3c7c3ba8cc4f8e6bf83f5c448d2591a9f7ec306467f3a4fe4fa")
    add_versions("5.3.1", "77c8c903f4539b050a6d3a5be79705c7ccf7b1cb66d68152a651486e261edbd2")
    add_versions("4.4.1", "1a95b091a40546a211b6f38a65ccd0950fa5be38d95c77b5c4fa245130b418e1")
    add_versions("3.1.1", "5283c7f5f1f06ddb5e2e88319f6946ea37d2eb3a574e0f73f6000de8f9aa34e6")
    add_versions("3.0.0", "55f7e36671b8c5569b6438f80efed2fd663298f785ad2819e115b35b5587ef69")
    add_versions("2.9.0", "bf5d5bad69ee44ff1dd08800c58cb433e9b3bf4dad5d7c6f1dec5d1cf0249d04")
    add_versions("2.8.1", "b3f17394c5bccee456172b2b30ddec0bb87e9c5df38b4559a973d14ccd04509d")

    add_configs("icu", {description = "Enable ICU library unicode functions.", default = false, type = "boolean"})
    add_configs("freetype", {description = "Enable freetype interop helpers.", default = true, type = "boolean"})
    add_configs("glib", {description = "Enable glib unicode functions.", default = false, type = "boolean"})
    if is_plat("wasm") then
        add_configs("shared", {description = "Build shared library.", default = false, type = "boolean", readonly = true})
    end

    add_deps("meson", "ninja")
    if is_subhost("windows") then
        add_deps("pkgconf")
    else
        add_deps("pkg-config")
    end

    add_includedirs("include", "include/harfbuzz")

    if is_plat("linux", "bsd") then
        add_syslinks("m")
    elseif is_plat("macosx") then
        add_frameworks("CoreText", "CoreFoundation", "CoreGraphics")
    end

    on_load(function (package)
        if package:config("icu") then
            package:add("deps", "icu4c")
        end
        if package:config("freetype") then
            package:add("deps", "freetype")
        end
        if package:config("glib") then
            package:add("deps", "glib")
        end
    end)

    on_install(function (package)
        local configs = {"-Dtests=disabled", "-Ddocs=disabled", "-Dbenchmark=disabled", "-Dcairo=disabled"}
        if package:is_plat("macosx") then
            table.insert(configs, "-Dcoretext=enabled")
        elseif package:is_plat("iphoneos") or package:is_plat("wasm") then
            -- xmake's Meson cross file has no Objective-C++ compiler entry.
            -- Emscripten cannot link hb-gpu-encode-all with its threaded setup.
            table.insert(configs, "-Dgpu=disabled")
        end
        table.insert(configs, "-Ddefault_library=" .. (package:config("shared") and "shared" or "static"))
        table.insert(configs, "-Dicu=" .. (package:config("icu") and "enabled" or "disabled"))
        table.insert(configs, "-Dfreetype=" .. (package:config("freetype") and "enabled" or "disabled"))
        table.insert(configs, "-Dglib=" .. (package:config("glib") and "enabled" or "disabled"))
        table.insert(configs, "-Dgobject=" .. (package:config("glib") and "enabled" or "disabled"))

        local opt = {packagedeps = {"freetype", "libintl", "libiconv", "pcre2"}}
        if package:has_tool("cxx", "gcc", "g++", "gxx", "clang", "clang++", "clangxx") then
            -- HarfBuzz uses the C linker to avoid a libstdc++ runtime dependency.
            -- Disable libstdc++ assertions that otherwise add unresolved symbols
            -- to unoptimized C++ objects.
            opt.cxxflags = {"-U_GLIBCXX_ASSERTIONS", "-D_GLIBCXX_NO_ASSERTIONS"}
        end
        if package:is_plat("android") then
            local ndk = package:toolchain("ndk"):config("ndkver")
            if ndk and tonumber(ndk) < 27 then
                -- xmake's Meson cross file doesn't pass the NDK's libc++ sysincludedirs/linkdirs/syslinks before NDK 27
                opt.cxxflags = opt.cxxflags or {}
                for _, dir in ipairs(package:build_getenv("sysincludedirs") or {}) do
                    table.insert(opt.cxxflags, "-isystem")
                    table.insert(opt.cxxflags, dir)
                end
                local ldflags = {}
                for _, dir in ipairs(table.wrap(package:build_getenv("linkdirs"))) do
                    table.insert(ldflags, "-L" .. dir)
                end
                for _, link in ipairs(table.wrap(package:build_getenv("syslinks"))) do
                    table.insert(ldflags, "-l" .. link)
                end
                if #ldflags > 0 then
                    opt.ldflags = ldflags
                end
            end
        end

        local envs = import("package.tools.meson").buildenvs(package, opt)
        -- meson may use cmake to find dependencies
        if xmake.version():lt("2.9.9") then
            local CMAKE_LIBRARY_PATH = {}
            local CMAKE_INCLUDE_PATH = {}
            local CMAKE_PREFIX_PATH  = {}
            for _, dep in ipairs(package:librarydeps({private = true})) do
                if dep:is_system() then
                    local fetchinfo = dep:fetch()
                    if fetchinfo then
                        table.join2(CMAKE_LIBRARY_PATH, fetchinfo.linkdirs)
                        table.join2(CMAKE_INCLUDE_PATH, fetchinfo.includedirs)
                        table.join2(CMAKE_INCLUDE_PATH, fetchinfo.sysincludedirs)
                    end
                else
                    table.join2(CMAKE_PREFIX_PATH, dep:installdir())
                end
            end
            envs.CMAKE_LIBRARY_PATH = path.joinenv(CMAKE_LIBRARY_PATH)
            envs.CMAKE_INCLUDE_PATH = path.joinenv(CMAKE_INCLUDE_PATH)
            envs.CMAKE_PREFIX_PATH  = path.joinenv(CMAKE_PREFIX_PATH)
        end

        -- pkg-config on MSYS2 only accepts Cygwin paths and ':' separators.
        if package:is_plat("windows", "mingw") and is_subhost("msys") then
            local PKG_CONFIG_PATH = {}
            for _, pkgconfig in ipairs(path.splitenv(envs.PKG_CONFIG_PATH or "")) do
                table.insert(PKG_CONFIG_PATH, path.cygwin(pkgconfig))
            end
            envs.PKG_CONFIG_PATH = path.joinenv(PKG_CONFIG_PATH, ":")
        end
        opt.envs = envs
        import("package.tools.meson").install(package, configs, opt)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("hb_buffer_add_utf8", {includes = "hb.h"}))
    end)
