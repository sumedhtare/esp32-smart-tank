// Settings you may want to change.
#pragma once

// Your time zone. List: https://github.com/nayarsystems/posix_tz_db/blob/master/zones.csv
#define TIME_ZONE "IST-5:30"   // India. UK: "GMT0BST,M3.5.0/1,M10.5.0"

// How the four outputs are switched (water pump, air pump, white LED, plant dosing pump).
//   true:  a 4-channel relay board. On or off only, no dimming.
//   false: MOSFET drivers. The white LED can be dimmed.
#define USE_RELAYS true

// Many relay boards switch ON when the pin is LOW. Set this to true for those boards.
// Test with nothing connected to the relays: every relay must be off right after the start,
// except the two pumps.
#define RELAY_ACTIVE_LOW false

// true: the air pump also stops when the water is too high.
// Keep false unless your air pump can push water out of the tank.
#define AIR_PUMP_STOPS_ON_HIGH_WATER false

// Pumps restart after the water level has been normal for this long (ms).
#define WATER_CLEAR_MS 30000UL

// The plant dosing pump always stops after this many seconds, even if an "off" schedule is
// missed. This prevents an overdose. Set it a little longer than your longest dose.
#define DOSING_MAX_SECONDS 300

// Feeder motor (28BYJ-48): steps for one full turn. Most need 2038, some need 2048.
// If the food tube stops a little further each day, try the other number.
#define FEEDER_STEPS_PER_TURN 2038
// Seen from the cap end, the food tube must turn clockwise, or no food comes out.
// If it turns the other way, change 1 to -1.
#define FEEDER_DIRECTION 1

// Password for wireless (OTA) updates. Put it in a file called secrets.h next to this one:
//   #define OTA_PASSWORD "your password"
// Without it, wireless updates stay off and you update over USB.
#if __has_include("secrets.h")
#include "secrets.h"
#endif
