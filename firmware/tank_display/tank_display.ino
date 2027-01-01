// Touch display for the smart tank: WT32-SC01 (ESP32, 3.5 inch, 480 x 320).
// It talks to the tank over Wi-Fi with the same commands as the tank's web page.
// The tank works without it: schedules and safety checks stay on the main ESP32.
#include <WiFi.h>
#include <WiFiManager.h>
#include <ESPmDNS.h>
#include <HTTPClient.h>
#include <ArduinoJson.h>
#define LGFX_WT32_SC01
#include <LGFX_AUTODETECT.hpp>
#include "config.h"
#include "ui.h"

LGFX lcd;
TankUi ui;

// Shared between the screen (loop) and the network task. Take the lock before you use it.
SemaphoreHandle_t lock;
TankView view;
char lampColor[8] = "#FFFFFF";
uint32_t lastAnswerMs = 0;
// After a tap the button changes at once. Older answers from the tank must not change it back.
uint32_t holdUntil[BTN_COUNT] = {0};

struct Command { Button button; bool on; };
QueueHandle_t commands;
volatile int8_t feedResult = 0;   // 1 = the tank accepted it, -1 = no answer

struct Locked {
  Locked() { xSemaphoreTake(lock, portMAX_DELAY); }
  ~Locked() { xSemaphoreGive(lock); }
};

// ---------- network task ----------
String tankAddress;

bool findTank() {
  IPAddress ip;
  if (ip.fromString(TANK_HOST)) { tankAddress = TANK_HOST; return true; }
  ip = MDNS.queryHost(TANK_HOST, 2000);
  if (ip == IPAddress()) return false;
  tankAddress = ip.toString();
  return true;
}

bool post(const char *path, const String &body) {
  if (tankAddress.isEmpty()) return false;
  HTTPClient http;
  http.setConnectTimeout(2000);
  http.setTimeout(3000);
  if (!http.begin("http://" + tankAddress + path)) return false;
  http.addHeader("Content-Type", "application/x-www-form-urlencoded");
  int code = http.POST(body);
  http.end();
  return code == 200;
}

bool readStatus() {
  if (tankAddress.isEmpty()) return false;
  HTTPClient http;
  http.setConnectTimeout(2000);
  http.setTimeout(3000);
  if (!http.begin("http://" + tankAddress + "/status")) return false;
  JsonDocument doc;
  bool ok = http.GET() == 200 && !deserializeJson(doc, http.getString());
  http.end();
  JsonArray dev = doc["devices"];
  if (!ok || dev.size() < 7) return false;

  Locked l;
  uint32_t now = millis();
  auto put = [&](Button b, bool &value, bool answer) { if ((int32_t)(now - holdUntil[b]) >= 0) value = answer; };
  put(BTN_WATER, view.waterPump, dev[0]["state"].as<int>() > 0);
  put(BTN_AIR, view.airPump, dev[1]["state"].as<int>() > 0);
  put(BTN_LIGHT, view.light, dev[2]["state"].as<int>() > 0);
  const char *c = dev[5]["state"]["color"] | "#FFFFFF";
  bool black = !strcmp(c, "#000000");
  put(BTN_LAMP, view.lamp, dev[5]["state"]["brightness"].as<int>() > 0 && !black);
  if (strlen(c) == 7) strcpy(lampColor, black ? "#FFFFFF" : c);
  view.tempC = doc["tempC"].is<float>() ? doc["tempC"].as<float>() : NAN;
  view.tempAlert = doc["tempAlert"] | false;
  view.waterHigh = (doc["waterLevel"] | 0) == 1;
  strlcpy(view.clock, doc["deviceTime"] | "--:--", sizeof(view.clock));
  lastAnswerMs = now;
  return true;
}

void send(const Command &c) {
  if (c.button == BTN_FEED) {     // sent once only: a repeat could feed twice
    feedResult = post("/stepper", "dir=feed") ? 1 : -1;
    return;
  }
  bool ok;
  if (c.button == BTN_LAMP) {
    String color;
    { Locked l; color = String(lampColor + 1); }
    ok = post("/control", "id=5&color=%23" + color + "&brightness=" + (c.on ? "255" : "0"));
  } else {
    int id = c.button == BTN_WATER ? 0 : c.button == BTN_AIR ? 1 : 2;
    ok = post("/control", "id=" + String(id) + "&value=" + (c.on ? "255" : "0"));
  }
  if (!ok) { Locked l; holdUntil[c.button] = 0; }     // show the real state again
}

void networkTask(void *) {
  int misses = 0;
  uint32_t lastRead = 0;
  for (;;) {
    Command c;
    if (xQueueReceive(commands, &c, pdMS_TO_TICKS(200))) { send(c); lastRead = millis() - 2500; }
    bool wifi = WiFi.status() == WL_CONNECTED;
    { Locked l; view.wifi = wifi; }
    if (!wifi || millis() - lastRead < 3000) continue;
    if (tankAddress.isEmpty() || misses >= 3) { findTank(); misses = 0; }
    misses = readStatus() ? 0 : misses + 1;
    lastRead = millis();
  }
}

// ---------- screen ----------
void message(const char *a, const char *b, const char *c) {
  lcd.fillScreen(lcd.color888(0x10, 0x18, 0x1F));
  lcd.setTextColor(lcd.color888(0xF2, 0xF5, 0xF7));
  lcd.setTextDatum(lgfx::middle_center);
  lcd.setFont(&fonts::FreeSansBold18pt7b); lcd.drawString(a, 240, 110);
  lcd.setFont(&fonts::FreeSans12pt7b); lcd.drawString(b, 240, 170); lcd.drawString(c, 240, 205);
}

void setup() {
  Serial.begin(115200);
  lcd.init();
  lcd.setRotation(SCREEN_ROTATION);
  lcd.setBrightness(BRIGHTNESS);
  message("Connecting...", "", "");

  WiFi.mode(WIFI_STA);
  WiFiManager wm;
  wm.setAPCallback([](WiFiManager *) { message("Wi-Fi setup", "On your phone, join the Wi-Fi", "TankDisplay"); });
  wm.setConnectTimeout(20);
  wm.setConfigPortalTimeout(180);     // for example after a power cut, when the router starts slowly
  if (!wm.autoConnect("TankDisplay")) ESP.restart();
  WiFi.setAutoReconnect(true);
  MDNS.begin("tankdisplay");

  lock = xSemaphoreCreateMutex();
  commands = xQueueCreate(6, sizeof(Command));
  ui.begin(&lcd);
  xTaskCreatePinnedToCore(networkTask, "network", 8192, nullptr, 1, nullptr, 0);
}

void toggle(Button b) {
  bool on;
  {
    Locked l;
    bool &v = b == BTN_LIGHT ? view.light : b == BTN_LAMP ? view.lamp : b == BTN_WATER ? view.waterPump : view.airPump;
    if (b == BTN_WATER && view.waterHigh) return;     // the tank keeps this pump off
    v = on = !v;
    holdUntil[b] = millis() + (b == BTN_LAMP ? 12000 : 4000);     // the lamp fades for 10 seconds
  }
  Command c = {b, on};
  if (!xQueueSend(commands, &c, 0)) { Locked l; holdUntil[b] = 0; }
}

void loop() {
  static uint32_t touchedMs = millis(), pressMs = 0, fedMs = 0, sentMs = 0;
  static bool down = false, dim = false, ignore = false, hasFed = false, waiting = false, failed = false;
  static Button pressed = BTN_NONE;
  uint32_t now = millis();

  int32_t x, y;
  bool touch = lcd.getTouch(&x, &y);
  bool online;
  { Locked l; view.online = online = lastAnswerMs && now - lastAnswerMs < 15000 && view.wifi; }
  if (hasFed && now - fedMs >= FEED_LOCK_MINUTES * 60000UL) hasFed = false;
  uint8_t hold = 0;

  if (touch) {
    touchedMs = now;
    if (!down) {
      down = true; pressMs = now;
      ignore = dim;                   // the first touch only wakes the screen
      pressed = online && !ignore ? buttonAt(x, y) : BTN_NONE;
      if (dim) { dim = false; lcd.setBrightness(BRIGHTNESS); }
      if (pressed != BTN_NONE && pressed != BTN_FEED) toggle(pressed);
      if (pressed == BTN_FEED) failed = false;
    }
    if (pressed == BTN_FEED && buttonAt(x, y) != BTN_FEED) pressed = BTN_NONE;      // finger slid away
    if (pressed == BTN_FEED && !hasFed && online) {
      uint32_t held = now - pressMs;
      hold = held >= FEED_HOLD_MS ? 100 : held * 100 / FEED_HOLD_MS;
      if (held >= FEED_HOLD_MS) {
        Command c = {BTN_FEED, true};
        feedResult = 0;
        if (xQueueSend(commands, &c, 0)) { hasFed = waiting = true; fedMs = sentMs = now; }
        pressed = BTN_NONE;
      }
    }
  } else {
    down = false; pressed = BTN_NONE;
  }
  if (waiting && now - sentMs > 4000 && feedResult) {
    waiting = false;
    failed = feedResult < 0;          // the lock stays on: the tank may have fed the fish without answering
  }
  if (!dim && now - touchedMs > DIM_AFTER_SECONDS * 1000UL) { dim = true; lcd.setBrightness(BRIGHTNESS_DIM); }

  TankView v;
  { Locked l; v = view; }
  v.feedHold = hold;
  v.feedSent = waiting;
  v.feedFailed = failed;
  v.feedLockMin = hasFed ? FEED_LOCK_MINUTES - (now - fedMs) / 60000UL : 0;
  ui.draw(v);
  delay(15);
}
