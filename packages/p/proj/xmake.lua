package("proj")
    set_homepage("https://proj.org/index.html")
    set_description("PROJ is a generic coordinate transformation software that transforms geospatial coordinates from one coordinate reference system (CRS) to another.")
    set_license("MIT")

    add_urls("https://download.osgeo.org/proj/proj-$(version).tar.gz")
    add_urls("https://github.com/OSGeo/PROJ/releases/download/$(version)/proj-$(version).tar.gz")

    add_versions("9.9.1", "26b62002f5ab5c8b0ea77172b7dcff32e01a69b080e473f3a3b8bf2de5e23fc6")
    add_versions("9.8.1", "af5b731c145c1d13c4e3b4eeb7d167e94e845e440f71e3496b4ed8dae0291960")
    add_versions("9.8.0", "a8b493b00cf4d08b712b9e063ed5e53e2be90fcde46770e9dbd773341f378f43")
    add_versions("9.7.1", "6c097dc803c561929cdfcc46e4bf9945ea977611fb31493ad14e88edaeae260f")
    add_versions("9.7.0", "65705ecd987b50bf63e15820ce6bd17c042feaabda981249831bd230f6689709")
    add_versions("9.6.1", "493a8f801bfdaadf9dc50e5bc58e4fcc9186f1557accab3acccbd7e7ae423132")
    add_versions("9.4.0", "3643b19b1622fe6b2e3113bdb623969f5117984b39f173b4e3fb19a8833bd216")
    add_versions("9.0.1", "737eaacbe7906d0d6ff43f0d9ebedc5c734cccc9e6b8d7beefdec3ab22d9a6a3")
    add_versions("8.2.1", "76ed3d0c3a348a6693dfae535e5658bbfd47f71cb7ff7eb96d9f12f7e068b1cf")
    add_versions("6.3.1", "6de0112778438dcae30fcc6942dee472ce31399b9e5a2b67e8642529868c86f8")

    add_patches("6.3.1", path.join(os.scriptdir(), "patches", "6.3.1", "fixes.patch"),
                        "8e3aa5ff9d10653ed7d8b16513e97eb2ffb39d1c87c1c37684e25336fa14e831")

    add_configs("apps", {description = "Build PROJ applications.", default = false, type = "boolean"})
    add_configs("tiff", {description = "Enable TIFF support.", default = false, type = "boolean"})
    add_configs("curl", {description = "Enable Curl support.", default = false, type = "boolean"})

    if is_plat("windows", "mingw") then
        add_syslinks("shell32", "ole32")
    elseif is_plat("cross", "linux", "bsd") then
        add_syslinks("dl", "pthread")
    end

    add_deps("cmake", "sqlite3")
    add_deps("nlohmann_json", {configs = {cmake = true}})

    on_load(function (package)
        if package:is_cross() then
            -- Generating proj.db requires a SQLite shell that runs on the build host.
            -- Keep the Windows host SQLite build and its link test on the same runtime.
            local configs = is_host("windows") and {runtimes = "MT"} or nil
            package:add("deps", "sqlite3~cli", {host = true, private = true, configs = configs})
        end

        if package:config("tiff") then
            package:add("deps", "libtiff")
        end
        if package:config("curl") then
            package:add("deps", "libcurl")
        end
        if package:config("apps") then
            package:addenv("PATH", "bin")
        end

        if not package:config("shared") then
            package:add("defines", "PROJ_DLL=")
        end
    end)

    on_install(function (package)
        local configs = {
            "-DNLOHMANN_JSON_ORIGIN=external",
            "-DBUILD_TESTING=OFF",
            "-DPROJ_TESTS=OFF",
        }

        if package:is_cross() then
            import("lib.detect.find_program")

            -- CMake can pick the target shell when generating proj.db.
            local paths = {}
            for _, dep in ipairs(package:plaindeps()) do
                if dep:name() == "sqlite3" and dep:is_host() and not dep:is_system() then
                    table.insert(paths, dep:installdir("bin"))
                    break
                end
            end
            local sqlite3 = find_program("sqlite3", {paths = paths, check = "--version", force = true})
            assert(sqlite3, "host sqlite3 CLI is required to generate proj.db")
            table.insert(configs, "-DEXE_SQLITE3=" .. sqlite3)
        end
        if package:config("curl") and (package:version():le("9.4")) then
            io.replace("src/lib_proj.cmake", "${CURL_LIBRARIES}", "CURL::libcurl", {plain = true})
        end
        -- GCC 15.1 on Windows needs <cstdint> for uint32_t (OSGeo/PROJ#4473, backported in OSGeo/PROJ#4478).
        if package:version():ge("8.2") and package:version():lt("9.6.1") then
            io.insert("src/filemanager.cpp", 1, "#include <cstdint>")
        end

        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))
        if package:version():ge("8.2") then
            table.insert(configs, "-DBUILD_APPS=" .. (package:config("apps") and "ON" or "OFF"))
        else
            local apps = {"CCT", "CS2CS", "GEOD", "GIE", "PROJ", "PROJINFO"}
            for _, v in pairs(apps) do
                table.insert(configs, "-DBUILD_" .. v .. "=" .. (package:config("apps") and "ON" or "OFF"))
            end
        end
        table.insert(configs, "-DENABLE_TIFF=" .. (package:config("tiff") and "ON" or "OFF"))
        table.insert(configs, "-DENABLE_CURL=" .. (package:config("curl") and "ON" or "OFF"))
        table.insert(configs, "-DBUILD_PROJSYNC=" .. (package:config("apps") and package:config("curl") and "ON" or "OFF"))

        if package:config("curl") and package:is_plat("macosx") then
            local exflags = {"-framework", "CoreFoundation", "-framework", "Security", "-framework", "SystemConfiguration"}
            import("package.tools.cmake").install(package, configs, {shflags = exflags, ldflags = exflags})
        else
            import("package.tools.cmake").install(package, configs)
        end
    end)

    on_test(function (package)
        assert(package:has_cfuncs("proj_context_create", {includes = "proj.h"}))
    end)
