# Smart fish tank with an ESP32

Feeds the fish and the plants, runs the pumps and lights on a schedule, watches the water, and makes a thunderstorm. It has its own web page and also works with Home Assistant.

**Videos on YouTube:**

- **[How to build it: full 3D printed assembly](https://youtu.be/89fsoJ1rMwM)**
- [What the tank can do](https://youtu.be/CBBBJj5jfxM) (it shows an earlier cover and feeder)

> **Status:** this firmware version compiles and passes a computer simulation, but has not run on a real tank yet. Watch your tank closely on the first day.

## What it does

- Light for the whole day:

  | Time | Light |
  |---|---|
  | Early morning and evening | RGB light, soft colours |
  | Afternoon | Strong white LED, for plant growth |
  | Night | RGB lamp |

- Water pump and air pump
- Peristaltic dosing pump for plant food
- Automatic feeder with a small stepper motor: one full turn is one dose, and a small nudge shakes the food
- Daily schedules stored on the board
- Water temperature, with a warning at 32 °C
- Stops the water pump when the water is too high
- Lightning effect
- Optional touch display in the lid
- Web page at `http://smarttank.local`, and a Home Assistant package

## Safety

- **Water and mains power can kill.** Use low-voltage pumps and lights with a safe, enclosed power supply. Keep all electronics away from water and splashes, and make a drip loop in every cable.
- Do not leave fish depending only on this board. Check the tank every day.
- The web page has no password. Use it only on your home network, and do not open it to the internet.
- Too much plant food can harm fish. Measure how much your dosing pump gives in one minute before you use it, and set `DOSING_MAX_SECONDS` in `config.h` to suit.
- Sudden flashes can frighten fish. Use the lightning effect rarely.

## Parts

- ESP32 development board
- 28BYJ-48 stepper motor (5 V) with a ULN2003 driver board
- DS18B20 waterproof temperature sensor and a 4.7 kΩ resistor
- Water level sensor with a 3.3 V output that goes **high** when the water is too high
- Peristaltic dosing pump
- White LED light, strong enough for your plants
- Two WS2812B LED strips: 16 LEDs (lamp) and 30 LEDs (RGB light)
- 4-channel relay board, with 3.3 V compatible inputs, for the two pumps, the white LED and the dosing pump
- External 12 V power adapter, strong enough for everything together
- 12 V to 5 V converter for the ESP32, relay board, motor and LED strips
- 12 V pumps and white LED
- Optional: WT32-SC01 touch display, 3.5 inch, 480 x 320 (not the "Plus" version)

## Wiring

| ESP32 pin | Goes to |
|---|---|
| 19 | Relay IN1: water pump |
| 17 | Relay IN2: air pump |
| 5 | Relay IN3: white LED |
| 16 | Relay IN4: plant dosing pump |
| 34 | Water level sensor |
| 21 | DS18B20 data, with 4.7 kΩ to 3.3 V |
| 23 | LED strip 1 data (16 LEDs, "Lamp") |
| 22 | LED strip 2 data (30 LEDs, "RGB light") |
| 15, 2, 4, 18 | ULN2003 IN1, IN2, IN3, IN4 |

Each relay switches the 12 V wire (COM and NO) of one device. **If your air pump is a 5 V USB pump, connect COM of its relay to the 5 V converter instead.** 12 V would destroy it.

**Check the relay board before you connect the pumps.** Many boards switch on when the pin is LOW. After the first start, only the relays for the water pump and air pump should be on. If it is the other way round, set `RELAY_ACTIVE_LOW` to `true` in `config.h`. A wrong setting can empty the plant food into the tank.

With relays, the white LED is only on or off. For dimming, use MOSFET drivers and set `USE_RELAYS` to `false`.

All grounds must be connected together. If the feeder motor is weak or turns only one way, the four motor wires are in the wrong order. If it turns well but the wrong way, change `FEEDER_DIRECTION` in `config.h`.

## Install the firmware

1. Install the [Arduino IDE](https://www.arduino.cc/en/software) and the **esp32** boards package by Espressif (tested with 3.3.8).
2. Install these libraries from the Library Manager:

   | Library | Tested version |
   |---|---|
   | AccelStepper | 1.64 |
   | Adafruit NeoPixel | 1.15.5 |
   | ArduinoJson | 7.4.3 |
   | Async TCP (ESP32Async) | 3.4.10 |
   | DallasTemperature | 4.0.6 |
   | ESP Async WebServer (ESP32Async) | 3.11.0 |
   | ESP Async WiFi Manager | 0.31 |
   | OneWire | 2.3.8 |

3. Open `firmware/esp32_smart_tank/esp32_smart_tank.ino`.
4. In `config.h`, set your **time zone** (it is set to India) and check the **relay settings**.
5. Choose **ESP32 Dev Module** and upload over USB.
6. On your phone, join the Wi-Fi network **SmartTankESP32** and enter your home Wi-Fi details.
7. Open `http://smarttank.local`.

**Wireless updates** are off until you set a password. Create `secrets.h` next to `config.h` with this line, then upload once over USB:

```cpp
#define OTA_PASSWORD "your password"
```

## Touch display (optional)

![Touch display](firmware/tank_display/screen.png)

The [WT32-SC01](firmware/tank_display/) shows the temperature, water level and time, and has buttons for the lights, the pumps and feeding. It has its own ESP32 and talks to the tank over Wi-Fi. See [its guide](firmware/tank_display/README.md).

## How it behaves

| Situation | What happens |
|---|---|
| Very first start | Both pumps turn on, lights stay off |
| Power comes back | The water pump, air pump and white LED return to their last setting at once, without waiting for Wi-Fi |
| A light, water pump or air pump schedule was missed | It is applied when the clock is set from the internet |
| A feeding or plant dose was missed | It is skipped, never doubled |
| Dosing pump left on | It stops after 5 minutes (`DOSING_MAX_SECONDS`) |
| No Wi-Fi after a restart | Pumps and the water check work. Schedules wait until the clock is set |
| Wi-Fi drops while running | Everything continues, including schedules |
| Water too high | The water pump stops. It returns after 30 seconds of normal level. The air pump keeps running |

To make the air pump stop too, change `AIR_PUMP_STOPS_ON_HIGH_WATER` in `config.h`. A setting changed less than 5 seconds before a power cut may be lost.

## Home Assistant

See [home-assistant/README.md](home-assistant/README.md).

## 3D printed cover for any tank size

**[Flat cover, back filter and auto feeder](3d-parts/custom-cover/)**: a flat lid on a hinge with all electronics and a touch display inside, air slots on three sides, one sloped light near the hinge that keeps light off the front glass, a storage box with locks, a filter with lift-out cassettes, a feeder with a dose dial, a bottom plate, and optional parts: a cooling fan, a cassette for plant food, pots for plants in the back panel and a small protein skimmer. It can also be used [with salt water](3d-parts/custom-cover/README.md#using-salt-water). Enter your tank's size and it fits every part to your tank and printer.

![Custom cover](3d-parts/custom-cover/assembled.png)

## Parts from my own tank

These fit only my tank. Sizes are in millimetres.

![Printed parts](3d-parts/preview.png)

| File | Size |
|---|---|
| [lid-back-left.stl](3d-parts/lid-back-left.stl) | 230 x 75 x 50 |
| [lid-back-right.stl](3d-parts/lid-back-right.stl) | 230 x 75 x 50 |
| [lid-front-left.stl](3d-parts/lid-front-left.stl) | 230 x 155 x 50 |
| [lid-front-right.stl](3d-parts/lid-front-right.stl) | 230 x 155 x 50 |
| [lid-led-slide.stl](3d-parts/lid-led-slide.stl) | 100 x 68 x 3 |
| [lid-light-support.stl](3d-parts/lid-light-support.stl) | 70 x 5 x 14 |
| [lid-light.stl](3d-parts/lid-light.stl) | 180 x 100 x 15 |
| [lid-support.stl](3d-parts/lid-support.stl) | 220 x 12 x 10 |
| [light-cover.stl](3d-parts/light-cover.stl) | 185 x 94.9 x 17 |
| [overflow-clip.stl](3d-parts/overflow-clip.stl) | 100 x 11 x 9 |
| [overflow-grid.stl](3d-parts/overflow-grid.stl) | 84 x 76 x 8 |
| [pump-box-v2-back.stl](3d-parts/pump-box-v2-back.stl) | 87 x 35 x 130 |
| [pump-box-v2-front.stl](3d-parts/pump-box-v2-front.stl) | 87 x 35 x 131.5 |
| [pump-box.stl](3d-parts/pump-box.stl) | 87 x 35 x 150 |
| [pump-buffer.stl](3d-parts/pump-buffer.stl) | 85 x 4 x 6 |
| [pump-connector.stl](3d-parts/pump-connector.stl) | 85 x 35 x 15 |
| [pump-holder.stl](3d-parts/pump-holder.stl) | 87 x 35 x 103 |
| [pump-nozzle.stl](3d-parts/pump-nozzle.stl) | 54 x 8 x 15 |
| [pump-outlet.stl](3d-parts/pump-outlet.stl) | 87 x 35 x 79.5 |
| [pump-support.stl](3d-parts/pump-support.stl) | 90.1 x 30 x 4 |

## License

Firmware: [MIT](LICENSE-FIRMWARE.txt). Printed parts: [CERN-OHL-P-2.0](LICENSE-HARDWARE.txt).
