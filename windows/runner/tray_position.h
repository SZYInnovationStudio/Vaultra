#ifndef VAULTRA_TRAY_POSITION_H_
#define VAULTRA_TRAY_POSITION_H_

#include <windows.h>

#include <algorithm>
#include <array>
#include <cstdlib>

// All coordinates, including negative virtual-screen origins, are physical.
// Prefer a reserved work-area edge. A hidden taskbar has no inset, so use
// the nearest display edge to the notification icon instead.
inline RECT TrayPosition(RECT monitor, RECT work, POINT icon, int width,
                         int height, int gap) {
  enum Edge { kLeft, kTop, kRight, kBottom };
  const std::array<LONG, 4> inset{
      work.left - monitor.left, work.top - monitor.top,
      monitor.right - work.right, monitor.bottom - work.bottom};
  const std::array<LONG, 4> distance{
      std::abs(icon.x - monitor.left), std::abs(icon.y - monitor.top),
      std::abs(monitor.right - icon.x), std::abs(monitor.bottom - icon.y)};
  int edge = -1;
  for (int i = 0; i < 4; ++i) {
    if (inset[i] > 0 && (edge < 0 || distance[i] < distance[edge])) edge = i;
  }
  if (edge < 0) {
    edge = static_cast<int>(std::min_element(distance.begin(), distance.end()) -
                            distance.begin());
  }
  const LONG margin = std::max<LONG>(
      0,
      std::min<LONG>(
          gap, std::min(work.right - work.left, work.bottom - work.top) / 4));
  const LONG w = std::min<LONG>(width, work.right - work.left - 2 * margin);
  const LONG h = std::min<LONG>(height, work.bottom - work.top - 2 * margin);
  LONG x = icon.x - w / 2;
  LONG y = icon.y - h / 2;
  if (edge == kLeft) x = work.left + margin;
  if (edge == kRight) x = work.right - w - margin;
  if (edge == kTop) y = work.top + margin;
  if (edge == kBottom) y = work.bottom - h - margin;
  x = std::clamp(x, work.left + margin, work.right - w - margin);
  y = std::clamp(y, work.top + margin, work.bottom - h - margin);
  return {x, y, x + w, y + h};
}
#endif
