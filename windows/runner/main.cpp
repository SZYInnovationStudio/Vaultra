#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"
#include "quick_window.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  auto command_line_arguments = GetCommandLineArguments();
  if (command_line_arguments.size() == 3 &&
      command_line_arguments[0] == "--vaultra-quick") {
    return RunQuickWindow(
        reinterpret_cast<HANDLE>(strtoull(command_line_arguments[1].c_str(), nullptr, 10)),
        reinterpret_cast<HANDLE>(strtoull(command_line_arguments[2].c_str(), nullptr, 10)));
  }
  // Do not race another process creating the installation key or caching
  // an older app-lock policy. The OS closes this handle on process exit.
  HANDLE session = CreateMutexW(nullptr, FALSE, L"Local\\cn.szystudio.vaultra");
  if (!session) return EXIT_FAILURE;
  if (GetLastError() == ERROR_ALREADY_EXISTS) {
    if (HWND current = FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", L"Vaultra")) {
      DWORD owner = 0;
      GetWindowThreadProcessId(current, &owner);
      AllowSetForegroundWindow(owner);
      PostMessageW(current, Desktop::kRestore, 0, 0);
    }
    CloseHandle(session);
    return EXIT_SUCCESS;
  }
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");


  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  // Logical pixels. At 150% scaling the outer frame is 1382 by 806.
  Win32Window::Size size(921, 537);
  if (!window.Create(L"Vaultra", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}

