# Home Assistant integration

The tank shows up in Home Assistant through its existing HTTP API (`/status`,
`/control`, `/stepper`, `/thunder`); no firmware change or MQTT broker is needed.

## Install

1. Copy `smart_tank.yaml` to `/config/packages/` on the HA host.
2. Enable packages in `configuration.yaml`, if not already:
   ```yaml
   homeassistant:
     packages: !include_dir_named packages
   ```
3. Check the configuration and restart HA (Developer tools → YAML → Check configuration).
   A plain reload is not enough the first time: the `rest` integration has to load at startup.
4. Optional: create a dashboard from `dashboard.yaml`.

The package reaches the tank at `smarttank.local` (mDNS), so a changing DHCP address
does not break it. If mDNS does not resolve on your network, replace `smarttank.local`
with the tank's IP everywhere in the file.

## Entities

| Entity | What |
|--------|------|
| `sensor.tank_water_temperature` | DS18B20 reading, °C (polled every 10 s) |
| `binary_sensor.tank_water_level_high` | level sensor; while on, the firmware stops the water pump, which returns 30 s after the level is normal |
| `binary_sensor.tank_temperature_alert` | on at ≥ 32 °C (`TEMP_ALERT_C`) |
| `switch.tank_water_pump`, `switch.tank_air_pump` | on = full PWM, off = 0 |
| `light.tank_white_led` | white LED; only on or off when relays are used |
| `switch.tank_plant_dosing_pump` | plant dosing pump; the firmware stops it after `DOSING_MAX_SECONDS` |
| `light.tank_lamp`, `light.tank_rgb_light` | NeoPixel strips, colour + brightness |
| `button.tank_feed_one_turn` | one full turn of the feeder: one dose |
| `button.tank_feed_nudge` | the dashboard's Nudge (saved angle/speed) |
| `button.tank_feeder_stop` | stop the auto feeder |
| `button.tank_thunder` | lightning effect on the lamp strip |
| `sensor.smart_tank` | device clock; raw `/status` JSON in its attributes |

Schedules stay on the tank and are edited in its own web UI.

## Behaviour to know about

* NeoPixel changes fade over 10 s in the firmware, so HA shows in-between
  brightness values for a moment after a change.
* "Off" for a NeoPixel strip sends brightness 0 and keeps the colour, so turning it
  back on restores the same colour (white if the stored colour was black).
