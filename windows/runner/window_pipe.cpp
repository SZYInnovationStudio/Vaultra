#include "window_pipe.h"

#include <flutter/standard_message_codec.h>

#include <cstring>
#include <string>

namespace {
constexpr DWORD kMaxPacket = 32768;
bool ReadAll(HANDLE handle, void* data, DWORD size) {
  auto bytes = static_cast<uint8_t*>(data);
  while (size) {
    DWORD count = 0;
    if (!ReadFile(handle, bytes, size, &count, nullptr) || !count) return false;
    bytes += count;
    size -= count;
  }
  return true;
}

bool StartHelper(HANDLE input, HANDLE output, PROCESS_INFORMATION* child) {
  wchar_t exe[32768]{};
  if (!GetModuleFileNameW(nullptr, exe, 32768)) return false;
  std::wstring command = L"\"" + std::wstring(exe) + L"\" --vaultra-quick " +
                         std::to_wstring(reinterpret_cast<uintptr_t>(input)) +
                         L" " +
                         std::to_wstring(reinterpret_cast<uintptr_t>(output));
  STARTUPINFOEXW startup{};
  startup.StartupInfo.cb = sizeof(startup);
  SIZE_T size = 0;
  InitializeProcThreadAttributeList(nullptr, 1, 0, &size);
  std::vector<uint8_t> storage(size);
  startup.lpAttributeList =
      reinterpret_cast<LPPROC_THREAD_ATTRIBUTE_LIST>(storage.data());
  if (!InitializeProcThreadAttributeList(startup.lpAttributeList, 1, 0, &size))
    return false;
  HANDLE allowed[]{input, output};
  const bool ok =
      UpdateProcThreadAttribute(startup.lpAttributeList, 0,
                                PROC_THREAD_ATTRIBUTE_HANDLE_LIST, allowed,
                                sizeof(allowed), nullptr, nullptr) &&
      CreateProcessW(exe, command.data(), nullptr, nullptr, TRUE,
                     EXTENDED_STARTUPINFO_PRESENT | CREATE_NO_WINDOW, nullptr,
                     nullptr, &startup.StartupInfo, child);
  DeleteProcThreadAttributeList(startup.lpAttributeList);
  return ok;
}
}  // namespace

WindowPipe::~WindowPipe() { Stop(); }

bool WindowPipe::Launch(HWND owner) {
  if (connected_) {
    AllowSetForegroundWindow(GetProcessId(process_));
    return true;
  }
  Stop();
  SECURITY_ATTRIBUTES attrs{sizeof(SECURITY_ATTRIBUTES), nullptr, TRUE};
  HANDLE input = nullptr, output = nullptr;
  PROCESS_INFORMATION child{};
  const bool ok = CreatePipe(&input, &write_, &attrs, 65536) &&
                  CreatePipe(&read_, &output, &attrs, 65536) &&
                  SetHandleInformation(write_, HANDLE_FLAG_INHERIT, 0) &&
                  SetHandleInformation(read_, HANDLE_FLAG_INHERIT, 0) &&
                  StartHelper(input, output, &child);
  if (input) CloseHandle(input);
  if (output) CloseHandle(output);
  if (!ok) {
    Stop();
    return false;
  }
  process_ = child.hProcess;
  CloseHandle(child.hThread);
  AllowSetForegroundWindow(child.dwProcessId);
  Attach(owner, read_, write_);
  return true;
}

void WindowPipe::Attach(HWND owner, HANDLE input, HANDLE output) {
  read_ = input;
  write_ = output;
  connected_ = true;
  thread_ = std::thread(&WindowPipe::ReadLoop, this, owner);
}

void WindowPipe::Stop() {
  connected_ = false;
  if (write_) CloseHandle(write_);
  if (thread_.joinable()) {
    HANDLE thread = thread_.native_handle();
    do {
      CancelSynchronousIo(thread);
    } while (WaitForSingleObject(thread, 20) == WAIT_TIMEOUT);
    thread_.join();
  }
  if (read_) CloseHandle(read_);
  if (process_) CloseHandle(process_);
  read_ = write_ = process_ = nullptr;
  incoming_ = {};
}

bool WindowPipe::Send(const flutter::EncodableList& packet) {
  if (!connected_) return false;
  const auto data =
      flutter::StandardMessageCodec::GetInstance().EncodeMessage(Value(packet));
  if (data->size() > kMaxPacket) return false;
  const DWORD length = static_cast<DWORD>(data->size());
  std::vector<uint8_t> frame(sizeof(length) + length);
  memcpy(frame.data(), &length, sizeof(length));
  memcpy(frame.data() + sizeof(length), data->data(), length);
  DWORD written = 0;
  return WriteFile(write_, frame.data(), static_cast<DWORD>(frame.size()),
                   &written, nullptr) &&
         written == frame.size();
}

void WindowPipe::ReadLoop(HWND owner) {
  while (connected_) {
    DWORD length = 0;
    if (!ReadAll(read_, &length, sizeof(length)) || length > kMaxPacket ||
        !length)
      break;
    std::vector<uint8_t> packet(length);
    if (!ReadAll(read_, packet.data(), length)) break;
    {
      std::lock_guard<std::mutex> guard(lock_);
      if (incoming_.size() >= 64) break;
      incoming_.push(std::move(packet));
    }
    PostMessageW(owner, kNotify, 0, 0);
  }
  connected_ = false;
  PostMessageW(owner, kNotify, 0, 0);
}

std::unique_ptr<WindowPipe::Value> WindowPipe::Receive() {
  std::lock_guard<std::mutex> guard(lock_);
  if (incoming_.empty()) return nullptr;
  auto data = std::move(incoming_.front());
  incoming_.pop();
  return flutter::StandardMessageCodec::GetInstance().DecodeMessage(data);
}
