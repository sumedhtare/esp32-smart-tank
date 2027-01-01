// Settings for the touch display (WT32-SC01, 3.5 inch, 480 x 320).
#pragma once

// Name of the tank on your network. It is http://smarttank.local, so the name is "smarttank".
// If the display cannot find the tank, put the tank's IP address here, for example "192.168.1.50".
#define TANK_HOST "smarttank"

// Brightness from 0 to 255, while you use it and after DIM_AFTER_SECONDS without a touch.
#define BRIGHTNESS 200
#define BRIGHTNESS_DIM 25
#define DIM_AFTER_SECONDS 60

// Hold the Feed button this long (ms), so nobody feeds the fish by accident.
#define FEED_HOLD_MS 1000
// After a feed, the button is locked for this many minutes.
#define FEED_LOCK_MINUTES 10

// 1 or 3: turn the picture by half a turn if it is upside down in your lid.
#define SCREEN_ROTATION 1
