# Flat cover, back filter and auto feeder for your own tank size

Type in your tank's length, width and height. The design makes every part fit your tank **and** your printer. Long parts are split and latch together.

![Closed](assembled.png)

> **Not printed or tested with water yet.** Parts were checked on a computer for solid shape, printer size and clashes, with several tank and printer sizes. Print the feeder, one `clip` and two filter parts first, and test the fit.

## What is included

| Part | What it does |
|---|---|
| Flat lid | 40 mm thick, with a hinge at the back. Holds the lights, feeder, dosing pump and all boards inside |
| Back frame and panel | Stands on the glass and holds the hinge. Lift off the panel to reach the filter |
| Back filter | Five compartments in a row: sponge, blocks, blocks, heater, water pump. Each is printed in 2 parts that click together |
| Cassettes | Lift out by their handles. The grille snaps off to change the blocks |
| Pump cassette | Pump and sponge in one box, with a hose connector and a wide spout |
| Water level lever | Slides up and down at the water inlet and sets the water level in the tank |
| Bottom inlet | Small inlet near the gravel. The slider closes it |
| Auto feeder | A clear food tube turned by a 28BYJ-48 stepper motor, with a dose dial and a flap against ants |

![Lid open](lid-open.png)

## Make it for your tank

1. Install the free program [OpenSCAD](https://openscad.org) and open `smart_tank_cover.scad`.
2. In the **Customizer** panel, enter your tank size. Measure the **outside** of the glass, and the glass thickness.
3. Enter your printer's size.
4. Measure these and enter their sizes: water pump, **inside** diameter of its hose, dosing pump, and all boards.
5. Set `part` to `assembly` to see the whole thing. The console shows a **print list**, the length of the hinge rod and the size of each clear sheet. It also warns you if something does not fit.
6. Choose a `part`, press **F6**, then **F7** to save it. Use `piece` and `level` for parts that are split.

Ready-made files for a 460 x 230 x 250 mm tank with 5 mm glass are in [stl-460x230x250](stl-460x230x250). They fit a water pump of up to 46 x 38 x 44 mm and a hose with a 12 mm inside diameter. `print-3` in a file name means print it 3 times.

**Limits:** the water must be at least 28 mm below the top edge. Tanks need about 185 mm of height. On tanks shorter than 438 mm the boards do not fit in the lid, so keep them in a dry box next to the tank.

## You also need

- A 3 mm rod for the hinge
- 3 mm clear acrylic sheets for under the lights
- M3 screws, and two M3 nuts for the feeder motor
- About 11 mm of 1 mm wire, stainless steel if possible, for the feeder flap
- Silicone hose for the water pump, and aquarium-safe silicone

## Printing

- **PETG**, 0.2 mm layers, 3 or 4 walls. PLA can soften near strong lights. Print `feeder-tube-clear` in clear PETG.
- Print the filter from plain PETG without glitter or metal, and rinse the parts well before use.
- The files already lie the right way. Supports are only needed under the handle bar of `pump-cassette-head`.
- Print `feeder-outlet-flap` with a brim. It is very small.
- After printing `pump-cassette-head`, cut away the three thin supports under the hose connector and smooth that side.

## How the filter works

![Back filter](back-filter.png)

Water flows over the lever at the right, then down and up through the compartments. The pump at the left sends it back to the tank through the wide spout, just above the water. The whole filter stands **inside** the tank, so a leaking joint only drips into the tank.

| Compartment, from the right | Put in |
|---|---|
| 1 | Sponge or filter wool. Rinse it every week or two |
| 2 and 3 | Filter blocks, ceramic rings or activated carbon. Rinse blocks and rings only in old tank water |
| 4 | Heater, if you need one |
| 5 | Pump cassette |

- **Lever:** higher for more water in the tank, lower for less.
- **Bottom inlet:** takes in dirt near the gravel. If the lever stops controlling the water level, close the slider a little. Set `low_inlet` higher if your gravel is deeper than about 45 mm.
- If the sponge is blocked or the water is low, the pump can run dry, so check the level often.

### Pump cassette

![Pump cassette with the cover off](pump-cassette.png)

The hose slides over the ribbed connector. The spout is pushed in from the tank side and clicks in. **Do not glue it.**

To take the pump out: unplug it, open the lid, **pull out the spout first**, take off the back panel, then lift the cassette. The spout cannot pass the back frame, so lifting with the spout in can break it.

## How the feeder works

![Feeder](feeder.png)

The motor turns the whole food tube. **One full turn is one dose.** Spiral fins push the food to a small measuring chamber, which empties through a hole when the hole faces down. At rest the hole faces up and the flap is closed.

![Dose dial and flap](feeder-tube.png)

- **Dose dial:** screw it in until it stops, then turn it back until your number is at the notch. A pen tip fits the small holes. In a simulation with 1.5 mm pellets, 1 gave about 65 pellets, 3 about 105 and 5 about 120. **Count the pellets from 10 turns before you use it with fish.**
- For more food, use more turns in the schedule. Always use **whole turns**, so the hole ends facing up.
- Use small pellets or granules. For pellets of 2 mm or more, start at 3. Big flakes may jam.
- **Direction:** seen from the cap end, the tube must turn **clockwise**. If not, set `FEEDER_DIRECTION` to `-1` in `config.h`. Check this **before** you fit the flap, because turning the wrong way can break it.
- If the hole stops a little further each day, change `FEEDER_STEPS_PER_TURN` to `2048`.
- **Nudge** only shakes the food. Keep it at 40° or less.
- **Refill:** slide the tube left, lift it out and pull off the cap. Wipe the flap too, because food dust can hold it open.

## Assembly

1. Click the upper filter parts onto the lower ones. Slide the compartments together sideways, then push clips onto the top edges.
2. Slide the lever and the bottom inlet slider into their rails. Lower the filter into the empty tank, against the back glass.
3. Join the back frame pieces with the keys and put the frame on the glass.
4. Fill the cassettes and lower them in. Lower the pump cassette, then push in the spout.
5. Join the lid pieces with clips.
6. Fix the 28BYJ-48 to the feeder tray with two M3 screws and nuts, 35 mm apart, and push the drive onto its shaft. Screw the tray over the food hole.
7. Screw the dosing pump to its wall and fit the boards, with all wires away from the food hole.
8. Glue the clear sheets under the lights with aquarium-safe silicone, and seal the cable holes. Let it cure fully before adding fish.
9. Screw the bottom plates to the lid. Hold the lid on the frame and push the 3 mm rod through the hinge.
10. Check the feeder direction, then fit the flap with the 1 mm wire and put the food tube in, with its hole near the top and turned slightly to the front.

## Safety

- Keep the **12 V power adapter outside**, away from the tank and higher than the floor. Only 12 V may enter the lid. **Never put mains voltage in it.**
- Unplug everything before you put your hands in the water.
- Make a drip loop in every cable. Damp air can reach the boards, so coat them or check them often.
- A strong white LED gets hot. Fix it to an aluminium plate and check the temperature after an hour.
- End the dosing tube **above** the water. Below it, the bottle can siphon into the tank.
- Fish food swells when damp. Clean the feeder every week.
