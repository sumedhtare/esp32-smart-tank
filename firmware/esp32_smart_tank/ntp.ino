// Internet time. The sync runs in the background and keeps retrying.
void setupNTP() {
  configTzTime(TIME_ZONE, NTP_POOL);
}

// Minute of the day, or -1 while the clock is not set yet.
int minuteOfDayNow() {
  time_t now = time(nullptr);
  if (!clockIsValid(now)) return -1;
  struct tm t;
  localtime_r(&now, &t);
  return t.tm_hour * 60 + t.tm_min;
}
