#include "flutter_window.h"

#include <optional>
#include <set>
#include <dwmapi.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include "utils.h"

#include "flutter/generated_plugin_registrant.h"

namespace {
using Value = flutter::EncodableValue;
using Channel = flutter::MethodChannel<Value>;
constexpr char kChannel[] = "cn.szystudio.vaultra/files";

int CALLBACK CollectFont(const LOGFONTW* font, const TEXTMETRICW*, DWORD,
                         LPARAM data) {
  if (font->lfFaceName[0] != L'@') {
    reinterpret_cast<std::set<std::string>*>(data)->insert(
        Utf8FromUtf16(font->lfFaceName));
  }
  return 1;
}

void Appearance(HWND window, const flutter::MethodCall<Value>& call,
                std::unique_ptr<flutter::MethodResult<Value>> result) {
  if (call.method_name() == "caption") {
    const auto* value = call.arguments()
                            ? std::get_if<int32_t>(call.arguments())
                            : nullptr;
    if (!value) {
      result->Error("caption");
      return;
    }
    const BOOL dark = (*value & 0x1000000) != 0;
    const COLORREF color = RGB(*value >> 16, *value >> 8, *value);
    // Immersive dark mode and caption color. Older DWM versions ignore
    // unsupported attributes and retain the platform caption.
    if (FAILED(DwmSetWindowAttribute(window, 20, &dark, sizeof(dark)))) {
      DwmSetWindowAttribute(window, 19, &dark, sizeof(dark));
    }
    DwmSetWindowAttribute(window, 35, &color, sizeof(color));
    result->Success();
  } else if (call.method_name() == "sidebarBackdrop") {
    const auto* enabled = call.arguments()
                              ? std::get_if<bool>(call.arguments())
                              : nullptr;
    const bool enable = enabled && *enabled;
    // DWMWA_SYSTEMBACKDROP_TYPE (Windows 11 22H2 and later).
    // DWMSBT_MAINWINDOW is Mica. Flutter paints only the rail translucent.
    int backdrop = enable ? 2 : 1;
    bool active = false;
    if (SUCCEEDED(DwmSetWindowAttribute(window, 38, &backdrop, sizeof(backdrop)))) {
      MARGINS margins{};
      if (enable) margins = {-1, -1, -1, -1};
      active = SUCCEEDED(DwmExtendFrameIntoClientArea(window, &margins)) && enable;
    }
    result->Success(Value(active));
  } else if (call.method_name() == "fonts") {
    LOGFONTW filter{};
    filter.lfCharSet = DEFAULT_CHARSET;
    std::set<std::string> families;
    HDC dc = GetDC(nullptr);
    if (dc) {
      EnumFontFamiliesExW(dc, &filter, CollectFont,
                          reinterpret_cast<LPARAM>(&families), 0);
      ReleaseDC(nullptr, dc);
    }
    flutter::EncodableList fonts;
    for (const auto& family : families) fonts.emplace_back(family);
    result->Success(Value(fonts));
  } else if (call.method_name() == "wallpaper") {
    wchar_t path[MAX_PATH]{};
    if (SystemParametersInfoW(SPI_GETDESKWALLPAPER, MAX_PATH, path, 0)
        && path[0] != 0) {
      result->Success(Value(Utf8FromUtf16(path)));
    } else {
      result->Error("wallpaper");
    }
  } else {
    result->NotImplemented();
  }
}
}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  desktop_ = std::make_unique<Desktop>(GetHandle(), flutter_controller_->engine());
  Channel(flutter_controller_->engine()->messenger(), kChannel,
          &flutter::StandardMethodCodec::GetInstance())
      .SetMethodCallHandler([this](const auto& call, auto result) {
        Appearance(GetHandle(), call, std::move(result));
      });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    if (desktop_) desktop_->FirstFrame();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  desktop_.reset();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (desktop_ && desktop_->Handle(message, wparam, lparam)) return 0;
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_SETTINGCHANGE:
      if (wparam == SPI_SETDESKWALLPAPER && flutter_controller_) {
        Channel(flutter_controller_->engine()->messenger(), kChannel,
                &flutter::StandardMethodCodec::GetInstance())
            .InvokeMethod("wallpaperChanged", nullptr);
      }
      break;
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
