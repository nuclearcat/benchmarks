// SPDX-License-Identifier: GPL-2.0-only
// Prepare the original routes on the build machine for a small x86 target.
#include "review/inputs.h"
#include <bit>
#include <iostream>

int main(int argc, char **argv) try {
    static_assert(std::endian::native == std::endian::little && sizeof(Route) == 12);
    require(argc == 2, "usage: tables OUTPUT_DIRECTORY (run from data/)");
    for (const string name : {"scatter100k", "real100k", "full"}) {
        const auto p = review_policy(name);
        std::ofstream out(string(argv[1]) + "/" + name + ".routes", std::ios::binary);
        out.write(reinterpret_cast<const char *>(p.routes.data()), p.routes.size()*sizeof(Route));
        out.close();
        require(bool(out), "write " + name);
        std::cout << name << " " << p.routes.size() << '\n';
    }
} catch (const std::exception &e) {
    std::cerr << e.what() << '\n';
    return 1;
}
