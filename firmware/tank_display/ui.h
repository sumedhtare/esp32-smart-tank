// The screen: what it shows and where the buttons are. No Wi-Fi or hardware code in here.
#pragma once
#include <LovyanGFX.hpp>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

struct TankView {
  bool online = false;      // the tank answered in the last seconds
  bool wifi = false;
  float tempC = NAN;
  bool tempAlert = false;
  bool waterHigh = false;
  char clock[8] = "--:--";
  bool light = false, lamp = false, waterPump = false, airPump = false;
  uint8_t feedHold = 0;     // 0 to 100 %, while the finger is on Feed
  int feedLockMin = 0;      // minutes until the next feed is possible
  bool feedSent = false;    // shown for a moment after a feed
  bool feedFailed = false;
};

enum Button { BTN_NONE = -1, BTN_LIGHT, BTN_LAMP, BTN_FEED, BTN_WATER, BTN_AIR, BTN_COUNT };

struct Box { int x, y, w, h; };
// Top row: two info boxes. Below: light, lamp and a tall feed button, then the two pumps.
const Box TEMP_BOX = {8, 44, 228, 104}, WATER_BOX = {244, 44, 228, 104};
const Box BUTTONS[BTN_COUNT] = {{8, 156, 150, 74}, {166, 156, 150, 74}, {324, 156, 148, 156}, {8, 238, 150, 74}, {166, 238, 150, 74}};

inline Button buttonAt(int x, int y) {
  for (int i = 0; i < BTN_COUNT; i++) {
    const Box &b = BUTTONS[i];
    if (x >= b.x && x < b.x + b.w && y >= b.y && y < b.y + b.h) return (Button)i;
  }
  return BTN_NONE;
}

const uint32_t C_BG = 0x10181FU, C_CARD = 0x1E2A34U, C_TEXT = 0xF2F5F7U, C_MUTED = 0x9AA9B5U, C_ON = 0x1F9D8AU, C_WARN = 0xE5533DU, C_FEED = 0xE08A1EU;

// Every box is drawn in memory first and then copied, so nothing flickers.
class TankUi {
 public:
  void begin(lgfx::LovyanGFX *d) {
    lcd = d;
    lcd->fillScreen(lcd->color888(0x10, 0x18, 0x1F));
    forget();
  }
  void forget() { memset(last, 0, sizeof(last)); }

  void draw(const TankView &v) {
    char a[40], b[40];
    // top line
    snprintf(b, sizeof(b), "%s", v.online ? v.clock : v.wifi ? "Tank not found" : "No Wi-Fi");
    if (changed(0, b, v.online)) {
      lgfx::LGFX_Sprite s(lcd);
      if (open(s, 480, 38, C_BG)) {
        text(s, "Smart tank", 12, 19, &fonts::FreeSansBold12pt7b, C_TEXT, lgfx::middle_left);
        text(s, b, 468, 19, &fonts::FreeSansBold12pt7b, v.online ? C_TEXT : C_WARN, lgfx::middle_right);
        s.pushSprite(0, 2);
      }
    }
    bool ok = v.online;
    if (ok && !isnan(v.tempC)) snprintf(a, sizeof(a), "%.1f", v.tempC); else snprintf(a, sizeof(a), "--");
    bool hot = ok && v.tempAlert;
    if (changed(1, a, hot)) {
      lgfx::LGFX_Sprite s(lcd);
      if (card(s, TEMP_BOX, hot ? C_WARN : C_CARD)) {
        text(s, hot ? "Water is too warm" : "Water temperature", 14, 20, &fonts::FreeSans9pt7b, hot ? C_TEXT : C_MUTED, lgfx::middle_left);
        s.setFont(&fonts::FreeSansBold24pt7b);
        int w = s.textWidth(a);
        text(s, a, 14, 66, &fonts::FreeSansBold24pt7b, C_TEXT, lgfx::middle_left);
        s.drawCircle(14 + w + 14, 52, 4, rgb(s, C_TEXT)); s.drawCircle(14 + w + 14, 52, 5, rgb(s, C_TEXT));
        text(s, "C", 14 + w + 24, 62, &fonts::FreeSansBold18pt7b, C_TEXT, lgfx::middle_left);
        s.pushSprite(TEMP_BOX.x, TEMP_BOX.y);
      }
    }
    bool high = ok && v.waterHigh;
    snprintf(a, sizeof(a), "%s", !ok ? "--" : high ? "Too high" : "Normal");
    if (changed(2, a, high)) {
      lgfx::LGFX_Sprite s(lcd);
      if (card(s, WATER_BOX, high ? C_WARN : C_CARD)) {
        text(s, high ? "Water pump stopped" : "Water level", 14, 20, &fonts::FreeSans9pt7b, high ? C_TEXT : C_MUTED, lgfx::middle_left);
        text(s, a, 14, 66, &fonts::FreeSansBold18pt7b, C_TEXT, lgfx::middle_left);
        s.pushSprite(WATER_BOX.x, WATER_BOX.y);
      }
    }
    toggle(BTN_LIGHT, "White light", v.light, ok);
    toggle(BTN_LAMP, "Lamp", v.lamp, ok);
    toggle(BTN_WATER, "Water pump", v.waterPump, ok);
    toggle(BTN_AIR, "Air pump", v.airPump, ok);
    feed(v);
  }

 private:
  lgfx::LovyanGFX *lcd = nullptr;
  char last[3 + BTN_COUNT][48];

  static uint32_t rgb(lgfx::LGFXBase &g, uint32_t c) { return g.color888(c >> 16, c >> 8 & 255, c & 255); }
  // true when this box looks different from what is on the screen
  bool changed(int i, const char *s, int state) {
    char k[48];
    snprintf(k, sizeof(k), "%d|%s", state + 1, s);
    if (!strcmp(k, last[i])) return false;
    strcpy(last[i], k);
    return true;
  }
  bool open(lgfx::LGFX_Sprite &s, int w, int h, uint32_t bg) {
    s.setColorDepth(16);
    if (!s.createSprite(w, h)) { forget(); return false; }      // no memory now: try again next time
    s.fillScreen(rgb(s, bg));
    return true;
  }
  bool card(lgfx::LGFX_Sprite &s, const Box &b, uint32_t c) {
    if (!open(s, b.w, b.h, C_BG)) return false;
    s.fillRoundRect(0, 0, b.w, b.h, 12, rgb(s, c));
    return true;
  }
  void text(lgfx::LGFX_Sprite &s, const char *t, int x, int y, const lgfx::IFont *f, uint32_t c, lgfx::textdatum_t d) {
    s.setFont(f); s.setTextColor(rgb(s, c)); s.setTextDatum(d); s.drawString(t, x, y);
  }
  void toggle(Button i, const char *name, bool on, bool ok) {
    const char *st = !ok ? "--" : on ? "On" : "Off";
    if (!changed(3 + i, st, on)) return;
    const Box &b = BUTTONS[i];
    lgfx::LGFX_Sprite s(lcd);
    if (!card(s, b, ok && on ? C_ON : C_CARD)) return;
    text(s, name, b.w / 2, 24, &fonts::FreeSansBold9pt7b, ok ? C_TEXT : C_MUTED, lgfx::middle_center);
    text(s, st, b.w / 2, 51, &fonts::FreeSans12pt7b, ok && on ? C_TEXT : C_MUTED, lgfx::middle_center);
    s.pushSprite(b.x, b.y);
  }
  void feed(const TankView &v) {
    char k[40];
    bool ok = v.online && !v.feedLockMin;
    snprintf(k, sizeof(k), "%d %d %d %d", v.feedHold, v.feedLockMin, v.feedSent, v.feedFailed);
    if (!changed(3 + BTN_FEED, k, ok)) return;
    const Box &b = BUTTONS[BTN_FEED];
    lgfx::LGFX_Sprite s(lcd);
    if (!card(s, b, ok ? C_FEED : C_CARD)) return;
    if (v.feedHold) {                                           // fills up from below while you hold it
      int h = b.h * v.feedHold / 100;
      s.setClipRect(0, b.h - h, b.w, h);
      s.fillRoundRect(0, 0, b.w, b.h, 12, rgb(s, C_ON));
      s.clearClipRect();
    }
    text(s, "Feed", b.w / 2, 56, &fonts::FreeSansBold18pt7b, ok || v.feedSent ? C_TEXT : C_MUTED, lgfx::middle_center);
    char t[24];
    if (v.feedFailed) snprintf(t, sizeof(t), "Check feeder");
    else if (v.feedSent) snprintf(t, sizeof(t), "Feeding...");
    else if (v.feedLockMin) snprintf(t, sizeof(t), "Wait %d min", v.feedLockMin);
    else snprintf(t, sizeof(t), v.online ? "Hold 1 second" : "--");
    text(s, t, b.w / 2, 104, &fonts::FreeSans9pt7b, ok || v.feedSent ? C_TEXT : C_MUTED, lgfx::middle_center);
    s.pushSprite(b.x, b.y);
  }
};
