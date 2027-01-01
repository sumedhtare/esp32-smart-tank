# Touch display for the tank

![Screen](screen.png)

For the **WT32-SC01**: ESP32, 3.5 inch, 480 x 320, capacitive touch. The "Plus" version is a different board and does not work with this program.

> The program compiles, and the screen was tested on a computer. It has not run on a real display yet.

The tank does not need the display. Schedules and safety checks stay on the main ESP32.

## What it does

- Shows water temperature, water level and time. Boxes turn red when the water is too warm or too high.
- Buttons for the white light, lamp, water pump and air pump.
- **Feed:** hold for 1 second for one full turn. Then the button is locked for 10 minutes, so nobody feeds twice. The lock is only on this display and ends if it restarts.
- After a minute the screen gets dark. The first touch only wakes it.

There is no button for the plant dosing pump, because an extra dose can harm the fish.

## Install

1. Install the main tank program first, and connect it to your Wi-Fi.
2. In the Arduino IDE, install these libraries: **LovyanGFX** by lovyan03 (tested with 1.3.3), **WiFiManager** by tzapu (tested with 2.0.17) and **ArduinoJson**.
3. Open `tank_display.ino`. Choose the board **ESP32 Wrover Module**, and in the Tools menu set **Partition Scheme** to **Huge APP**.
4. Connect the display with a USB-C cable and upload.
5. On your phone, join the Wi-Fi network **TankDisplay** and enter your home Wi-Fi details. Use the same network as the tank.

If it shows **Tank not found**, put the tank's IP address into `TANK_HOST` in `config.h`. If the picture is upside down, change `SCREEN_ROTATION` to `3`.

## Power

Use **5 V** from the 12 V to 5 V converter, through a USB-C cable or the 5 V and GND pins. Allow at least 1 A for the display. **Never connect 12 V to it.**
