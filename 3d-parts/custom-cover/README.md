# Flat cover, back filter and auto feeder for your own tank size

Type in your tank's length, width and height. The design makes every part fit your tank **and** your printer. Long parts are split and latch together.

**[Watch the assembly video on YouTube](https://youtu.be/89fsoJ1rMwM)**: it shows how all the parts go together, step by step.

![Closed](assembled.png)

> **Not printed or tested with water yet.** Parts were checked on a computer for solid shape, printer size and clashes, with several tank and printer sizes. Print the feeder, one `clip` and two filter parts first, and test the fit.

## What is included

| Part | What it does |
|---|---|
| Flat lid | 40 mm thick, with a hinge at the back. Its edge hangs 15 mm over the outside of the glass and hides an uneven top. Holds the light, feeder, dosing pump and all boards inside. Slots at the front, left and right let warm, damp air out |
| Bottom plate | A tray under the tank with a 15 mm rim, in the same style as the lid. A foam mat goes in it |
| Sloped light | Only in the middle lid piece, near the hinge. It shines away from the front glass |
| Storage box | In the left lid piece, in front of the feeder. Holds about 210 ml of extra food or small things. Two locks keep its lid shut when you open the big lid |
| Fan place | In the right lid piece, for an **optional** 60 mm 12 V fan that cools the water |
| Touch display | A [WT32-SC01](../../firmware/tank_display/) 3.5 inch screen in the top of the lid, held by four `display-clip` |
| Back frame and panel | Stands on the glass and holds the hinge. Lift off the panel to reach the filter. Slots in its back wall let damp air out |
| Back filter | Five compartments in a row: sponge, blocks, blocks, heater, water pump. Each is printed in 2 parts that click together |
| Cassettes | Lift out by their handles. The grille slides up and out, so the blocks are easy to wash or change |
| Pump cassette | Pump and sponge in one box, with a hose connector and a wide spout |
| Water level lever | Slides up and down at the water inlet and sets the water level in the tank |
| Bottom inlet | Small inlet near the gravel. The slider closes it |
| Plant food cassette, **optional** | Takes the place of the middle filter cassette. The dosing pump takes the plant food straight from it |
| Protein skimmer, **optional** | For salt water only. Stands beside the heater and runs on the air pump |
| Plant pots, **optional** | Back panels with 5 pots. The roots hang in the filter water. For fresh water only |
| Air pump tray, **optional** | Holds a small round USB air pump under the back panel |
| Auto feeder | A clear food tube turned by a 28BYJ-48 stepper motor, with a dose dial and a flap against ants |

![Inside the lid](lid-inside.png)

## Light, storage and fan

![Sloped light, cut open](sloped-light.png)

**Light.** Algae grow where light falls on the glass. The light sits near the hinge, far from the front glass, and `light-holder` turns it 15° to the back. A thin wall between the LEDs gives extra shade. In a simple computer simulation, about 80% less direct light reached the front glass than with flat lights at the front. This slows algae down, but does not stop them: light hours and plant food matter too.

- Fix the white LED and the LED strips to an aluminium plate of 111 x 42 x 2 mm, facing down. Leave the line in the middle free for the thin wall. The plate also carries the heat away.
- There is now one light in place of three, and the two ends of the tank are darker. Put plants that need a lot of light in the middle. Check that your LED strips fit on the plate: about 6 LEDs fit in one row with 60 LEDs per metre, and 15 with 144 per metre.
- To change the slope or the thin walls, use `light_tilt` and `light_fins`. A steeper light falls more on the filter and less on the plants.
- The relay board and the ESP32 are now in front of the light, under the display. Parts on them may be up to about 20 mm high.

**Storage box.** It drops in from above and clicks under the lid top. Its lid has two locks. Push each `storage-lock-knob` in from above and the `storage-lock-arm` on from below, and join them with an M3 x 8 screw, so that they turn a little stiffly. Turn them with a coin: **slot towards the edge = locked**, slot along the edge = open. Lock both before you open the big lid. Keep fish food in a closed bag with a small bag of drying gel, because the air near a tank is damp.

**Optional fan.** A 60 x 60 mm fan, up to 25 mm thick, blows room air onto the water. Some water evaporates, and that cools it, usually by a few degrees and less in humid weather. Top up with fresh, chlorine-free water.

- Put the fan on the bottom plate inside its four walls, **blowing down**, and screw it from below.
- Use a **12 V** fan. All four relays are already in use, so give the fan its own switch or a small 12 V thermostat.
- Without a fan, screw `fan-hole-cover` over the hole, or damp air comes out through the lid.
- For another fan, change `fan_size`, `fan_holes` and `fan_thick`.

## Edge over the glass, and bottom plate

![Bottom plate](bottom-plate.png)

The lid and the back frame reach over the glass on all sides, with 1 mm of play. They rest on the highest points of the glass, and the edge hides the rest. If your glass is not straight, or silicone sticks out at the corners, raise `skirt_gap`. `skirt` sets how far the edge hangs down. Lift the lid by the small handle at the front.

The bottom plate is 467 x 237 mm outside, so check that it fits on your stand.

1. Lay the six pieces on a **flat, strong, level** table and press the keys in from above. The keys only line the pieces up. The table carries the tank.
2. Lay a 3 mm foam mat of 460 x 230 mm in it, so the glass does not stand on hard plastic.
3. Set the **empty** tank on it. Never lift or move the tank by the plate, and never move a full tank.

Water can collect in the plate. If it is wet, look for a leak. To print no plate, set `bottom_plate` to `false`.

## Make it for your tank

1. Install the free program [OpenSCAD](https://openscad.org) and open `smart_tank_cover.scad`.
2. In the **Customizer** panel, enter your tank size. Measure the **outside** of the glass, and the glass thickness.
3. Enter your printer's size.
4. Measure these and enter their sizes: water pump, **inside** diameter of its hose, dosing pump, and all boards.
   For the display, check `display_board`: the distance from the front of the glass to the back of its circuit board.
5. Set `part` to `assembly` to see the whole thing. The console shows a **print list**, the length of the hinge rod and the size of each clear sheet and LED plate. It also warns you if something does not fit.
6. Choose a `part`, press **F6**, then **F7** to save it. Use `piece` and `level` for parts that are split.

Ready-made files for a 460 x 230 x 250 mm tank with 5 mm glass are in [stl-460x230x250](stl-460x230x250). They fit a water pump of up to 46 x 38 x 44 mm and a hose with a 12 mm inside diameter. `print-3` in a file name means print it 3 times. The optional parts are in their own folder.

**Limits:** the water must be at least 28 mm below the top edge. Tanks need about 185 mm of height. On tanks shorter than 438 mm the boards do not fit in the lid, so keep them in a dry box next to the tank. The display, storage box and fan do not fit there either, and the lights stay on both sides.

## You also need

- A 3 mm rod for the hinge
- A 3 mm clear acrylic sheet of about 111 x 43 mm for under the light, and a 2 mm aluminium plate of 111 x 42 mm for the LEDs
- A 3 mm foam mat of 460 x 230 mm for the bottom plate
- Two M3 x 8 screws for the storage locks
- Optional: a 60 mm, 12 V fan with four screws
- M3 screws, and two M3 nuts for the feeder motor
- About 11 mm of 1 mm wire, stainless steel if possible, for the feeder flap
- Silicone hose for the water pump, and aquarium-safe silicone
- For the display: four short M3 screws (8 mm)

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

### Wash or change the filter blocks

![Filter cassette](filter-cassette.png)

1. Unplug the pumps and the heater, take off the back panel and lift the cassette out by its handle.
2. Hold the cassette and pull the grille up by its tab. A small click holds it, then it slides out of its grooves.
3. Take the blocks out of the back. Rinse them in old tank water, not under the tap.
4. Put the blocks back, slide the grille down until it clicks, and lower the cassette in.

The openings are about 3.5 mm narrower on each side than the outside of the cassette, so cut hard blocks to fit. If the grille is too tight, clean the grooves with a knife or raise `sg` in the design file by 0.1.

### Optional: plant food cassette

![Plant food cassette](plant-food-cassette.png)

It replaces the **middle** of the three filter cassettes, so you have a little less room for filter blocks. The box holds about 150 ml. The four parts are in [optional-plant-food-cassette](stl-460x230x250/optional-plant-food-cassette). To see it in the design, set `food_cassette` to `true`.

1. Print `food-box` standing up, with 5 walls.
2. **Make sure it is watertight.** It stands in the tank water, and a leak would give the fish a big overdose. Coat the inside with aquarium-safe silicone or epoxy and let it cure. Then fill it with coloured water and leave it in a bowl for 24 hours.
3. **Fill the lower part with gravel** (about 300 g) and slide the grille down until it clicks. The gravel keeps the cassette down. Without it, the cassette floats up when the box gets empty.
4. Press the lid on, lift the box over the low edge and slide it in from the back.
5. Push a thin silicone tube (5 mm outside, or less) through the left hole, seen from the front, down to the bottom of the box. Lead it through the 8 mm holes in the back frame and the lid to the **inlet** of the dosing pump. Leave a loop of about 6 cm at the hinge, so the lid can open.
6. Refill through the other hole with a syringe, or lift the cassette out.

Use liquid plant food without solid bits. Rinse the box and tube every month. After a refill or a new tube, run the pump until the tube is full, with its end in a cup, **not in the tank**.

### Optional: protein skimmer for salt water

![Protein skimmer](protein-skimmer.png)

Fine air bubbles carry waste up the column. The foam climbs through the neck and falls into the cup, which you empty. **It does not work in fresh water**, because the bubbles do not make a stable foam there.

It stands in compartment 4, on the side of the pump. A heater up to 34 mm thick, with its holder, fits beside it. The five parts are in [optional-protein-skimmer](stl-460x230x250/optional-protein-skimmer). To see it in the design, set `skimmer` to `true`. Small tanks have no room for it, and the console tells you so.

You also need a **wooden air stone** (limewood, up to about 35 x 35 x 30 mm), 4 mm air hose, a **check valve**, an air valve, and two pieces of 1.75 mm PETG filament, 44 mm long.

1. Print the cup, neck and lid from clear PETG. Print the cup with 4 walls and test it with water.
2. Push the two body parts together. A thin line of aquarium-safe silicone makes the joint tight.
3. Put the air stone in from below. Lead its hose out through a slot at the bottom. Push the two filament pins through the small holes above the stone, so it cannot float up.
4. Lower the body into the compartment, with the slots in its side towards the heater. Lead the hose up beside it and out through the hole in the back panel.
5. Push the neck into the collar, put the cup over the neck and press the lid on. The cup rests on the collar.
6. Put the check valve in the hose **outside the tank, above the water**. Without it, water can run back into the air pump when the power goes off.
7. Start with little air. A new skimmer often needs a few days before it makes foam. Slide the neck **up** for drier, darker foam, or **down** for wetter foam.

Keep the water level steady, because the foam depends on it. Empty the cup and clean the neck once or twice a week, and check the cup every day at first. Replace the air stone when the bubbles get bigger, often after 4 to 8 weeks. Leave the air pump on day and night, so do not give it a schedule.

This is a small skimmer. It helps with light stocking, but it does not replace water changes.

### Optional: tray for a small USB air pump

![Air pump tray](air-pump-tray.png)

For a round pump of 70 x 30 mm. The tray hangs in the arches of the back frame, above the third filter cassette from the right and about 3 cm above the water. No screws are needed. Print [air-pump-tray](stl-460x230x250/optional-air-pump-tray), and change `air_pump` in the design file if your pump has another size. Hoses and cables that stick out need room too: there are about 5 mm free at each end of the pump, and a 10 mm wide slot in each end wall.

1. Put a thin strip of soft foam under the pump, so it does not buzz.
2. Lower the tray in, and lead the hose and cable through the slots in its ends.
3. Fit a check valve in the air hose, above the water.
4. Lift the tray out first when you want to clean the cassette below it.

**Power: a USB pump needs 5 V, not 12 V.** Connect COM of relay IN2 to the 5 V converter, and NO to the plus wire of the pump (usually red). The minus wire goes to ground. Check that the converter can supply the extra current. Unplug the tank before you wire it.

The pump must start by itself when it gets power. Many pumps with a battery or a button do not. The air above the water is damp, which can shorten its life, so for **salt water** keep the pump outside the tank.

### Pump cassette

![Pump cassette with the cover off](pump-cassette.png)

The hose slides over the ribbed connector. The spout is pushed in from the tank side and clicks in. **Do not glue it.**

To take the pump out:

1. Unplug it and open the lid.
2. **Pull out the spout.** It cannot pass the back frame, so lifting the pump with the spout in can break it.
3. **Close the lid again.** The open lid leans back over the filter and blocks the pump.
4. Take off the back panel and lift the cassette straight up.
5. Pull the cover up by its tab to reach the pump and the sponge.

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

Start with the bottom plate, and set the empty tank on it.

1. Click the upper filter parts onto the lower ones. Slide the compartments together sideways, then push clips onto the top edges.
2. Slide the small bottom inlet slider in from the top first, then the lever above it. Lower the filter into the empty tank, against the back glass.
3. Slide the back frame pieces together, push the keys in from below, and put the frame on the glass.
4. Fill the cassettes and lower them in. Lower the pump cassette, then push in the spout.
5. Join the lid pieces with clips. Put the display into the middle piece from below, glass first, and screw on the four `display-clip`. Tighten them only a little, or the glass can crack. A thin line of silicone around the glass keeps splashes out.
6. Fix the 28BYJ-48 to the feeder tray with two M3 screws and nuts, 35 mm apart, and push the drive onto its shaft. Screw the tray over the food hole.
7. Push the dosing pump into its wall from the right side and screw it on. Fit the boards, with all wires away from the food hole.
8. Glue the clear sheet into the light box with aquarium-safe silicone, and seal the cable holes. Let it cure fully before adding fish. Put the light holder on it, with its low side to the front, and fix it with two M3 screws from the sides. Screw the LED plate on top. Fit the fan or `fan-hole-cover`.
9. Screw the bottom plates to the lid. Lower the lid straight down onto the frame and the glass, and push the 3 mm rod through the hinge. The seam between lid and frame is only about 0.6 mm, so remove strings and blobs from the hinge first, and open the lid slowly the first time. Push the storage box in from above, close its lid and turn both locks.
10. Check the feeder direction, then fit the flap with the 1 mm wire and put the food tube in, with its hole near the top and turned slightly to the front.

### Optional: plants in the back panel

![Back panel with plants](plant-pots.png)

Two of the three back panels can hold small plants. Their roots hang in the filter water and take up nitrate from fish waste. The parts are in [optional-plant-pots](stl-460x230x250/optional-plant-pots). To see them in the design, set `plants` to `true`.

![Pot, cut open](plant-pot-cut.png)

| Print | Number |
|---|---|
| `back-panel-2-plants`, in place of `back-panel-2` | 1, with 2 pots |
| `back-panel-3-plants`, in place of `back-panel-3` | 1, with 3 pots |
| `plant-pot-print-5` | 1 for each plant |
| `plant-hole-cover` | 1 for each hole without a plant |

There are no pots above the heater and the pump, because roots can get burnt or block the pump. The pots reach into the water at every position of the water level lever.

1. Use a young plant or a cutting. Pothos is a common and easy choice. Small herbs and lettuce can work too, but they need more light.
2. **Wash all soil off the roots.** Do not use plants that were sprayed, and never spray or fertilize them here. It goes straight to the fish.
3. Put the roots in the pot and fill it with rinsed clay pebbles. The roots must touch the water, and the place where the stem starts must stay above it.
4. Push the pot into its hole. To lift the panel, take one pot out and use the hole as a grip.

- **Height:** the open lid leans back over the pots. Keep upright plants below about 10 cm, or let the stems hang over the back or side. Taller plants get bent when you open the lid.
- **Light:** the tank light does not reach these plants. Put the tank near a bright window without direct sun, or use a small plant lamp above it.
- **Roots:** check them every two weeks, and cut them before they grow into the next compartment or through the slots of the filter. Take out dead leaves and rotten roots.
- **Space:** the plant food cassette and the air pump tray use the same space. With the plant food cassette, close the left hole of `back-panel-3-plants` with `plant-hole-cover`. With the air pump tray, keep the plain `back-panel-2`.
- **Pets and children:** pothos and many other house plants are poisonous if eaten.
- Plants help, but they do not replace the filter or water changes. Water evaporates faster too, so check the level more often.

## Air and heat

Warm, damp air rises from the water through the slots in the bottom plates, and leaves through the slots at the front, left and right of the lid. Inner walls keep it away from the boards. Put a little silicone on top of these walls before you close the lid, and do not cover the slots.

![Slots at the back](back-vents.png)

The space above the filter has its own slots in the back wall, under the closed panel. Dry air comes in at the bottom of the slots, and damp air leaves at the top. **Keep about 3 cm free between the tank and the wall**, and wipe the slots now and then. To print a closed back wall, set `back_vents` to `false`.

This stops heat from being trapped, but it does not cool the water below the room temperature. In a very hot room, watch the temperature on the display. Opening the lid, shorter light hours and the optional fan help. More water evaporates too, so top it up with fresh, chlorine-free water.

## Using salt water

The printed PETG parts can be used in salt water. These things are different:

- **Metal:** use A4 (316) stainless steel screws, and a plastic, glass fibre or carbon rod for the hinge. For the feeder flap, 316 wire or a piece of 1 mm nylon line works. Keep copper, brass and zinc-plated parts away from the water. Copper kills shrimps, snails and corals.
- **Temperature sensor:** the steel tip of a DS18B20 can rust. Put it in a thin glass tube closed at the bottom, or cover it with aquarium-safe epoxy or heat shrink with glue.
- **Water level sensor:** use a plastic float switch or a sensor outside the glass. Bare metal contacts rust quickly.
- **Pump and heater:** both must be approved for salt water. Titanium or glass heaters are best.
- **Boards:** salt spray is much worse than plain damp air. Coat the boards, seal the inner walls with silicone, and wipe salt crust off the lid, light sheets and air slots every week.
- **Filter:** put live rock pieces or ceramic rings in the block cassettes and rinse the sponge every few days. Do not use the plant food cassette for plant food, and turn the dosing schedule off, unless you dose something made for salt water.
- **Plants in the back panel:** do not use them. House plants and herbs die in salt water.
- **Top up with fresh water, not salt water.** Water evaporates and the salt stays. Check the salt with a refractometer. A common target is a density of 1.023 to 1.026.
- **Light:** the white LED is chosen for plants. It is fine for fish, but most corals need a stronger light with more blue.

A tank of about 20 litres changes quickly, so salt water is harder at this size. Let the tank run for 4 to 6 weeks, and test for ammonia and nitrite, before you add animals.

## Safety

- Keep the **12 V power adapter outside**, away from the tank and higher than the floor. Only 12 V may enter the lid. **Never put mains voltage in it.**
- Unplug everything before you put your hands in the water.
- Make a drip loop in every cable. Damp air can reach the boards, so coat them or check them often.
- A strong white LED gets hot. Fix it to an aluminium plate and check the temperature after an hour.
- End the dosing tube **above** the water. Below it, the bottle can siphon into the tank.
- Fish food swells when damp. Clean the feeder every week.
