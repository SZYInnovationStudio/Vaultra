#ifndef VAULTRA_WINDOW_PIPE_H_
#define VAULTRA_WINDOW_PIPE_H_

#include <flutter/encodable_value.h>
#include <windows.h>

#include <atomic>
#include <memory>
#include <mutex>
#include <queue>
#include <thread>
#include <vector>

// A private, inherited pair of anonymous pipes. Neither window accepts
// credentials or message payloads from window messages or named endpoints.
class WindowPipe {
 public:
  using Value = flutter::EncodableValue;
  static constexpr UINT kNotify = WM_APP + 65;
  ~WindowPipe();
  bool Launch(HWND owner);
  void Attach(HWND owner, HANDLE input, HANDLE output);
  void Stop();
  bool Send(const flutter::EncodableList& packet);
  std::unique_ptr<Value> Receive();
  bool Connected() const { return connected_; }

 private:
  void ReadLoop(HWND owner);
  std::thread thread_;
  std::mutex lock_;
  std::queue<std::vector<uint8_t>> incoming_;
  std::atomic<bool> connected_{false};
  HANDLE read_ = nullptr, write_ = nullptr, process_ = nullptr;
};
#endif
