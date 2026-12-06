// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include <cstdint>
#include <cstdio>
int _open_osfhandle(std::intptr_t, int);
std::FILE* _fdopen(int, const char*);
int _close(int);
