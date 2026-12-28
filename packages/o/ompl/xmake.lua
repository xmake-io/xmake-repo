package("ompl")
    set_homepage("https://ompl.kavrakilab.org/")
    set_description("The Open Motion Planning Library (OMPL)")
    set_license("BSD-3-Clause")

    add_urls("https://github.com/ompl/ompl/archive/refs/tags/$(version).tar.gz",
             "https://github.com/ompl/ompl.git", {submodules = false})

    add_versions("2.0.3", "be51aa2c5ffaeab48be713eb90f3fa399fa2dc8f9b5fe1681cce22722cd64ea4")
    add_versions("2.0.2", "d867190a46a7f730923475a68af2e09fc9e796017a59be395a4bf3900d0c3ae4")
    add_versions("2.0.1", "365f052d5fb4419ed016394ddb26ab83dee6514b90565ad30af044a09b122aef")
    add_versions("2.0.0", "643d3218aca72ea9007daea0b5871d534b9cd3239d2e4cc140b152be86c8eb2c")
    add_versions("1.7.0", "e2e2700dfb0b4c2d86e216736754dd1b316bd6a46cc8818e1ffcbce4a388aca9")

    add_configs("vamp", {description = "Build VAMP", default = false, type = "boolean", readonly = true})
    add_configs("python", {description = "Build Python bindings", default = false, type = "boolean"})
    if is_plat("windows") then
        add_configs("shared", {description = "Build shared library.", default = false, type = "boolean", readonly = true})
    end

    add_includedirs("include", "include/ompl-1.7")

    if is_plat("windows", "mingw") then
        add_syslinks("psapi", "ws2_32")
    elseif is_plat("linux", "bsd") then
        add_syslinks("pthread")
    elseif is_plat("wasm") then
        add_cxxflags("-fPIC")
    end

    add_deps("cmake")
    add_deps("eigen")

    if on_check then
        on_check("android", function (package)
            if package:version() and package:version():ge("2.0.0") then
                raise("package(ompl >= 2.0.0): unsupport android")
            end
        end)
    end

    on_load(function (package)
        local boost_configs = {
            math = true,
            graph = true,
            program_options = true,
            serialization = true,
            regex = true,
            thread = true,
        }
        if package:is_plat("windows", "mingw") then
            package:add("defines", "_USE_MATH_DEFINES")
        end
        if package:config("python") then
            package:add("deps", "python 3.x")
            boost_configs.python = true
        end
        package:add("deps", "boost >=1.68", {configs = boost_configs})
    end)

    on_install(function (package)
        -- support static build
        io.replace("src/ompl/CMakeLists.txt", "add_library(ompl SHARED ${OMPL_SOURCE_CODE})", "add_library(ompl ${OMPL_SOURCE_CODE})", {plain = true})
        -- fix mingw
        io.replace("src/ompl/CMakeLists.txt", "target_link_libraries(ompl psapi ws2_32)", "target_link_libraries(ompl PRIVATE psapi ws2_32)", {plain = true})

        local configs = {
            "-DOMPL_VERSIONED_INSTALL=OFF",
            "-DOMPL_REGISTRATION=OFF",
            "-DOMPL_BUILD_TESTS=OFF",
            "-DOMPL_BUILD_DEMOS=OFF",
            "-DOMPL_BUILD_PYTESTS=OFF",
            "-DR_EXEC=R_EXEC-NOTFOUND",
            "-DCMAKE_CXX_STANDARD=14",
        }
        table.insert(configs, "-DCMAKE_BUILD_TYPE=" .. (package:is_debug() and "Debug" or "Release"))
        table.insert(configs, "-DBUILD_SHARED_LIBS=" .. (package:config("shared") and "ON" or "OFF"))
        table.insert(configs, "-DOMPL_BUILD_SHARED=" .. (package:config("shared") and "ON" or "OFF"))
        table.insert(configs, "-DOMPL_BUILD_VAMP=" .. (package:config("vamp") and "ON" or "OFF"))
        table.insert(configs, "-DOMPL_BUILD_PYBINDINGS=" .. (package:config("python") and "ON" or "OFF"))
        local cxflags
        if package:is_plat("windows", "mingw") then
            cxflags = "-D_USE_MATH_DEFINES"
        end
        import("package.tools.cmake").install(package, configs, {cxflags = cxflags})
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            #include <ompl/base/spaces/RealVectorStateSpace.h>
            #include <ompl/geometric/SimpleSetup.h>
            #include <ompl/geometric/planners/rrt/RRT.h>

            namespace ob = ompl::base;

            void test() {
                auto space(std::make_shared<ob::RealVectorStateSpace>(2));
                ob::RealVectorBounds bounds(2);
                bounds.setLow(0);
                bounds.setHigh(1);
                space->setBounds(bounds);
            }
        ]]}, {configs = {languages = "c++14"}}))
    end)
