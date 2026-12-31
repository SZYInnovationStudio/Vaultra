#include "quick_window.h"

#include <dwmapi.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <map>
#include <memory>
#include <string>

#include "tray_position.h"
#include "window_pipe.h"

namespace {
constexpr wchar_t kClass[] = L"VaultraQuickView";
constexpr int kPark = -32000;
constexpr UINT kDismiss = WM_APP + 62;

class QuickWindow {
 public:
  int Run(HANDLE input, HANDLE output);

 private:
  using Value = flutter::EncodableValue;
  using Channel = flutter::MethodChannel<Value>;
  using Reply = std::unique_ptr<flutter::MethodResult<Value>>;
  void FromMain(const flutter::EncodableList& packet);
  void PopupCall(const flutter::MethodCall<Value>& call, Reply result);
  void Position(int height);
  void Reveal(int token);
  void Park(bool notify = false, bool icon = false);
  static LRESULT CALLBACK PopupProc(HWND hwnd, UINT message, WPARAM wparam,
                                    LPARAM lparam);
  HWND popup_ = nullptr;
  WindowPipe pipe_;
  std::unique_ptr<flutter::FlutterViewController> controller_;
  std::unique_ptr<Channel> quick_;
  std::unique_ptr<Value> snapshot_;
  std::map<int, Reply> pending_;
  bool ready_ = false, visible_ = false;
  HWND previous_focus_ = nullptr;
  int session_ = 0, request_ = 0, hello_request_ = 0;
  RECT anchor_{};
};

// A separate rendering process avoids sharing ANGLE state between the two
// engines. It does not register plugins or execute the vault entry point.
int QuickWindow::Run(HANDLE input, HANDLE output) {
  WNDCLASSW wc{};
  wc.hInstance = GetModuleHandleW(nullptr);
  wc.hCursor = LoadCursor(nullptr, IDC_ARROW);
  wc.lpfnWndProc = PopupProc;
  wc.lpszClassName = kClass;
  if (!RegisterClassW(&wc) && GetLastError() != ERROR_CLASS_ALREADY_EXISTS)
    return EXIT_FAILURE;
  popup_ =
      CreateWindowExW(WS_EX_TOOLWINDOW | WS_EX_LAYERED | WS_EX_TOPMOST, kClass,
                      L"Vaultra", WS_POPUP | WS_CLIPCHILDREN, kPark, kPark, 364,
                      420, nullptr, nullptr, wc.hInstance, this);
  if (!popup_) return EXIT_FAILURE;
  SetLayeredWindowAttributes(popup_, 0, 0, LWA_ALPHA);
  const BOOL disable = TRUE;
  DwmSetWindowAttribute(popup_, DWMWA_TRANSITIONS_FORCEDISABLED, &disable,
                        sizeof(disable));
  ShowWindow(popup_, SW_SHOWNOACTIVATE);
  flutter::DartProject project(L"data");
  project.set_dart_entrypoint("quickViewMain");
  controller_ =
      std::make_unique<flutter::FlutterViewController>(364, 420, project);
  if (!controller_->engine() || !controller_->view()) {
    DestroyWindow(popup_);
    return EXIT_FAILURE;
  }
  quick_ = std::make_unique<Channel>(
      controller_->engine()->messenger(), "cn.szystudio.vaultra/quick",
      &flutter::StandardMethodCodec::GetInstance());
  quick_->SetMethodCallHandler([this](const auto& call, auto result) {
    PopupCall(call, std::move(result));
  });
  HWND child = controller_->view()->GetNativeWindow();
  SetParent(child, popup_);
  MoveWindow(child, 0, 0, 364, 420, TRUE);
  controller_->ForceRedraw();
  pipe_.Attach(popup_, input, output);
  MSG msg{};
  while (GetMessageW(&msg, nullptr, 0, 0) > 0) {
    TranslateMessage(&msg);
    DispatchMessageW(&msg);
  }
  pipe_.Stop();
  quick_->SetMethodCallHandler(nullptr);
  quick_.reset();
  controller_.reset();
  DestroyWindow(popup_);
  return EXIT_SUCCESS;
}

void QuickWindow::FromMain(const flutter::EncodableList& packet) {
  const auto& name = std::get<std::string>(packet[0]);
  if (name == "present") {
    const auto& data = std::get<flutter::EncodableMap>(packet[1]);
    int token = std::get<int>(data.at(Value("token")));
    if (token != session_) {
      Park();
      session_ = token;
      anchor_ = {std::get<int>(packet[2]), std::get<int>(packet[3]),
                 std::get<int>(packet[4]), std::get<int>(packet[5])};
      Position(420);
    }
    snapshot_ = std::make_unique<Value>(packet[1]);
    if (ready_) quick_->InvokeMethod("present", std::move(snapshot_));
  } else if (std::get<int>(packet[1]) == session_) {
    if (name == "clear") {
      Park();
    } else if (name == "result") {
      const auto it = pending_.find(std::get<int>(packet[2]));
      if (it != pending_.end()) {
        // Windows Hello temporarily owns focus. Never reveal the panel over
        // another application if Windows declines our focus request.
        if (it->first == hello_request_) {
          hello_request_ = 0;
          SetForegroundWindow(popup_);
          if (GetForegroundWindow() != popup_) {
            Park(true);
            return;
          }
          SetFocus(controller_->view()->GetNativeWindow());
          SetLayeredWindowAttributes(popup_, 0, 255, LWA_ALPHA);
        }
        it->second->Success(packet[3]);
        pending_.erase(it);
      }
    }
  }
}

void QuickWindow::Park(bool notify, bool icon) {
  if (!session_) return;
  const int token = session_;
  visible_ = false;
  hello_request_ = 0;
  KillTimer(popup_, 1);
  session_ = 0;
  SetLayeredWindowAttributes(popup_, 0, 0, LWA_ALPHA);
  SetWindowPos(popup_, HWND_NOTOPMOST, kPark, kPark, 0, 0,
               SWP_NOACTIVATE | SWP_NOSIZE);
  if (GetForegroundWindow() == popup_) {
    if (previous_focus_ != popup_ && IsWindowVisible(previous_focus_)) {
      SetForegroundWindow(previous_focus_);
    } else {
      SetActiveWindow(nullptr);
    }
  }
  previous_focus_ = nullptr;
  if (notify) pipe_.Send({Value("closed"), Value(token), Value(icon)});
  if (ready_) quick_->InvokeMethod("clear", nullptr);
  snapshot_.reset();
  for (auto& entry : pending_) entry.second->Success();
  pending_.clear();
}

void QuickWindow::Position(int height) {
  HMONITOR monitor = MonitorFromRect(&anchor_, MONITOR_DEFAULTTONEAREST);
  MONITORINFO info{};
  info.cbSize = sizeof(info);
  if (!GetMonitorInfoW(monitor, &info)) return;
  const int dpi = static_cast<int>(FlutterDesktopGetDpiForMonitor(monitor));
  auto pixels = [dpi](int v) { return MulDiv(v, dpi, 96); };
  const auto place = TrayPosition(info.rcMonitor, info.rcWork,
                                  POINT{(anchor_.left + anchor_.right) / 2,
                                        (anchor_.top + anchor_.bottom) / 2},
                                  pixels(364), pixels(height), pixels(10));
  const int w = place.right - place.left, h = place.bottom - place.top;
  SetWindowPos(popup_, HWND_TOPMOST, place.left, place.top, w, h,
               SWP_NOACTIVATE);
  HRGN region = CreateRoundRectRgn(0, 0, w + 1, h + 1, pixels(42), pixels(42));
  if (region && !SetWindowRgn(popup_, region, TRUE)) DeleteObject(region);
}

void QuickWindow::Reveal(int token) {
  if (!token || token != session_ || !popup_ || visible_) return;
  visible_ = true;
  previous_focus_ = GetForegroundWindow();
  SetForegroundWindow(popup_);
  if (GetForegroundWindow() == popup_) {
    SetFocus(controller_->view()->GetNativeWindow());
  } else {
    // A late foreground request can be declined by Windows. Keep the
    // panel clickable and watch for outside input until it gains focus.
    SetTimer(popup_, 1, 40, nullptr);
  }
  pipe_.Send({Value("visible"), Value(token)});
  SetLayeredWindowAttributes(popup_, 0, 255, LWA_ALPHA);
}

void QuickWindow::PopupCall(const flutter::MethodCall<Value>& call,
                            Reply result) {
  const auto& name = call.method_name();
  const auto* args = call.arguments();
  if (name == "ready") {
    ready_ = true;
    if (snapshot_) quick_->InvokeMethod("present", std::move(snapshot_));
  } else if (name == "resize") {
    const auto& values = std::get<flutter::EncodableList>(*args);
    if (session_ && std::get<int>(values[0]) == session_) {
      Position(std::get<int>(values[1]));
    }
  } else if (name == "paint" && !visible_ && session_ && std::get<int>(*args) == session_) {
    controller_->engine()->SetNextFrameCallback(
        [this, token = session_]() { Reveal(token); });
    controller_->ForceRedraw();
  } else if (name == "dismiss" && std::get<int>(*args) == session_) {
    Park(true);
  } else if (name == "code" || name == "copy" || name == "verify" ||
             name == "hello") {
    const auto& values = std::get<flutter::EncodableList>(*args);
    if (!session_ || std::get<int>(values[0]) != session_ ||
        (name != "code" && (!visible_ || hello_request_ != 0)))
      return result->Success();
    const int request = ++request_;
    if (pipe_.Send({Value(name), Value(session_), Value(request), values[1]})) {
      if (name == "hello") {
        hello_request_ = request;
        KillTimer(popup_, 1);
        SetLayeredWindowAttributes(popup_, 0, 0, LWA_ALPHA);
      }
      pending_[request] = std::move(result);
      return;
    }
  }
  result->Success();
}

LRESULT CALLBACK QuickWindow::PopupProc(HWND hwnd, UINT message, WPARAM wparam,
                                        LPARAM lparam) {
  if (message == WM_NCCREATE) {
    auto create = reinterpret_cast<CREATESTRUCTW*>(lparam);
    SetWindowLongPtrW(hwnd, GWLP_USERDATA,
                      reinterpret_cast<LONG_PTR>(create->lpCreateParams));
  }
  auto* self =
      reinterpret_cast<QuickWindow*>(GetWindowLongPtrW(hwnd, GWLP_USERDATA));
  if (!self || !self->controller_)
    return DefWindowProcW(hwnd, message, wparam, lparam);
  HWND child = self->controller_->view()->GetNativeWindow();
  switch (message) {
    case WindowPipe::kNotify:
      while (auto packet = self->pipe_.Receive()) {
        self->FromMain(std::get<flutter::EncodableList>(*packet));
      }
      if (!self->pipe_.Connected()) PostQuitMessage(0);
      return 0;
    case kDismiss:
      if (self->session_ == static_cast<int>(wparam))
        self->Park(true, lparam != 0);
      return 0;
    case WM_TIMER:
      if (wparam == 1 && self->visible_) {
        HWND focus = GetForegroundWindow();
        if (focus == hwnd) {
          KillTimer(hwnd, 1);
        } else {
          POINT point{};
          GetCursorPos(&point);
          RECT bounds{};
          GetWindowRect(hwnd, &bounds);
          const bool down =
              ((GetAsyncKeyState(VK_LBUTTON) | GetAsyncKeyState(VK_RBUTTON)) &
               0x8000) != 0;
          if ((down && !PtInRect(&bounds, point)) ||
              (focus && focus != self->previous_focus_)) {
            self->Park(true, down && PtInRect(&self->anchor_, point));
          }
        }
        return 0;
      }
      break;
    case WM_CLOSE:
      self->Park(true);
      return 0;
    case WM_DISPLAYCHANGE:
      self->Park(true);
      return 0;
    case WM_SIZE:
      MoveWindow(child, 0, 0, LOWORD(lparam), HIWORD(lparam), TRUE);
      break;
    case WM_ACTIVATE:
      if (LOWORD(wparam) != WA_INACTIVE) {
        SetFocus(child);
      } else if (self->visible_ && !self->hello_request_) {
        // Explorer can take focus on mouse-down before sending NIN_SELECT.
        POINT cursor{};
        GetCursorPos(&cursor);
        SetLayeredWindowAttributes(hwnd, 0, 0, LWA_ALPHA);
        PostMessageW(hwnd, kDismiss, self->session_,
                     PtInRect(&self->anchor_, cursor));
      }
      break;
  }
  auto handled = self->controller_->HandleTopLevelWindowProc(hwnd, message,
                                                             wparam, lparam);
  return handled ? *handled : DefWindowProcW(hwnd, message, wparam, lparam);
}

}  // namespace

int RunQuickWindow(HANDLE input, HANDLE output) {
  if (GetFileType(input) != FILE_TYPE_PIPE ||
      GetFileType(output) != FILE_TYPE_PIPE)
    return EXIT_FAILURE;
  CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
  const int code = QuickWindow().Run(input, output);
  CoUninitialize();
  return code;
}
