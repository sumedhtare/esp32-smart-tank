// Settings you may want to change.
#pragma once

// Your time zone. List: https://github.com/nayarsystems/posix_tz_db/blob/master/zones.csv
#define TIME_ZONE "IST-5:30"   // India. UK: "GMT0BST,M3.5.0/1,M10.5.0"

// true: the air pump also stops when the water is too high.
// Keep false unless your air pump can push water out of the tank.
#define AIR_PUMP_STOPS_ON_HIGH_WATER false

// Pumps restart after the water level has been normal for this long (ms).
#define WATER_CLEAR_MS 30000UL

// The plant dosing pump always stops after this many seconds, even if an "off" schedule is
// missed. This prevents an overdose. Set it a little longer than your longest dose.
#define DOSING_MAX_SECONDS 300

// Password for wireless (OTA) updates. Put it in a file called secrets.h next to this one:
//   #define OTA_PASSWORD "your password"
// Without it, wireless updates stay off and you update over USB.
#if __has_include("secrets.h")
#include "secrets.h"
#endif
