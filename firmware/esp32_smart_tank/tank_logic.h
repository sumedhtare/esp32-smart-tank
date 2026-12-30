// Small decisions kept apart from the hardware code, so they can be tested on a computer.
#pragma once
#include <stdint.h>
#include <time.h>

// Before the first internet time sync the clock starts in 1970; schedules must not run on that.
inline bool clockIsValid(time_t t) { return t > 1700000000; }

// When did a daily schedule last fall due? Today if that time has passed, otherwise yesterday.
inline time_t lastOccurrence(time_t now, int hour, int minute) {
  struct tm t;
  localtime_r(&now, &t);
  int ago = (t.tm_hour * 60 + t.tm_min) - (hour * 60 + minute);
  if (ago < 0) ago += 24 * 60;
  return now - t.tm_sec - (time_t)ago * 60;
}

// Blocks the pumps as soon as the water is high, and releases them only after it
// has been normal for clearMs without a break, so they do not switch on and off.
struct WaterGuard {
  bool blocked = false;
  uint32_t lastHighMs = 0;
  void update(bool high, uint32_t nowMs, uint32_t clearMs) {
    if (high) {
      blocked = true;
      lastHighMs = nowMs;
    } else if (blocked && nowMs - lastHighMs >= clearMs) {
      blocked = false;
    }
  }
};
