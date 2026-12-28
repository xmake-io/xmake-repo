package("cpp-peglib")

    set_kind("library", {headeronly = true})
    set_homepage("https://yhirose.github.io/cpp-peglib")
    set_description("A single file C++ header-only PEG (Parsing Expression Grammars) library")
    set_license("MIT")

    set_urls("https://github.com/yhirose/cpp-peglib/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/yhirose/cpp-peglib.git")

    add_versions("1.32.0", "071f48f8b5ad2c97257ed747f5aecd6a9f672a91d2d66c0e6923e3008bbfa653")
    add_versions("1.31.0", "78cf9fc9110af3775c967592f5269563e6f8ee21024eb3d81a572bc0866fcb91")
    add_versions("1.22.0", "6aa02ba5865f1020f194e2a911a2828d539588b922605032caf56ccd30a8c874")
    add_versions("1.17.0", "48145b73d080d4cad950ca6f89d5ccd3373ba4017ab488733f532a0d74afc67a")
    add_versions("1.10.3", "af654d345788715754cee3757433837620aed38a2efc30a3e94ee709bf407ba0")
    add_versions("1.10.2", "a20d79c32b91ed08f845b91a138c5958b3eb819d2127afcc64714ec1a6ad451b")
    add_versions("1.10.1", "3ba50bdc1be5521affc507e9fa589526372f6d7396ec490f706255a2b30d9635")
    add_versions("1.9.1", "f57aa0f14372cbb772af29e3a4549a8033ea07eb25c39949cba6178e0e2ba9cc")
    add_versions("1.9.0", "6f4f0956ea2f44fd1c5882f8adc5782451ba9d227c467d214196390ddedb024c")
    add_versions("1.8.8", "3019d8084a146562fe2fd4c71e3226ac6e3994e8cee21cab27b3cd5a86bcef34")
    add_versions("1.8.3", "3de8aeb44a262f9c2478e2a7e7bc2bb9426a2bdd176cf0654ff5a3d291c77b73")

    on_install(function (package)
        if package:is_plat("windows") then
            package:add("cxxflags", "/Zc:__cplusplus")
        end
        os.cp("peglib.h", package:installdir("include"))
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            #include <peglib.h>
            #include <assert.h>
            using namespace peg;

            void test() {
                parser parser(R"(
                    # Grammar for Calculator...
                    Additive    <- Multitive '+' Additive / Multitive
                    Multitive   <- Primary '*' Multitive / Primary
                    Primary     <- '(' Additive ')' / Number
                    Number      <- < [0-9]+ >
                    %whitespace <- [ \t]*
                  )");
                
                assert(static_cast<bool>(parser) == true);
            }
        ]]}, {configs = {languages = "c++17"}}))
    end)
