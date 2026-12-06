// language: C++17, file: injector.cpp, target: Windows 11, MSVC
// Injects a DLL into RobloxPlayerBeta.exe
// Build: cl /std:c++17 /O2 injector.cpp /link advapi32.lib

#include <windows.h>
#include <tlhelp32.h>
#include <string>
#include <iostream>
#include <filesystem>

namespace fs = std::filesystem;

static DWORD find_pid(const wchar_t* target) {
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snap == INVALID_HANDLE_VALUE) return 0;
    PROCESSENTRY32W pe{ .dwSize = sizeof(pe) };
    DWORD pid = 0;
    if (Process32FirstW(snap, &pe)) {
        do {
            if (_wcsicmp(pe.szExeFile, target) == 0) { pid = pe.th32ProcessID; break; }
        } while (Process32NextW(snap, &pe));
    }
    CloseHandle(snap);
    return pid;
}

static bool inject(DWORD pid, const std::wstring& dll_path) {
    if (!fs::exists(dll_path)) { std::wcerr << L"[!] DLL not found: " << dll_path << L"\n"; return false; }
    HANDLE proc = OpenProcess(PROCESS_CREATE_THREAD|PROCESS_VM_OPERATION|PROCESS_VM_WRITE|PROCESS_VM_READ, FALSE, pid);
    if (!proc) { std::cerr << "[!] OpenProcess failed: " << GetLastError() << "\n"; return false; }
    std::wstring abs_path = fs::absolute(dll_path).wstring();
    size_t path_bytes = (abs_path.size() + 1) * sizeof(wchar_t);
    LPVOID remote_buf = VirtualAllocEx(proc, nullptr, path_bytes, MEM_COMMIT|MEM_RESERVE, PAGE_READWRITE);
    if (!remote_buf) { CloseHandle(proc); return false; }
    if (!WriteProcessMemory(proc, remote_buf, abs_path.c_str(), path_bytes, nullptr)) {
        VirtualFreeEx(proc, remote_buf, 0, MEM_RELEASE); CloseHandle(proc); return false;
    }
    HMODULE k32 = GetModuleHandleW(L"kernel32.dll");
    FARPROC llw = GetProcAddress(k32, "LoadLibraryW");
    HANDLE thread = CreateRemoteThread(proc, nullptr, 0, reinterpret_cast<LPTHREAD_START_ROUTINE>(llw), remote_buf, 0, nullptr);
    if (!thread) { VirtualFreeEx(proc, remote_buf, 0, MEM_RELEASE); CloseHandle(proc); return false; }
    WaitForSingleObject(thread, 8000);
    DWORD exit_code = 0;
    GetExitCodeThread(thread, &exit_code);
    bool ok = exit_code != 0;
    CloseHandle(thread);
    VirtualFreeEx(proc, remote_buf, 0, MEM_RELEASE);
    CloseHandle(proc);
    return ok;
}

int wmain(int argc, wchar_t* argv[]) {
    std::wstring dll = (argc > 1) ? argv[1] : L"hook.dll";
    std::wcout << L"[*] Waiting for RobloxPlayerBeta.exe...\n";
    DWORD pid = 0;
    while (!(pid = find_pid(L"RobloxPlayerBeta.exe"))) Sleep(500);
    std::wcout << L"[*] Found PID " << pid << L" — injecting " << dll << L"\n";
    if (inject(pid, dll)) std::wcout << L"[+] Injected. Execute bloxfruits.lua in the hook console.\n";
    else { std::wcerr << L"[-] Injection failed.\n"; return 1; }
    return 0;
}
