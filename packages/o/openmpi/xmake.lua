package("openmpi")
    set_homepage("https://www.open-mpi.org/")
    set_description("An open source Message Passing Interface implementation.")
    set_license("BSD-3-Clause")

    add_urls("https://download.open-mpi.org/release/open-mpi/v$(version).tar.gz", {version = function (version)
        return format("%d.%d/openmpi-%s", version:major(), version:minor(), version)
    end})
    add_urls("https://github.com/open-mpi/ompi.git")

    add_versions("5.0.10", "5692cc80554a7117c99eaa725d35100edd8bbf73423a5e265ff867979192df7d")

    add_configs("fortran", {description = "Build Fortran MPI bindings.", default = false, type = "boolean"})
    add_configs("ucx",     {description = "Enable UCX support.", default = false, type = "boolean"})
    add_configs("ofi",     {description = "Enable libfabric (OFI) support.", default = false, type = "boolean"})
    add_configs("cuda",    {description = "Enable CUDA support.", default = false, type = "boolean"})
    add_configs("zlib",    {description = "Enable zlib support.", default = false, type = "boolean"})

    add_extsources("conda::openmpi")
    if is_plat("linux") then
        add_extsources("apt::libopenmpi-dev")
        add_syslinks("m", "pthread", "dl", "rt")
    elseif is_plat("macosx") then
        add_extsources("brew::open-mpi")
        add_frameworks("CoreFoundation", "IOKit")
    elseif is_plat("bsd") then
        add_syslinks("m", "pthread", "dl", "execinfo", "util")
    end

    add_links("mpi", "open-pal", "prrte", "pmix", "hwloc", "event_pthreads", "event_core", "event_extra", "event")

    on_load(function (package)
        package:addenv("PATH", "bin")
        package:addenv("LD_LIBRARY_PATH", "lib")
        for conf, dep in pairs({ucx = "ucx", ofi = "libfabric", cuda = "cuda", zlib = "zlib"}) do
            if package:config(conf) then
                package:add("deps", dep)
            end
        end
    end)

    on_install("macosx", "linux", "bsd", function (package)
        local configs = {
            "--libdir=" .. package:installdir("lib"),
            "--with-libevent=internal",
            "--with-hwloc=internal",
            "--with-pmix=internal",
            "--with-prrte=internal",
            "--" .. (package:config("fortran") and "enable" or "disable") .. "-mpi-fortran",
            "--enable-shared=" .. (package:config("shared") and "yes" or "no"),
            "--enable-static=" .. (package:config("shared") and "no" or "yes"),
        }
        if package:is_debug() then
            table.insert(configs, "--enable-debug")
        end
        for _, name in ipairs({"ucx", "ofi", "cuda", "zlib"}) do
            table.insert(configs, (package:config(name) and "--with-" or "--without-") .. name)
        end
        -- Avoid auto-detecting host fabric/scheduler/GPU/system libraries by default.
        for _, name in ipairs({"slurm", "pmi", "rocm", "knem", "xpmem", "hcoll", "ucc", "psm2", "portals4", "zlibng", "libnl"}) do
            table.insert(configs, "--without-" .. name)
        end
        for _, name in ipairs({"libudev", "libxml2", "pci", "opencl", "nvml", "rsmi", "levelzero", "gl", "cairo"}) do
            table.insert(configs, "--disable-" .. name)
        end
        if not package:config("cuda") then
            table.insert(configs, "--disable-cuda")
        end
        -- Bundled hwloc 2.7.1 treats "--with-rocm=no" as a directory path.
        local old = [[if test "x$with_rocm" != x -a "x$with_rocm" != xyes; then]]
        local new = [[if test "x$with_rocm" != x -a "x$with_rocm" != xyes -a "x$with_rocm" != xno; then]]
        for _, tarball in ipairs(os.files("3rd-party/hwloc*.tar.*")) do
            local dir = path.join("3rd-party", path.basename(tarball):gsub("%.tar%..*$", ""))
            if not os.isfile(path.join(dir, "configure")) then
                os.vrunv("tar", {"xf", tarball, "-C", "3rd-party"})
            end
        end
        for _, configure in ipairs(os.files("3rd-party/hwloc*/configure")) do
            io.replace(configure, old, new, {plain = true})
        end
        -- Fix GCC 16 always_inline failure in mca_part_persist_start (open-mpi/ompi#13756).
        io.replace("ompi/mca/part/persist/part_persist.h",
            "__opal_attribute_always_inline__ static inline int\nmca_part_persist_start",
            "static inline int\nmca_part_persist_start", {plain = true})
        local opt = {}
        if package:is_plat("bsd") then
            table.insert(configs, "MAKE=gmake")
            opt.makeconfigs = {MAKE = "gmake"}
        end
        import("package.tools.autoconf").install(package, configs, opt)
    end)

    on_test(function (package)
        if not package:is_cross() then
            os.vrun("mpicc --version")
        end
        assert(package:has_cfuncs("MPI_Init", {includes = "mpi.h"}))
    end)
