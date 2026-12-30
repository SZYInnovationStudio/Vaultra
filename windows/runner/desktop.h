#ifndef VAULTRA_DESKTOP_H_
#define VAULTRA_DESKTOP_H_

#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <array>
#include <memory>
#include <string>

#include "window_pipe.h"

class Desktop {
 public:
  static constexpr UINT kRestore = WM_APP + 63;
  Desktop(HWND main, flutter::FlutterEngine* engine);
  ~Desktop();
  void FirstFrame();
  bool Handle(UINT message, WPARAM wparam, LPARAM lparam);

 private:
  using Value = flutter::EncodableValue;
  using Channel = flutter::MethodChannel<Value>;
  using Reply = std::unique_ptr<flutter::MethodResult<Value>>;
  void MainCall(const flutter::MethodCall<Value>& call, Reply result);
  void FromPopup(const flutter::EncodableList& message);
  bool Icon(bool enable);
  void Menu();
  RECT Anchor() const;
  void Toggle();
  void ShowMain();
  void HideMain();
  void Dismiss(bool restore = true);

  HWND main_;
  Channel host_;
  WindowPipe pipe_;
  std::array<std::wstring, 4> labels_;
  const UINT explorer_ = RegisterWindowMessageW(L"TaskbarCreated");
  bool tray_ = false, silent_ = false;
  bool opening_ = false, visible_ = false, return_to_tray_ = false;
  int session_ = 0;
  ULONGLONG ignore_until_ = 0;
  RECT anchor_{};
};
#endif
