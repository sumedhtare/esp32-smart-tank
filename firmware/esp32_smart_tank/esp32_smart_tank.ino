#include <WiFi.h>
#include <AsyncTCP.h>
#include <ESPAsyncWebServer.h>
#include <ESPAsyncWiFiManager.h>
#include <LittleFS.h>
#include <ArduinoJson.h>
#include <AccelStepper.h>
#include <ESPmDNS.h>
#include <time.h>
#include <ArduinoOTA.h>
#include <Adafruit_NeoPixel.h>
#include <OneWire.h>
#include <DallasTemperature.h>
#include <Preferences.h>
#include "config.h"
#include "tank_logic.h"

// === HARDWARE PINS (ESP32 GPIO numbers) ===
// ESP32 has no D1..D8/A0 labels like the NodeMCU; use raw GPIOs.
// Avoid strapping pins (0,2,12,15), flash pins (6-11) and input-only pins (34-39) for outputs.
#define PUMP1_PIN 19
#define PUMP2_PIN 17
#define LED1_PIN  5
#define LED2_PIN  16
#define WATER_LEVEL_PIN 34   // input-only ADC pin, fine for a level sensor
#define STEPPER_PIN1 15
#define STEPPER_PIN2 2
#define STEPPER_PIN3 4
#define STEPPER_PIN4 18
#define LED_PIN 23  // NeoPixel 1 data pin
#define NEO2_PIN 22 // NeoPixel 2 data pin
#define ONE_WIRE_PIN 21 // DS18B20 data line (needs a 4.7k pull-up to 3.3V)

#define NUMPIXELS 16
#define NUMPIXELS2 30
Adafruit_NeoPixel neoPixel(NUMPIXELS, LED_PIN, NEO_GRB + NEO_KHZ800);
Adafruit_NeoPixel neoPixel2(NUMPIXELS2, NEO2_PIN, NEO_GRB + NEO_KHZ800);

// NeoPixel strips as independent devices. Device id 5 -> strip 0, id 6 -> strip 1.
const uint8_t NEO_STRIP_COUNT = 2;
Adafruit_NeoPixel* neoStrips[NEO_STRIP_COUNT] = { &neoPixel, &neoPixel2 };
uint32_t lastNeoColor[NEO_STRIP_COUNT] = { 0xFF0000, 0xFF0000 }; // default red

// DS18B20 temperature sensor (OneWire)
OneWire oneWire(ONE_WIRE_PIN);
DallasTemperature tempSensor(&oneWire);
float currentTempC = NAN;             // last good reading; NaN until first read

// === CONFIG ===
const char* MDNS_NAME = "smarttank";
const char* NTP_POOL = "pool.ntp.org";
const char* SCHEDULE_FILE = "/schedules.json";
const char* STEPPER_FILE = "/stepper.json";

const int DEVICE_COUNT = 7; // 0: pump1, 1: pump2, 2: white LED, 3: plant dosing pump, 4: stepper, 5: lamp (NeoPixel), 6: RGB light (NeoPixel2)
const int PWM_MAX = 1023;

// device names for UI/status
const char* deviceNames[DEVICE_COUNT] = { "Water pump", "Air pump", "White LED", "Plant dosing pump", "Auto feeder", "Lamp", "RGB light" };
int devicePins[DEVICE_COUNT] = { PUMP1_PIN, PUMP2_PIN, LED1_PIN, LED2_PIN, -1, -1, -1 };

// runtime state
int deviceStates[DEVICE_COUNT]; // what the output does now: 0..PWM_MAX for PWM
const int PWM_DEVICE_COUNT = 4;  // devices 0..3
const int DOSING_ID = 3;         // never switched on by a restart: an extra dose can harm fish
unsigned long dosingStartedMs = 0;
int deviceWanted[PWM_DEVICE_COUNT]; // what was asked for, 0..255; kept while high water stops a pump
const uint32_t CHANGED_BEFORE_CLOCK = 0xFFFFFFFF;
uint32_t changedAt[DEVICE_COUNT]; // time of the last change, 0 = unknown
bool waterLevelHigh = false;
WaterGuard waterGuard;
volatile bool networkReady = false;

// Stepper
// AccelStepper fixes the drive mode at construction, so keep one instance per
// mode on the same pins and point `stepper` at the active one.
// Full step: FEEDER_STEPS_PER_TURN (most torque). Half step: twice as many (smoother).
// Pin order matches this board's wiring to the ULN2003. A wrong order still
// spins the motor, but weakly and in one direction whatever the commanded
// direction (the textbook IN1,IN3,IN2,IN4 order did exactly that here).
AccelStepper stepperFull(AccelStepper::FULL4WIRE, STEPPER_PIN1, STEPPER_PIN2, STEPPER_PIN3, STEPPER_PIN4);
AccelStepper stepperHalf(AccelStepper::HALF4WIRE, STEPPER_PIN1, STEPPER_PIN2, STEPPER_PIN3, STEPPER_PIN4);
AccelStepper *stepper = &stepperFull;
// AccelStepper isn't thread-safe, so web/schedule requests are handed to
// stepperTask through these instead of touching `stepper` directly.
portMUX_TYPE stepperMux = portMUX_INITIALIZER_UNLOCKED;
long stepperPendingMove = 0;
bool stepperHasPendingMove = false;
bool stepperPendingStop = false;
long stepperPendingReturn = 0; // move to run once stepperPendingMove finishes (nudge)
const int STEPPER_CW = FEEDER_DIRECTION; // sign of a clockwise move, see config.h
// Nudge: turn this many degrees clockwise, then back. Set from the dashboard.
float stepperNudgeDeg = 10;
// Speed (steps/s) and acceleration (steps/s^2), tunable from the dashboard.
float stepperMaxSpeed = 300;
float stepperAccel = 200;
bool stepperHalfStep = false;
bool stepperHasPendingTuning = false;

// Web / networking
AsyncWebServer server(80);
AsyncWebSocket ws("/ws");

DNSServer dns;

// schedule structure
struct ScheduleEntry {
  uint8_t deviceId;   // which device
  uint8_t hour;       // 0..23
  uint8_t minute;     // 0..59
  String type;        // "on","off","value","color","stepper"
  String data;        // for "value" or "stepper" it's numeric string; for "color" it's "RRGGBB"
  uint8_t brightness; // used for color (0..255)
  bool enabled;
};
String scheduleBody;

std::vector<ScheduleEntry> schedules;

// timing
unsigned long lastWaterCheck = 0;
const unsigned long WATER_CHECK_INTERVAL = 2000; // ms
unsigned long lastScheduleApply = 0;
const unsigned long SCHEDULE_CHECK_INTERVAL_MS = 1000; // check every second, trigger once per minute

// DS18B20 non-blocking read timing
unsigned long lastTempRequest = 0;
bool tempConversionPending = false;
const unsigned long TEMP_INTERVAL_MS = 5000; // read every 5s
const unsigned long TEMP_CONVERSION_MS = 750; // 12-bit conversion time
const float TEMP_ALERT_C = 32.0; // high-temperature alert threshold (°C)
bool tempAlertActive = false;

// Queue a relative move for stepperTask (non-blocking, callable from any task).
void stepperMove(long steps) {
  portENTER_CRITICAL(&stepperMux);
  stepperPendingMove = STEPPER_CW * steps;
  stepperPendingReturn = 0;
  stepperHasPendingMove = true;
  portEXIT_CRITICAL(&stepperMux);
}

// Queue a nudge: stepperNudgeDeg clockwise, then back anti-clockwise.
void stepperNudge() {
  long steps = STEPPER_CW * lroundf(stepperNudgeDeg * stepperStepsPerRev() / 360.0f);
  portENTER_CRITICAL(&stepperMux);
  stepperPendingMove = steps;
  stepperPendingReturn = -steps;
  stepperHasPendingMove = true;
  portEXIT_CRITICAL(&stepperMux);
}

// Returns true if the nudge angle changed.
bool stepperSetNudgeDeg(float deg) {
  deg = constrain(deg, 1, 360);
  bool changed = deg != stepperNudgeDeg;
  stepperNudgeDeg = deg;
  return changed;
}

// Queue new speed/acceleration for stepperTask; applies to the current move too.
// A step-mode change waits until the motor is idle. Returns true if anything changed.
bool stepperSetTuning(float maxSpeed, float accel, bool halfStep) {
  maxSpeed = constrain(maxSpeed, 1, 2000);
  accel = constrain(accel, 1, 5000);
  portENTER_CRITICAL(&stepperMux);
  bool changed = halfStep != stepperHalfStep || maxSpeed != stepperMaxSpeed || accel != stepperAccel;
  stepperHalfStep = halfStep;
  stepperMaxSpeed = maxSpeed;
  stepperAccel = accel;
  stepperHasPendingTuning = true;
  portEXIT_CRITICAL(&stepperMux);
  return changed;
}

// Steps for one 360° turn in the current step mode.
long stepperStepsPerRev() {
  return stepperHalfStep ? 2L * FEEDER_STEPS_PER_TURN : FEEDER_STEPS_PER_TURN;
}

// Persist mode/speed/accel so scheduled feeds use them after a reboot.
void stepperSaveConfig() {
  File f = LittleFS.open(STEPPER_FILE, "w");
  if (!f) {
    logMsg("Failed to open stepper config for write");
    return;
  }
  StaticJsonDocument<128> doc;
  doc["mode"] = stepperHalfStep ? "half" : "full";
  doc["speed"] = stepperMaxSpeed;
  doc["accel"] = stepperAccel;
  doc["nudge"] = stepperNudgeDeg;
  serializeJson(doc, f);
  f.close();
  logMsg("Stepper config saved");
}

void stepperLoadConfig() {
  File f = LittleFS.open(STEPPER_FILE, "r");
  if (!f) return; // keep defaults
  StaticJsonDocument<128> doc;
  DeserializationError err = deserializeJson(doc, f);
  f.close();
  if (err) return;
  stepperSetTuning(doc["speed"] | stepperMaxSpeed, doc["accel"] | stepperAccel,
                   String(doc["mode"] | "full") == "half");
  stepperSetNudgeDeg(doc["nudge"] | stepperNudgeDeg);
}

// Queue a decelerating stop for stepperTask.
void stepperStop() {
  portENTER_CRITICAL(&stepperMux);
  stepperHasPendingMove = false;
  stepperPendingReturn = 0;
  stepperPendingStop = true;
  portEXIT_CRITICAL(&stepperMux);
}

// Drives the stepper on core 0, away from loop() (NeoPixel show(), DS18B20
// reads), whose stalls made steps late and uneven so the motor ran slow and
// skipped. Coils are energized only while moving so the motor doesn't stay hot.
void stepperTask(void *) {
  bool outputsOn = false;
  long returnMove = 0; // second leg of a nudge, run when the first finishes
  // Nudges run at constant speed (no ramps) so the reversal has no pause
  bool constantSpeed = false;
  unsigned long lastYield = millis();
  for (;;) {
    portENTER_CRITICAL(&stepperMux);
    bool hasMove = stepperHasPendingMove;
    long move = stepperPendingMove;
    long ret = stepperPendingReturn;
    bool stop = stepperPendingStop;
    bool hasTuning = stepperHasPendingTuning;
    float maxSpeed = stepperMaxSpeed;
    float accel = stepperAccel;
    bool halfStep = stepperHalfStep;
    stepperHasPendingMove = stepperPendingStop = stepperHasPendingTuning = false;
    portEXIT_CRITICAL(&stepperMux);

    AccelStepper *wanted = halfStep ? &stepperHalf : &stepperFull;
    if (wanted != stepper && stepper->distanceToGo() == 0 && returnMove == 0) {
      // Carry the position over, rescaled to the new mode's steps/rev
      long pos = stepper->currentPosition();
      wanted->setCurrentPosition(halfStep ? pos * 2 : pos / 2);
      stepper = wanted;
      hasTuning = true;
    }
    if (hasTuning) {
      stepper->setMaxSpeed(maxSpeed);
      stepper->setAcceleration(accel);
      if (constantSpeed) stepper->setSpeed(stepper->distanceToGo() < 0 ? -maxSpeed : maxSpeed);
    }
    if (stop) {
      returnMove = 0;
      if (constantSpeed) stepper->moveTo(stepper->currentPosition()); // no ramp to stop
      else stepper->stop();
    }
    if (hasMove) {
      returnMove = ret;
      constantSpeed = ret != 0;
      if (!outputsOn) {
        stepper->enableOutputs();
        outputsOn = true;
      }
      stepper->move(move);
      // move() recomputes the ramp speed, so set the constant speed after it
      if (constantSpeed) stepper->setSpeed(move < 0 ? -maxSpeed : maxSpeed);
    } else if (returnMove != 0 && stepper->distanceToGo() == 0) {
      // Reverse straight away at full speed; coils still on from the first leg
      stepper->move(returnMove);
      stepper->setSpeed(returnMove < 0 ? -maxSpeed : maxSpeed);
      returnMove = 0;
    }

    if (stepper->distanceToGo() != 0) {
      if (constantSpeed) stepper->runSpeedToPosition();
      else stepper->run();
      // Busy-run for accurate step timing, but give IDLE0 a tick every 100ms
      // so the task watchdog stays fed.
      if (millis() - lastYield >= 100) {
        vTaskDelay(1);
        lastYield = millis();
      }
    } else {
      if (constantSpeed) {
        // runSpeedToPosition() leaves AccelStepper's ramp state (_n/_cn) stale,
        // which made the next Feed crawl; setCurrentPosition() resets it.
        stepper->setCurrentPosition(stepper->currentPosition());
        constantSpeed = false;
      }
      if (outputsOn) {
        stepper->disableOutputs();
        outputsOn = false;
      }
      vTaskDelay(pdMS_TO_TICKS(5));
      lastYield = millis();
    }
  }
}

// Drive a PWM device from a 0..255 value. At max (255) we write the LEDC
// full-scale duty (PWM_MAX + 1 = 2^10), which the hardware holds constant-HIGH
// (true 100%); 1023 alone is only ~99.9% and won't fully open a marginal load.
void setDeviceLevel(int id, int value) {
  if (id < 0 || id >= PWM_DEVICE_COUNT) return;
  if (id == DOSING_ID && deviceWanted[id] == 0 && value > 0) dosingStartedMs = millis();
  deviceWanted[id] = constrain(value, 0, 255);
  markChanged(id);
  writeDevice(id);
}

bool stoppedByWater(int id) {
  return waterGuard.blocked && (id == 0 || (id == 1 && AIR_PUMP_STOPS_ON_HIGH_WATER));
}

// Put the wanted value on the pin, or 0 while high water stops this pump.
void writeDevice(int id) {
  int value = stoppedByWater(id) ? 0 : deviceWanted[id];
#if USE_RELAYS
  bool on = value > 0;
  deviceStates[id] = on ? PWM_MAX : 0;
  digitalWrite(devicePins[id], on != RELAY_ACTIVE_LOW ? HIGH : LOW);
#else
  deviceStates[id] = map(value, 0, 255, 0, PWM_MAX);
  ledcWrite(devicePins[id], value >= 255 ? (PWM_MAX + 1) : deviceStates[id]);
#endif
}

// Stops the dosing pump when it has run for too long.
void checkDosingLimit() {
  if (deviceWanted[DOSING_ID] > 0 && millis() - dosingStartedMs >= DOSING_MAX_SECONDS * 1000UL) {
    setDeviceLevel(DOSING_ID, 0);
    logMsg("Dosing pump stopped: time limit reached");
  }
}

void checkWaterLevel() {
  bool wasBlocked = waterGuard.blocked;
  waterLevelHigh = (digitalRead(WATER_LEVEL_PIN) == HIGH);
  waterGuard.update(waterLevelHigh, millis(), WATER_CLEAR_MS);
  if (waterGuard.blocked != wasBlocked) {
    logMsg(waterGuard.blocked ? "Water level HIGH: pump stopped" : "Water level normal: pump back to its setting");
  }
  // Written on every check, so a command sent at the same moment cannot leave the pump running
  if (waterGuard.blocked || wasBlocked) {
    writeDevice(0);
    writeDevice(1);
  }
}

// Connects to Wi-Fi, then starts everything that needs it.
void networkTask(void *) {
  // WiFi manager (captive portal). It borrows `server` for the portal and
  // resets it when done, so our routes must be registered AFTER this returns.
  {
    AsyncWiFiManager wifiManager(&server, &dns);
    wifiManager.autoConnect("SmartTankESP32");
  }
  if (WiFi.status() == WL_CONNECTED) {
    Serial.printf("WiFi connected: %s\n", WiFi.localIP().toString().c_str());
  } else {
    Serial.println("WiFi connect FAILED");
  }

  // Start the web server (after WiFiManager has released the shared server).
  setupRoutes();
  ws.onEvent([](AsyncWebSocket * server, AsyncWebSocketClient * client, AwsEventType type, void * arg, uint8_t *data, size_t len){
        // handle if needed
    });
  server.addHandler(&ws);
  server.begin();
  Serial.println("HTTP server started");

  // Wireless updates, only with a password (see config.h)
#ifdef OTA_PASSWORD
  ArduinoOTA.setPassword(OTA_PASSWORD);
  ArduinoOTA.onStart([]() { Serial.println("OTA start"); });
  ArduinoOTA.onEnd([]() { Serial.println("\nOTA end"); });
  ArduinoOTA.onProgress([](unsigned int progress, unsigned int total) { Serial.printf("OTA: %u%%\r", (progress * 100) / total); });
  ArduinoOTA.onError([](ota_error_t e) { Serial.printf("OTA Error: %u\n", e); });
  ArduinoOTA.begin();
#endif

  // NTP
  setupNTP();

  // mDNS
  if (MDNS.begin(MDNS_NAME)) {
    Serial.printf("mDNS responder started: http://%s.local/\n", MDNS_NAME);
  } else {
    Serial.println("mDNS failed");
  }
  networkReady = true;
  vTaskDelete(NULL);
}

void setup() {
  Serial.begin(115200);
  setenv("TZ", TIME_ZONE, 1);
  tzset();
  Serial.println();
  Serial.println("SmartTank starting (clean build)...");

  // LittleFS init. Pass true = format-on-fail: an unformatted partition gets
  // set up once (otherwise the mount fails every boot and saved schedules never
  // persist — they only live in RAM and vanish on power loss).
  if (!LittleFS.begin(true)) {
    Serial.println("LittleFS.mount() failed");
  } else {
    Serial.println("LittleFS mounted");
  }

  // NeoPixel init
  neoPixel.begin();
  neoPixel.show(); // all off
  neoPixel2.begin();
  neoPixel2.show(); // all off

  // DS18B20 temperature sensor. Needs an external 4.7k pull-up from the data
  // line to 3.3V (the ESP32 internal pull-up is too weak for reliable OneWire).
  tempSensor.begin();
  tempSensor.setWaitForConversion(false); // don't block the loop ~750ms
  tempSensor.requestTemperatures();        // kick off the first conversion
  lastTempRequest = millis();
  tempConversionPending = true;
  Serial.printf("DS18B20 sensors found: %d\n", tempSensor.getDeviceCount());

  // The four outputs start in the "off" state
  for (int i = 0; i < DEVICE_COUNT; i++) {
    deviceStates[i] = 0;
    if (devicePins[i] < 0) continue;
#if USE_RELAYS
    digitalWrite(devicePins[i], RELAY_ACTIVE_LOW ? HIGH : LOW); // before pinMode, so a relay never clicks on
    pinMode(devicePins[i], OUTPUT);
#else
    // ESP32 core 3.x PWM: 5 kHz, 10-bit -> duty 0..1023 = PWM_MAX
    pinMode(devicePins[i], OUTPUT);
    ledcAttach(devicePins[i], 5000, 10);
    ledcWrite(devicePins[i], 0);
#endif
  }
  pinMode(WATER_LEVEL_PIN, INPUT);
  checkWaterLevel(); // before the pumps start
  restoreDevices();

  // Stepper (28BYJ-48 on a ULN2003 at 5V). stepperTask applies the saved mode.
  stepperLoadConfig();
  stepper->setMaxSpeed(stepperMaxSpeed);
  stepper->setAcceleration(stepperAccel);
  stepperFull.disableOutputs(); // start with coils off (both share the pins)
  stepperHalf.disableOutputs();
  xTaskCreatePinnedToCore(stepperTask, "stepper", 4096, NULL, 1, NULL, 0);

  // Load schedules
  loadSchedulesFromFS();

  // Wi-Fi runs in its own task: pumps, the water check and schedules never wait for it.
  xTaskCreatePinnedToCore(networkTask, "network", 8192, NULL, 1, NULL, 1);
}


unsigned long checkTickMs = 0;
int lastMinuteSeen = -1;

void loop() {
  if (networkReady) ArduinoOTA.handle();
  updateNeoPixelFade();

  unsigned long nowMs = millis();

  // Water level check (throttled)
  if (nowMs - lastWaterCheck >= WATER_CHECK_INTERVAL) {
    lastWaterCheck = nowMs;
    checkWaterLevel();
  }
  checkDosingLimit();
  saveDevicesIfNeeded();

  // Schedule checking: run every second, trigger on minute change
  if (nowMs - lastScheduleApply >= SCHEDULE_CHECK_INTERVAL_MS) {
    lastScheduleApply = nowMs;
    int nowMin = minuteOfDayNow(); // -1 until the clock is set
    if (nowMin >= 0 && lastMinuteSeen < 0) {
      // First correct time since the start. Skip this minute's list, or a restart could feed twice.
      lastMinuteSeen = nowMin;
      catchUpSchedules();
    } else if (nowMin != lastMinuteSeen) {
      lastMinuteSeen = nowMin;
      // iterate schedules and trigger those matching current minute
      for (const auto &s: schedules) {
        if (!s.enabled) continue;
        if (s.hour == (nowMin / 60) && s.minute == (nowMin % 60)) {
          logMsg("Triggering schedule ID=" + String(s.deviceId) +
                       " type=" + s.type +
                       " value=" + s.data);
          executeScheduleEntry(s);
        }
      }
    }
  }

  // DS18B20 temperature: request, then read 750ms later (non-blocking)
  if (!tempConversionPending && nowMs - lastTempRequest >= TEMP_INTERVAL_MS) {
    tempSensor.requestTemperatures();
    lastTempRequest = nowMs;
    tempConversionPending = true;
  } else if (tempConversionPending && nowMs - lastTempRequest >= TEMP_CONVERSION_MS) {
    float t = tempSensor.getTempCByIndex(0);
    if (t != DEVICE_DISCONNECTED_C) currentTempC = t;
    tempConversionPending = false;

    // High-temperature alert: log only on the rising/falling edge (no spam)
    bool over = !isnan(currentTempC) && currentTempC >= TEMP_ALERT_C;
    if (over && !tempAlertActive) {
      logMsg("⚠️ Temperature HIGH: " + String(currentTempC, 1) + "C");
    } else if (!over && tempAlertActive) {
      logMsg("Temperature back to normal: " + String(currentTempC, 1) + "C");
    }
    tempAlertActive = over;
  }

  // yield
  yield();
}
