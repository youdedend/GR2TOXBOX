// SPDX-License-Identifier: GPL-2.0-or-later
// The name-resolution calls the log server's URL helper makes.
#pragma once
#include "winsock2.h"
#include <cstddef>
constexpr int INET_ADDRSTRLEN = 46;
struct addrinfo {
    int ai_flags, ai_family, ai_socktype, ai_protocol;
    std::size_t ai_addrlen;
    char* ai_canonname;
    sockaddr* ai_addr;
    addrinfo* ai_next;
};
int getaddrinfo(const char*, const char*, const addrinfo*, addrinfo**);
void freeaddrinfo(addrinfo*);
const char* inet_ntop(int, const void*, char*, std::size_t);
