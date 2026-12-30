// Remembers what the pumps and lights should be doing, so a power cut does not leave them off.

Preferences prefs;
struct SavedState {
  uint8_t wanted[PWM_DEVICE_COUNT];
  uint32_t changedAt[PWM_DEVICE_COUNT];
};
const unsigned long SAVE_DELAY_MS = 5000; // wait for a slider to settle, to spare the flash
volatile bool stateDirty = false;
volatile unsigned long stateChangedMs = 0;

// Notes when a device was last changed. Called for every change, by hand or by schedule.
void markChanged(int id) {
  time_t now = time(nullptr);
  changedAt[id] = clockIsValid(now) ? (uint32_t)now : CHANGED_BEFORE_CLOCK;
  if (id < PWM_DEVICE_COUNT) {
    stateChangedMs = millis();
    stateDirty = true;
  }
}

// Call once at start, before Wi-Fi.
void restoreDevices() {
  SavedState s;
  prefs.begin("tank", false);
  bool found = prefs.getBytesLength("state") == sizeof(s) && prefs.getBytes("state", &s, sizeof(s)) == sizeof(s);
  for (int id = 0; id < PWM_DEVICE_COUNT; id++) {
    // Nothing saved yet: pumps on, lights off. For fish, a running pump is the safe choice.
    deviceWanted[id] = found ? s.wanted[id] : (id <= 1 ? 255 : 0);
    if (id == DOSING_ID) deviceWanted[id] = 0; // never resume a dose
    changedAt[id] = found && s.changedAt[id] != CHANGED_BEFORE_CLOCK ? s.changedAt[id] : 0;
    writeDevice(id);
  }
  Serial.println(found ? "Pumps and lights restored" : "First start: pumps on");
}

void saveDevicesIfNeeded() {
  if (!stateDirty || millis() - stateChangedMs < SAVE_DELAY_MS) return;
  stateDirty = false;
  SavedState s;
  for (int id = 0; id < PWM_DEVICE_COUNT; id++) {
    s.wanted[id] = deviceWanted[id];
    s.changedAt[id] = changedAt[id];
  }
  prefs.putBytes("state", &s, sizeof(s));
}

// Runs once, when the clock is first right. Applies the newest pump or light schedule that
// fell due while the power was off. Feeding and plant dosing are never repeated or caught up.
void catchUpSchedules() {
  time_t now = time(nullptr);
  for (int id = 0; id < DEVICE_COUNT; id++) {
    if (id == DOSING_ID) continue;
    if (changedAt[id] == CHANGED_BEFORE_CLOCK) {
      markChanged(id); // set by hand while we waited for the clock: keep it
      continue;
    }
    const ScheduleEntry *newest = nullptr;
    time_t newestAt = 0;
    for (const auto &s : schedules) {
      bool fits = id < PWM_DEVICE_COUNT ? (s.type == "on" || s.type == "off" || s.type == "value") : s.type == "color";
      if (!s.enabled || s.deviceId != id || !fits) continue;
      time_t at = lastOccurrence(now, s.hour, s.minute);
      if (at >= newestAt) {
        newest = &s;
        newestAt = at;
      }
    }
    if (newest && newestAt > (time_t)changedAt[id]) {
      logMsg("Catching up: " + String(deviceNames[id]) + " -> " + newest->type);
      executeScheduleEntry(*newest);
    }
  }
}
