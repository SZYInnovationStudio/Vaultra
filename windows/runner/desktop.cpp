#include "desktop.h"

#include <dwmapi.h>
#include <flutter/method_result_functions.h>
#include <shellapi.h>
#include <wtsapi32.h>

#include "resource.h"

namespace {
constexpr UINT kTray = WM_APP + 60;
constexpr UINT kQuit = WM_APP + 61;
constexpr wchar_t kRun[] = L"Software\\Microsoft\\Windows\\CurrentVersion\\Run";
constexpr wchar_t kApp[] = L"Vaultra";
constexpr UINT kIconId = 1;

std::wstring StartupCommand() {
  wchar_t path[MAX_PATH]{};
  const DWORD length = GetModuleFileNameW(nullptr, path, MAX_PATH);
  if (!length || length >= MAX_PATH) return {};
  std::wstring command = L"\"" + std::wstring(path) + L"\" --vaultra-login";
  return command.size() < MAX_PATH ? command : std::wstring();
}

bool Registered() {
  wchar_t data[MAX_PATH]{};
  DWORD size = sizeof(data);
  const auto command = StartupCommand();
  return !command.empty() &&
         RegGetValueW(HKEY_CURRENT_USER, kRun, kApp, RRF_RT_REG_SZ, nullptr,
                      data, &size) == ERROR_SUCCESS &&
         _wcsicmp(command.c_str(), data) == 0;
}

bool SetStartup(bool enable) {
  if (!enable) {
    if (!Registered()) return true;
    return RegDeleteKeyValueW(HKEY_CURRENT_USER, kRun, kApp) == ERROR_SUCCESS;
  }
  const auto command = StartupCommand();
  if (command.empty()) return false;
  return RegSetKeyValueW(HKEY_CURRENT_USER, kRun, kApp, REG_SZ, command.c_str(),
                         static_cast<DWORD>((command.size() + 1) *
                                            sizeof(wchar_t))) == ERROR_SUCCESS;
}

std::wstring Wide(const std::string& input) {
  const int size =
      MultiByteToWideChar(CP_UTF8, 0, input.c_str(), -1, nullptr, 0);
  if (!size) return {};
  std::wstring value(size, 0);
  MultiByteToWideChar(CP_UTF8, 0, input.c_str(), -1, value.data(), size);
  value.pop_back();
  return value;
}

POINT Center(const RECT& rect) {
  return {(rect.left + rect.right) / 2, (rect.top + rect.bottom) / 2};
}
}  // namespace

Desktop::Desktop(HWND main, flutter::FlutterEngine* engine)
    : main_(main),
      host_(engine->messenger(), "cn.szystudio.vaultra/desktop",
            &flutter::StandardMethodCodec::GetInstance()) {
  host_.SetMethodCallHandler([this](const auto& call, auto result) {
    MainCall(call, std::move(result));
  });
}

Desktop::~Desktop() {
  host_.SetMethodCallHandler(nullptr);
  Icon(false);
  pipe_.Stop();
}

void Desktop::FirstFrame() {
  if (silent_ && tray_) return;
  ShowWindow(main_, SW_SHOWNORMAL);
  // STARTUPINFO can override the first show request with SW_HIDE.
  if (!IsWindowVisible(main_)) ShowWindow(main_, SW_SHOW);
  if (IsWindowVisible(main_)) host_.InvokeMethod("shown", nullptr);
}

void Desktop::MainCall(const flutter::MethodCall<Value>& call, Reply result) {
  const auto& name = call.method_name();
  const auto* args = call.arguments();
  if (name == "menu") {
    const auto& labels = std::get<flutter::EncodableList>(*args);
    for (size_t i = 0; i < labels_.size(); ++i) {
      labels_[i] = Wide(std::get<std::string>(labels.at(i)));
    }
  } else if (name == "tray") {
    const bool enable = std::get<bool>(*args);
    if (!enable) {
      Dismiss(false);
      pipe_.Stop();
    }
    if (!Icon(enable)) return result->Error("tray");
  } else if (name == "registered") {
    return result->Success(Value(Registered()));
  } else if (name == "startup") {
    if (!SetStartup(std::get<bool>(*args))) return result->Error("startup");
  } else if (name == "silent") {
    silent_ = tray_ && Registered();
    if (!silent_) return result->Error("silent");
  } else if (name == "unlock") {
    if (opening_ && session_ == std::get<int>(*args)) {
      return_to_tray_ = !IsWindowVisible(main_) || IsIconic(main_);
      ShowMain();
    }
  } else if (name == "present") {
    const auto& data = std::get<flutter::EncodableMap>(*args);
    if (tray_ && (opening_ || visible_) &&
        std::get<int>(data.at(Value("token"))) == session_) {
      if (return_to_tray_) {
        // The user requested only the quick view. Don't expose the full
        // dashboard behind it after the main window has handled the PIN.
        const BOOL cloak = TRUE;
        DwmSetWindowAttribute(main_, DWMWA_CLOAK, &cloak, sizeof(cloak));
      }
      if (!pipe_.Launch(main_) ||
          !pipe_.Send({Value("present"), *args,
                       Value(static_cast<int>(anchor_.left)),
                       Value(static_cast<int>(anchor_.top)),
                       Value(static_cast<int>(anchor_.right)),
                       Value(static_cast<int>(anchor_.bottom))})) {
        Dismiss(false);
        ShowMain();
      }
    }
  } else if (name == "dismiss") {
    Dismiss();
  } else if (name == "quit") {
    PostMessageW(main_, kQuit, 0, 0);
  } else {
    return result->NotImplemented();
  }
  result->Success();
}

bool Desktop::Icon(bool enable) {
  if (tray_ == enable) return true;
  NOTIFYICONDATAW icon{};
  icon.cbSize = sizeof(icon);
  icon.uID = kIconId;
  icon.hWnd = main_;
  if (!enable) {
    tray_ = false;
    WTSUnRegisterSessionNotification(main_);
    Shell_NotifyIconW(NIM_DELETE, &icon);
    return true;
  }
  icon.uFlags = NIF_ICON | NIF_TIP | NIF_MESSAGE | NIF_SHOWTIP;
  icon.uCallbackMessage = kTray;
  icon.hIcon =
      LoadIconW(GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDI_APP_ICON));
  wcsncpy_s(icon.szTip, labels_[3].c_str(), _TRUNCATE);
  if (!Shell_NotifyIconW(NIM_ADD, &icon)) return false;
  icon.uVersion = NOTIFYICON_VERSION_4;
  tray_ = Shell_NotifyIconW(NIM_SETVERSION, &icon) != FALSE;
  if (!tray_) Shell_NotifyIconW(NIM_DELETE, &icon);
  if (tray_) WTSRegisterSessionNotification(main_, NOTIFY_FOR_THIS_SESSION);
  return tray_;
}

RECT Desktop::Anchor() const {
  NOTIFYICONIDENTIFIER id{};
  id.cbSize = sizeof(id);
  id.hWnd = main_;
  id.uID = kIconId;
  RECT rect{};
  if (Shell_NotifyIconGetRect(&id, &rect) == S_OK && !IsRectEmpty(&rect)) {
    return rect;
  }
  POINT cursor{};
  GetCursorPos(&cursor);
  return {cursor.x - 1, cursor.y - 1, cursor.x + 1, cursor.y + 1};
}

void Desktop::Toggle() {
  if (visible_ || opening_) {
    Dismiss();
    return;
  }
  if (GetTickCount64() < ignore_until_) {
    ignore_until_ = 0;
    return;
  }
  anchor_ = Anchor();
  opening_ = true;
  ++session_;
  host_.InvokeMethod("open", std::make_unique<Value>(session_));
}

void Desktop::ShowMain() {
  silent_ = false;
  ShowWindow(main_, IsIconic(main_) ? SW_RESTORE : SW_SHOW);
  SetForegroundWindow(main_);
}

void Desktop::HideMain() {
  Dismiss(false);
  host_.InvokeMethod("hidden", nullptr);
  ShowWindow(main_, SW_HIDE);
}

void Desktop::Menu() {
  Dismiss();
  HMENU menu = CreatePopupMenu();
  if (!menu) return;
  AppendMenuW(menu, MF_STRING, 1, labels_[0].c_str());
  AppendMenuW(menu, MF_STRING, 2, labels_[1].c_str());
  AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  AppendMenuW(menu, MF_STRING, 3, labels_[2].c_str());
  const POINT position = Center(Anchor());
  SetForegroundWindow(main_);
  const int action =
      TrackPopupMenu(menu, TPM_RETURNCMD | TPM_RIGHTBUTTON | TPM_NONOTIFY,
                     position.x, position.y, 0, main_, nullptr);
  DestroyMenu(menu);
  PostMessageW(main_, WM_NULL, 0, 0);
  if (action == 1) ShowMain();
  if (action == 2) HideMain();
  if (action == 3) PostMessageW(main_, kQuit, 0, 0);
}

bool Desktop::Handle(UINT message, WPARAM wparam, LPARAM lparam) {
  if (message == explorer_ && tray_) {
    WTSUnRegisterSessionNotification(main_);
    tray_ = false;
    if (!Icon(true)) ShowMain();
    return true;
  }
  switch (message) {
    case kTray:
      if (!tray_) break;
      switch (LOWORD(lparam)) {
        case NIN_SELECT:
        case NIN_KEYSELECT:
          Toggle();
          break;
        case WM_CONTEXTMENU:
          Menu();
          break;
      }
      return true;
    case kRestore:
      Dismiss(false);
      ShowMain();
      return true;
    case WM_CLOSE:
      if (!tray_) break;
      HideMain();
      return true;
    case WM_WTSSESSION_CHANGE:
      if (tray_ && wparam == WTS_SESSION_LOCK) {
        Dismiss();
        host_.InvokeMethod("hidden", nullptr);
      }
      break;
    case WM_SIZE:
      if (wparam == SIZE_MINIMIZED) Dismiss(false);
      break;
    case WM_DISPLAYCHANGE:
      Dismiss();
      break;
    case WindowPipe::kNotify:
      while (auto packet = pipe_.Receive()) {
        FromPopup(std::get<flutter::EncodableList>(*packet));
      }
      if (!pipe_.Connected() && (opening_ || visible_)) {
        Dismiss(false);
        ShowMain();
      }
      return true;
    case kQuit:
      Icon(false);
      PostMessageW(main_, WM_CLOSE, 0, 0);
      return true;
  }
  return false;
}

void Desktop::Dismiss(bool restore) {
  if (!opening_ && !visible_) return;
  pipe_.Send({Value("clear"), Value(session_)});
  ++session_;
  visible_ = opening_ = false;
  host_.InvokeMethod("closed", nullptr);
  if (return_to_tray_) {
    return_to_tray_ = false;
    if (restore) HideMain();
    const BOOL cloak = FALSE;
    DwmSetWindowAttribute(main_, DWMWA_CLOAK, &cloak, sizeof(cloak));
  }
}

void Desktop::FromPopup(const flutter::EncodableList& message) {
  const auto& name = std::get<std::string>(message[0]);
  const int token = std::get<int>(message[1]);
  if (token != session_ || !tray_ || (!opening_ && !visible_)) return;
  if (name == "visible") {
    visible_ = true;
    opening_ = false;
  } else if (name == "closed") {
    if (std::get<bool>(message[2]))
      ignore_until_ = GetTickCount64() + GetDoubleClickTime();
    Dismiss();
  } else if (name == "code" || (name == "copy" && visible_)) {
    const int request = std::get<int>(message[2]);
    auto args = std::make_unique<Value>(
        flutter::EncodableList{Value(token), message[3]});
    auto respond = [this, token, request](const Value* data) {
      if (session_ == token && pipe_.Connected()) {
        pipe_.Send({Value("result"), Value(token), Value(request),
                    data ? *data : Value()});
      }
    };
    host_.InvokeMethod(name, std::move(args),
                       std::make_unique<flutter::MethodResultFunctions<Value>>(
                           respond,
                           [respond](const auto&, const auto&, const auto*) {
                             respond(nullptr);
                           },
                           [respond]() { respond(nullptr); }));
  }
}
