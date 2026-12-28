package("ftlc")
    set_kind("toolchain")
    set_homepage("https://github.com/rysana-os/ftlc")
    set_description("FTLC C23/C++23 compiler")
    set_license("MIT")

    local archs = {x64 = "x64", x86_64 = "x64", arm64 = "a64", aarch64 = "a64"}
    local plats = {windows = "windows", linux = "linux", macosx = "macos"}
    local arch = archs[os.arch()]
    local plat = plats[os.host()]
    local asset = arch and plat and ("ftlc-" .. arch .. "-" .. plat)
    if asset then
        local hashes = {
            ["ftlc-x64-linux"]   = "57a7323fadc2aa41dc165a871cfba76ce929d02c2ec8d64242418bc0cdcfe9c3",
            ["ftlc-a64-linux"]   = "d276c66ce21d0dff7db3f662b95909b1624c965085a851f91850ae0de41cba39",
            ["ftlc-a64-macos"]   = "e9f4ce732ed25728ddc982ae62c416ad8f8ccaaf246ae461905e367ccf53d535",
            ["ftlc-x64-windows"] = "0e2406e44de958ac436d576a3140c5f845f7d0355f3431c5883d1c74a9378794"
        }
        add_urls("https://github.com/rysana-os/ftlc/releases/download/$(version)/" .. asset)
        add_versions("0.5.0", hashes[asset])
    end

    on_install("@windows|x64", "@linux|x86_64", "@linux|arm64", "@macosx|arm64", function (package)
        local archs = {x64 = "x64", x86_64 = "x64", arm64 = "a64", aarch64 = "a64"}
        local plats = {windows = "windows", linux = "linux", macosx = "macos"}
        local asset = "ftlc-" .. assert(archs[os.arch()]) .. "-" .. assert(plats[os.host()])
        local filename = is_host("windows") and (asset .. ".exe") or asset
        local binfile = path.join(package:installdir(), "bin", filename)
        os.mkdir(path.directory(binfile))
        os.cp(package:originfile(), binfile)
        if not is_host("windows") then
            os.vrunv("chmod", {"+x", binfile})
        end
        package:addenv("PATH", "bin")
    end)

    on_test(function (package)
        local archs = {x64 = "x64", x86_64 = "x64", arm64 = "a64", aarch64 = "a64"}
        local plats = {windows = "windows", linux = "linux", macosx = "macos"}
        local asset = "ftlc-" .. assert(archs[os.arch()]) .. "-" .. assert(plats[os.host()])
        local filename = is_host("windows") and (asset .. ".exe") or asset
        os.vrunv(path.join(package:installdir(), "bin", filename), {"--version"})
    end)
