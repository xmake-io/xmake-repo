package("spscqueue")
    set_kind("library", {headeronly = true})
    set_homepage("https://github.com/rigtorp/SPSCQueue")
    set_description("A bounded single-producer single-consumer queue for C++20")
    set_license("MIT")

    add_urls("https://github.com/rigtorp/SPSCQueue/archive/refs/tags/v$(version).tar.gz",
             "https://github.com/rigtorp/SPSCQueue.git")
    add_versions("2.0.1", "b2aa6bb53388f55778c704f80cb941e2208f447ad026601d189a8cb31acf5f45")

    on_install(function (package)
        os.cp("include", package:installdir())
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            void test() {
                rigtorp::SPSCQueue<int> queue(4);
                queue.push(42);
                queue.pop();
            }
        ]]}, {configs = {languages = "c++20"}, includes = "rigtorp/SPSCQueue.h"}))
    end)
