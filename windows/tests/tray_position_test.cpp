// Compile with the Windows SDK and /DNOMINMAX, no Flutter runtime needed.
#include "../runner/tray_position.h"

#include <cassert>

int main() {
  for (int x : {-1920, 0, 1920}) {
    RECT screen{x, -200, x + 1920, 880};
    auto check = [&](RECT work, POINT point, int edge, int gap) {
      for (int size : {300, 600, 2600}) {
        RECT box = TrayPosition(screen, work, point, size, size, gap);
        assert(box.left >= work.left + gap && box.top >= work.top + gap);
        assert(box.right <= work.right - gap &&
               box.bottom <= work.bottom - gap);
        assert(box.left < box.right && box.top < box.bottom);
        if (edge == 0) assert(box.left == work.left + gap);
        if (edge == 1) assert(box.top == work.top + gap);
        if (edge == 2) assert(box.right == work.right - gap);
        if (edge == 3) assert(box.bottom == work.bottom - gap);
      }
    };
    check({x + 48, -200, x + 1920, 880}, {x + 24, 410}, 0, 10);
    check({x, -152, x + 1920, 880}, {x + 1160, -170}, 1, 15);
    check({x, -200, x + 1872, 880}, {x + 1890, 320}, 2, 20);
    check({x, -200, x + 1920, 832}, {x + 1170, 860}, 3, 10);
    check(screen, {x + 1919, 400}, 2, 20);
    check(screen, {x + 960, 879}, 3, 10);
    check({x, -200, x + 1920, 832}, {x + 1740, 624}, 3, 15);
  }
}
