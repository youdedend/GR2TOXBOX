// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Dropped in from https://github.com/youdedend/xbox-uwp-playbook (templates/xbox_wifi_log_server.h).
// The playbook marks these patterns as verified on Xbox Series X|S Dev Mode hardware.
//   xbox::net::WifiLogServer srv;
//   srv.Start(localStateDir, 8080); // Phone browser opens http://<xbox-ip>:8080
// Source: https://github.com/youdedend/xbox-uwp-playbook
#pragma once

#include <atomic>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <thread>
#include <vector>

#if defined(GR2_XBOX_UWP) || defined(_WIN32)
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <fileapifromapp.h>
#pragma comment(lib, "ws2_32.lib")

namespace xbox::net {

class WifiLogServer {
public:
    ~WifiLogServer() { Stop(); }

    bool Start(const std::wstring& localStateDir, uint16_t port = 8080) {
        if (m_running.exchange(true)) return true;
        m_dir = localStateDir;
        if (!m_dir.empty() && m_dir.back() != L'\\' && m_dir.back() != L'/') m_dir += L'\\';
        m_port = port;

        WSADATA wsa{};
        if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0) {
            m_running = false;
            return false;
        }
        m_listen = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
        if (m_listen == INVALID_SOCKET) {
            WSACleanup();
            m_running = false;
            return false;
        }
        int opt = 1;
        setsockopt(m_listen, SOL_SOCKET, SO_REUSEADDR, reinterpret_cast<const char*>(&opt), sizeof(opt));

        sockaddr_in addr{};
        addr.sin_family = AF_INET;
        addr.sin_addr.s_addr = htonl(INADDR_ANY);
        addr.sin_port = htons(port);
        if (bind(m_listen, reinterpret_cast<sockaddr*>(&addr), sizeof(addr)) != 0 ||
            listen(m_listen, 4) != 0) {
            closesocket(m_listen);
            m_listen = INVALID_SOCKET;
            WSACleanup();
            m_running = false;
            return false;
        }
        m_thread = std::thread([this]() { ServeLoop(); });
        return true;
    }

    void Stop() {
        if (!m_running.exchange(false)) return;
        if (m_listen != INVALID_SOCKET) {
            closesocket(m_listen);
            m_listen = INVALID_SOCKET;
        }
        if (m_thread.joinable()) m_thread.join();
        WSACleanup();
    }

    // "http://<lan-ip>:8080/logs" for the launcher to show, or empty when the
    // console's address cannot be resolved.
    std::string Url() const {
        char host[256]{};
        if (gethostname(host, sizeof(host)) != 0) return {};
        addrinfo hints{};
        hints.ai_family = AF_INET;
        hints.ai_socktype = SOCK_STREAM;
        addrinfo* results = nullptr;
        if (getaddrinfo(host, nullptr, &hints, &results) != 0 || results == nullptr) return {};
        char ip[INET_ADDRSTRLEN]{};
        const char* text = inet_ntop(
            AF_INET, &reinterpret_cast<sockaddr_in*>(results->ai_addr)->sin_addr, ip, sizeof(ip));
        freeaddrinfo(results);
        if (text == nullptr) return {};
        return std::string("http://") + text + ":" + std::to_string(m_port) + "/logs";
    }

private:
    static bool IsSafeFilename(const std::string& name) {
        if (name.empty() || name.size() > 128) return false;
        if (name.find("..") != std::string::npos) return false;
        for (char c : name) {
            if (c == '/' || c == '\\' || c == ':' || static_cast<unsigned char>(c) < 32) return false;
        }
        return true;
    }

    static void SendAll(SOCKET s, const char* data, size_t len) {
        size_t sent = 0;
        while (sent < len) {
            int n = send(s, data + sent, static_cast<int>(len - sent), 0);
            if (n <= 0) break;
            sent += static_cast<size_t>(n);
        }
    }

    // Serves one file from `subdir` ("" for LocalState itself, "userdata\\log\\" for the
    // game's log). Returns false when the name is not one of ours or cannot be opened.
    bool SendFile(SOCKET client, const std::string& line, size_t prefix_len,
                  const std::wstring& subdir) {
        const size_t end = line.find(' ', prefix_len);
        const std::string fname =
            (end != std::string::npos) ? line.substr(prefix_len, end - prefix_len) : "";
        if (!IsSafeFilename(fname)) return false;
        const std::wstring wname(fname.begin(), fname.end());
        const std::wstring full = m_dir + subdir + wname;
        HANDLE h = CreateFile2FromAppW(full.c_str(), GENERIC_READ,
                                       FILE_SHARE_READ | FILE_SHARE_WRITE, OPEN_EXISTING, nullptr);
        if (h == INVALID_HANDLE_VALUE) return false;
        LARGE_INTEGER sz{};
        GetFileSizeEx(h, &sz);
        std::string hdr = "HTTP/1.1 200 OK\r\nContent-Type: text/plain; charset=utf-8\r\n"
                          "Content-Disposition: attachment; filename=\"" + fname + "\"\r\n"
                          "Content-Length: " + std::to_string(sz.QuadPart) + "\r\nConnection: close\r\n\r\n";
        SendAll(client, hdr.data(), hdr.size());
        char buf[8192];
        DWORD rd = 0;
        while (ReadFile(h, buf, sizeof(buf), &rd, nullptr) && rd > 0) {
            SendAll(client, buf, rd);
        }
        CloseHandle(h);
        return true;
    }

    void HandleClient(SOCKET client) {
        char req[1024]{};
        int n = recv(client, req, sizeof(req) - 1, 0);
        if (n <= 0) { closesocket(client); return; }
        std::string line(req, static_cast<size_t>(n));
        // /file/<name> is LocalState, /log/<name> is the game's log directory. Anything
        // else -- /, /logs -- is the index.
        const bool wants_file = line.rfind("GET /file/", 0) == 0;
        const bool wants_log = line.rfind("GET /log/", 0) == 0;
        if (wants_file || wants_log) {
            if (SendFile(client, line, wants_file ? 10 : 9, wants_file ? L"" : L"userdata\\log\\")) {
                closesocket(client);
                return;
            }
            const char* nf = "HTTP/1.1 404 Not Found\r\nConnection: close\r\n\r\nNot found";
            SendAll(client, nf, std::strlen(nf));
            closesocket(client);
            return;
        }

        // Index page: LocalState's own *.log / *.txt files, then the game's log directory.
        std::string body = "<!doctype html><html><head><meta name='viewport' content='width=device-width,initial-scale=1'>"
                           "<title>Xbox Dev Logs</title><style>body{font-family:sans-serif;background:#111;color:#eee;padding:20px}"
                           "a{display:block;padding:12px;margin:8px 0;background:#1e2430;color:#7dd3fc;text-decoration:none;border-radius:8px}</style></head>"
                           "<body><h2>Xbox LocalState Logs</h2>";
        const auto list_dir = [&](const wchar_t* subdir, const char* route) {
            WIN32_FIND_DATAW entry{};
            HANDLE find = FindFirstFileExFromAppW((m_dir + subdir + L"*").c_str(), FindExInfoBasic,
                                                  &entry, FindExSearchNameMatch, nullptr, 0);
            if (find == INVALID_HANDLE_VALUE) return;
            do {
                if (!(entry.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY)) {
                    std::wstring wn(entry.cFileName);
                    std::string fn(wn.begin(), wn.end());
                    if (fn.find(".log") != std::string::npos || fn.find(".txt") != std::string::npos) {
                        body += "<a href='" + std::string(route) + fn + "'>" + fn + "</a>";
                    }
                }
            } while (FindNextFileW(find, &entry));
            FindClose(find);
        };
        list_dir(L"", "/file/");
        list_dir(L"userdata\\log\\", "/log/");
        body += "</body></html>";
        std::string hdr = "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: " +
                          std::to_string(body.size()) + "\r\nConnection: close\r\n\r\n";
        SendAll(client, hdr.data(), hdr.size());
        SendAll(client, body.data(), body.size());
        closesocket(client);
    }

    void ServeLoop() {
        while (m_running.load()) {
            SOCKET c = accept(m_listen, nullptr, nullptr);
            if (c == INVALID_SOCKET) break;
            HandleClient(c);
        }
    }

    std::wstring      m_dir;
    uint16_t          m_port = 8080;
    SOCKET            m_listen = INVALID_SOCKET;
    std::atomic<bool> m_running{false};
    std::thread       m_thread;
};

} // namespace xbox::net
#endif
