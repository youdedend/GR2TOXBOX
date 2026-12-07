// SPDX-License-Identifier: GPL-2.0-or-later
// The socket calls the Wi-Fi log server makes, as the SDK declares them.
#pragma once
#include "windows.h"
using SOCKET = std::uintptr_t;
constexpr SOCKET INVALID_SOCKET = ~static_cast<SOCKET>(0);
#ifndef MAKEWORD
#define MAKEWORD(a, b) (static_cast<WORD>(((a) & 0xff) | (((b) & 0xff) << 8)))
#endif
constexpr int AF_INET = 2, SOCK_STREAM = 1, IPPROTO_TCP = 6;
constexpr int SOL_SOCKET = 0xffff, SO_REUSEADDR = 4;
constexpr unsigned long INADDR_ANY = 0;
struct WSADATA {
    WORD wVersion, wHighVersion;
    char iMaxSockets, iMaxUdpDg;
    char* lpVendorInfo;
};
struct in_addr { unsigned long s_addr; };
struct sockaddr {
    short sa_family;
    char sa_data[14];
};
struct sockaddr_in {
    short sin_family;
    unsigned short sin_port;
    in_addr sin_addr;
    char sin_zero[8];
};
int WSAStartup(WORD, WSADATA*);
int WSACleanup();
SOCKET socket(int, int, int);
int setsockopt(SOCKET, int, int, const char*, int);
int bind(SOCKET, const sockaddr*, int);
int listen(SOCKET, int);
SOCKET accept(SOCKET, sockaddr*, int*);
int recv(SOCKET, char*, int, int);
int send(SOCKET, const char*, int, int);
int closesocket(SOCKET);
unsigned short htons(unsigned short);
unsigned long htonl(unsigned long);
