package("louvre")
    set_homepage("https://github.com/CuarzoSoftware/Louvre")
    set_description("Louvre - a Wayland compositor library")
    set_license("LGPL-2.1-or-later")

    add_urls("https://github.com/CuarzoSoftware/Louvre/archive/refs/tags/v2.18.1-1.tar.gz",
             "https://github.com/CuarzoSoftware/Louvre.git")
    add_versions("2.18.1+1", "146c9d5eff1b4f15fbeee2fe043420503c8e8357f826e15dcf712a61257ca9c4")

    add_deps("wayland", "libseat", "libinput", "srm", "libglvnd", "pixman", "libxcursor", "libxkbcommon", "libdrm", "libudev", "meson", "ninja", "pkg-config")

    add_includedirs("include", "include/Louvre")

    on_install("linux", function (package)
        -- Newer libstdc++ no longer pulls <mutex> transitively
        io.replace("src/lib/core/private/LCompositorPrivate.h",
                   "#include <unordered_set>",
                   "#include <unordered_set>\n#include <mutex>", {plain = true})
        -- Newer glibc no longer pulls close/write/pread declarations transitively
        io.replace("src/lib/protocols/Wayland/RDataOffer.cpp",
                   "#include <LDNDSession.h>",
                   "#include <LDNDSession.h>\n#include <unistd.h>", {plain = true})
        io.replace("src/lib/protocols/LinuxDMABuf/LDMABuffer.cpp",
                   "#include <LSurface.h>",
                   "#include <LSurface.h>\n#include <unistd.h>", {plain = true})
        io.replace("src/lib/protocols/GammaControl/RGammaControl.cpp",
                   "#include <fcntl.h>",
                   "#include <fcntl.h>\n#include <unistd.h>", {plain = true})
        -- Backends include LSeatPrivate.h but do not declare the libseat dependency
        io.replace("src/backends/graphic/DRM/meson.build",
                   "        louvre_dep,\n",
                   "        louvre_dep,\n        libseat_dep,\n", {plain = true})
        io.replace("src/backends/input/Wayland/meson.build",
                   "        louvre_dep,\n",
                   "        louvre_dep,\n        libseat_dep,\n", {plain = true})

        os.cd("src")
        local configs = {
            "-Dbuild_examples=false",
        }
        import("package.tools.meson").install(package, configs)
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            #include <Louvre/LCompositor.h>
            void test() {
                auto version = &Louvre::LCompositor::version;
                (void) version;
            }
        ]]}, {configs = {languages = "c++20"}}))
    end)
