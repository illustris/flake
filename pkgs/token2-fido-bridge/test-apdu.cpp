#include <cassert>
#include <numeric>
#include "pcsc.hpp"

using fido2bridge::Bytes;
using fido2bridge::u2f_command_data;

int main() {
    // Chromium U2F_REGISTER: two 32-byte parameters, extended Lc and Le.
    Bytes params(64);
    std::iota(params.begin(), params.end(), 1);
    Bytes request{0, 1, 3, 0, 0, 0, 64};
    request.insert(request.end(), params.begin(), params.end());
    assert(u2f_command_data(request) == params);
    request.insert(request.end(), {0, 0});
    assert(u2f_command_data(request) == params);

    // U2F_AUTHENTICATE with a 191-byte key handle crosses the short Lc limit.
    params.push_back(191);
    params.resize(256, 0xab);
    request = {0, 2, 3, 0, 0, 1, 0};
    request.insert(request.end(), params.begin(), params.end());
    request.insert(request.end(), {0, 1});
    assert(u2f_command_data(request) == params);

    assert(u2f_command_data({0, 1, 0, 0, 1, 42}) == Bytes{42});
    assert(u2f_command_data({0, 1, 0, 0, 1, 42, 0}) == Bytes{42});
    assert(u2f_command_data({0, 3, 0, 0}) == Bytes{});
    assert(u2f_command_data({0, 3, 0, 0, 0}) == Bytes{});
    assert(u2f_command_data({0, 3, 0, 0, 0, 0, 0}) == Bytes{});

    // Malformed commands must not be forwarded as empty requests.
    assert(!u2f_command_data({0, 1, 0}));
    assert(!u2f_command_data({0, 1, 0, 0, 2, 42}));
    assert(!u2f_command_data({0, 1, 0, 0, 0, 1}));
    assert(!u2f_command_data({0, 1, 0, 0, 0, 0, 0, 42}));
    assert(!u2f_command_data({0, 1, 0, 0, 0, 0, 64, 42}));
    assert(!u2f_command_data({0, 1, 0, 0, 0, 0, 1, 42, 0}));
}
