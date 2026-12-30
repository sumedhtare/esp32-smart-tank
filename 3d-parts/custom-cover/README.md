# Cover, back filter and auto feeder for your own tank size

Type in your tank's length, width and height. The design makes every part fit your tank **and** your printer. Long parts are split and latch together.

![Assembled](assembled.png)

> **Not test-printed yet.** Parts were checked on a computer for solid shape, printer size and clashes, with seven different tank and printer sizes. Print one `clip` and two filter pieces first, and test the fit.

## What is included

| Part | What it does |
|---|---|
| Lid | Closed light boxes for the RGB light, white LED and RGB lamp |
| Back box | Room for the auto feeder, dosing pump, relay board, ESP32, motor driver, 12 V to 5 V converter and a 12 V socket |
| Back filter | Five chambers in a row, like all-in-one tanks: sponge, carbon, ceramic rings, heater, water pump |
| Filter baskets | Lift out for cleaning |
| Auto feeder | A screw feeder that fits a 28BYJ-48 5 V stepper motor directly |
| Clip | One latch shape that joins every part |

![Back box](back-box.png)

## Make it for your tank

1. Install the free program [OpenSCAD](https://openscad.org) and open `smart_tank_cover.scad`.
2. In the **Customizer** panel, enter your tank size. Measure the **outside** of the glass, and the glass thickness.
3. Enter your printer's size.
4. Measure your dosing pump and boards, and enter their sizes too.
5. Set `part` to `assembly` to see the whole thing. The console shows a **print list** and the size of each clear sheet.
6. Choose a `part`, press **F6**, then **F7** to save it. Use `piece` and `level` for parts that are split.

Ready-made files for a 460 x 230 x 250 mm tank with 5 mm glass are in [stl-460x230x250](stl-460x230x250).

**Limits:** the water must be at least 28 mm below the top edge. Tanks need about 185 mm of height. On tanks shorter than 438 mm the boards do not fit in the back box, so print `electronics_box` and keep it next to the tank.

## Printing

- **PETG**, 0.2 mm layers, 3 or 4 walls. PLA can soften near strong lights.
- Print the filter from plain PETG without glitter or metal, and rinse the parts well before use.
- The files already lie the right way. Supports should not be needed.
- Print the clips flat, as they come, so they do not snap.

## How the filter works

![Filter cut open](filter-cutaway.png)

Water enters through narrow slots at the top right and goes down and up through the chambers. The pump at the left end sends it back to the tank. The whole filter stands **inside** the tank, so a leaking joint only drips into the tank.

| Chamber, from the right | Put in |
|---|---|
| 1 | Sponge or filter wool. Rinse it every week or two |
| 2 | Activated carbon in a bag |
| 3 | Ceramic rings. Rinse only in old tank water |
| 4 | Heater, if you need one |
| 5 | Water pump |

Every basket must sit flat on its shelf, or water flows around it. If the sponge is blocked or the water is low, the pump chamber can run dry, so check the level often.

## Assembly

![All parts](all-parts.png)

1. Click the upper filter pieces onto the lower ones. Slide the chambers together sideways, then push clips onto the top edges.
2. Lower the filter into the empty tank, against the back glass. Add the baskets, pump and hose. Tie a cord to each basket to lift it out.
3. Push the `locator` blocks into the holes under the back box. They keep it on the glass.
4. Join the back box pieces with clips.
5. Fix the 28BYJ-48 to the feeder with two M3 screws and nuts, 35 mm apart. Push the screw onto the motor shaft.
6. Fix the feeder over the food hole with two M3 screws. If food moves the wrong way, set `reverse_screw` to true and print the screw again.
7. Put the dosing pump through the right side wall, with its tubes outside.
8. Glue the lights into the lid boxes and the clear sheets over them with aquarium-safe silicone. Seal the cable holes too. Let it cure fully before adding fish.
9. Join the lid pieces with clips from below. The lid lifts off.

## Safety

- Keep the **12 V power adapter outside**, away from the tank and higher than the floor. Only 12 V may enter the back box. **Never put mains voltage in it.**
- Make a drip loop in every cable. Damp air can reach the boards, so coat them or check them often.
- A strong white LED gets hot. Fix it to an aluminium plate and check the temperature after an hour.
- End the dosing tube **above** the water. Below it, the bottle can siphon into the tank.
- Fish food swells when damp. Clean the feeder every week.
