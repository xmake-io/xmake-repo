package("libgbm")
    set_homepage("https://mesa3d.org/")
    set_description("Mesa GBM (Direct Buffer Management) library")
    set_license("MIT")

    add_urls("https://archive.mesa3d.org/mesa-$(version).tar.xz",
             "https://gitlab.freedesktop.org/mesa/mesa.git")
    add_versions("26.3.3", "36d5dd6f96244ceb3ab27e93cd20da63c8c57800151d032955d4d7adc81df025")

    add_resources("26.3.3", "mako", "https://files.pythonhosted.org/packages/5a/09/e07c4b5579a79f4b16f8d4f29f6c54514ac787c4ad506b8c4f28a0e6b0bf/mako-1.4.3.tar.gz", "cd6537fe88d5fec315c55c2f8529bc4ce7a9a352ad7db3eeaa6a66e2dd4ec37a")
    add_resources("26.3.3", "markupsafe", "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz", "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6")
    add_resources("26.3.3", "pyyaml", "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz", "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4")
    add_resources("26.3.3", "packaging", "https://files.pythonhosted.org/packages/d0/63/68dbb6eb2de9cb10ee4c9c14a0148804425e13c4fb20d61cce69f53106da/packaging-24.2.tar.gz", "c228a6dc5e932d346bc5739379109d49e8853dd8223571c7c5b55260edc0b97f")

    if is_plat("linux") then
        add_extsources("apt::libgbm-dev", "pacman::mesa")
    end

    add_configs("shared", {description = "Build shared library.", default = true, type = "boolean", readonly = true})

    add_deps("libdrm", "meson", "ninja", "pkg-config")
    add_deps("flex", "bison", {kind = "binary"})

    on_fetch("linux", function (package, opt)
        if opt.system then
            return package:find_package("pkgconfig::gbm")
        end
    end)

    on_install("linux", function (package)
        -- Mesa's configure checks import mako/yaml/packaging. Copy the pure-Python
        -- modules into the source root (Meson runs these checks with cwd=source root)
        -- and expose the source root on PYTHONPATH for build-time code generators.
        local function find_python_module(root, name)
            for _, initfile in ipairs(os.files(path.join(root, "**", "__init__.py"))) do
                local moddir = path.directory(initfile)
                if path.filename(moddir) == name then
                    return moddir
                end
            end
        end

        local pythonpath = os.curdir()
        local modules = {
            {resource = "mako",       module = "mako"},
            {resource = "markupsafe", module = "markupsafe"},
            {resource = "pyyaml",     module = "yaml"},
            {resource = "packaging",  module = "packaging"},
        }
        for _, item in ipairs(modules) do
            local moduledir = assert(find_python_module(package:resourcedir(item.resource), item.module),
                                      "package(libgbm): python module '" .. item.module .. "' not found in resource")
            os.cp(moduledir, pythonpath)
        end

        -- Prepend our module dir to the existing PYTHONPATH instead of replacing
        -- it: the xmake meson package exports its own prefix here so bin/meson can
        -- import the mesonbuild module.
        local pythonpaths = {pythonpath}
        local old_pythonpath = os.getenv("PYTHONPATH")
        if old_pythonpath and old_pythonpath ~= "" then
            table.insert(pythonpaths, old_pythonpath)
        end
        local mesonpkg = package:dep("meson")
        if mesonpkg then
            table.insert(pythonpaths, mesonpkg:installdir())
        end
        local full_pythonpath = path.joinenv(pythonpaths)

        local envs = import("package.tools.meson").buildenvs(package)
        envs.PYTHONPATH = full_pythonpath

        local configs = {
            "-Dgbm=enabled",
            "-Dgles1=disabled",
            "-Dgles2=disabled",
            "-Dopengl=false",
            "-Dglx=disabled",
            "-Degl=disabled",
            "-Dplatforms=",
            "-Dgallium-drivers=softpipe",
            "-Dvulkan-drivers=",
            "-Dllvm=disabled",
            "-Dxmlconfig=disabled",
            "-Dexpat=disabled",
            "-Dzstd=disabled",
            "-Dzlib=disabled",
            "-Dshader-cache=disabled",
            "-Ddisplay-info=disabled",
            "-Dbuild-tests=false",
            "-Dtools=",
            "-Dglvnd=disabled",
            "-Dvideo-codecs=",
            "-Dwerror=false",
            "-Dspirv-tools=disabled",
            "-Dlmsensors=disabled",
        }
        import("package.tools.meson").install(package, configs, {envs = envs})
    end)

    on_test(function (package)
        assert(package:has_cfuncs("gbm_create_device", {includes = "gbm.h"}))
    end)
