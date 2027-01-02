// Flat smart fish tank cover with a hinged lid, a lift-out cassette filter, an auto feeder and room for all electronics.
// Type in your own tank size below. Long parts are split to fit your printer and latch together.
// Free program: https://openscad.org   All sizes are in millimetres.

/* [1. Your tank, measured on the OUTSIDE] */
tank_length = 460;
tank_width  = 230;   // front to back
tank_height = 250;
glass       = 5;     // glass thickness
water_gap   = 30;    // from the top edge of the glass down to the water

/* [2. Your printer: largest part it can print] */
print_x = 210;
print_y = 210;
print_z = 200;

/* [3. What to show or export] */
part = "assembly"; // [assembly, lid, base, frame, panel, plant_panel, plant_pot, plant_hole_cover, filter, cassette, cassette_front, clip, key, feeder_tray, feeder_drum, dose_dial, outlet_flap, drum_cap, feeder_drive, motor_cover, pump_box, pump_cover, pump_head, pump_spout, level_gate, inlet_shutter, display_clip, light_holder, storage_box, storage_lid, storage_knob, storage_arm, fan_cover, bottom, bottom_key, food_cassette, food_grille, food_box, food_lid, skimmer_body, skimmer_neck, skimmer_cup, skimmer_lid, air_pump_tray]
// which piece, first is 0. lid, base, frame, panel, bottom: from the left. filter: from the right, 0 = sponge
piece = 0;
// filter and cassette: height section, 0 is the bottom. lid, base and bottom: row, 0 is the front
level = 0;
lid_angle = 0;       // how far the lid is open in the picture, 0 to 108

/* [4. Cover] */
cover_height = 40;   // whole thickness of the flat cover
skirt = 15;          // the cover hangs this far over the outside of the glass. It hides an uneven top edge
skirt_gap = 1;       // play between the glass and this edge. More if your glass is not straight
rod = 3;             // hinge rod, a 3 mm metal or plastic rod
clear_sheet = 3;     // thickness of the clear acrylic sheet under the lights

/* [5. Back filter] */
stages       = 5;    // sponge, blocks, blocks, heater, pump
filter_depth = 55;   // front to back
filter_parts = 2;    // each compartment is printed in this many parts that click together. High tanks get more if the printer needs it
level_range  = 30;   // how far the water level lever can move
low_inlet    = 54;   // bottom inlet: height above the tank floor. Keep it above your gravel
low_set      = 5;    // its slider in the picture: 0 closed, 5 half, 10 open
level_set    = 15;   // lever position in the picture, from 0 (low) to level_range (high)
water_pump   = [46, 38, 44];  // water pump: length, depth, height. Measure yours
spout_length = 15;   // how far the pump spout reaches into the tank
hose_in      = 12;   // hose connector: INSIDE diameter of your own silicone hose. The hose slides over it

/* [6. Dosing pump: measure yours] */
pump_body = 28;      // diameter of the motor body
pump_holes = 48;     // distance between the two screw holes
pump_screw = 3.2;
food_cassette = false;       // optional: show a cassette with a box for plant food in place of filter cassette 2. Its parts start with food_
food_height = 100;           // height of the plant food box. 100 holds about 150 ml

/* [6b. Salt water] */
skimmer = false;             // optional: show the protein skimmer beside the heater. Only for salt water. Its parts start with skimmer_

/* [6c. Small air pump under the back panel] */
air_pump_tray = false;       // optional: show the tray. Its part is air_pump_tray
air_pump = [70, 30];         // round pump: length, diameter. Measure yours

/* [6d. Plants in the back panel, fresh water only] */
plants = false;              // optional: show back panels with plant pots. The roots hang in the filter water. Its parts are plant_panel, plant_pot, plant_hole_cover
plant_pot_width = 32;        // width of a pot

/* [7. Auto feeder, for a 28BYJ-48 motor] */
dose_set = 3;        // [1:5] dose dial in the assembly picture. You set the real one by hand

/* [8. Electronics: length and width of each board, measure yours] */
relay = [75, 55];    // 4-channel relay board
esp32 = [55, 28];    // ESP32 board
driver = [35, 32];   // ULN2003 board for the feeder motor
buck = [43, 21];     // 12 V to 5 V converter
power_socket = 12;   // hole for a round 12 V panel socket

/* [9. Touch display and air vents] */
display = true;              // WT32-SC01 3.5 inch touch display in the top of the lid
display_size = [90.9, 58.1]; // the glass, length and width
display_board = 7;           // from the front of the glass to the back of its circuit board. Measure yours
display_depth = 12;          // whole thickness with the connectors
side_vents = true;           // air slots in the front, left and right side of the lid. They let warm, damp air out
back_vents = true;           // air slots in the back of the back frame, above the filter. Leave 3 cm between tank and wall

/* [9b. Light, storage and fan. From 438 mm tank length: light in the middle, storage left, fan right] */
light_tilt = 15;             // slope of the light in degrees. The light sits at the back near the hinge and shines away from the front glass, so fewer algae grow there. Too steep lights up the filter in place of the plants
light_depth = 42;            // LED plate (aluminium), front to back
led_plate = 2;               // thickness of the LED plate
light_fins = 1;              // [0:2] thin walls between the LEDs that shade the front glass. More fins: less algae, but also less light
storage = true;              // box with a lid in the left lid piece, for extra food and small things
fan_mount = true;            // place for an optional 12 V fan in the right lid piece. It blows room air onto the water and cools it
fan_size = 60;               // width of the fan
fan_holes = 50;              // distance between its screw holes
fan_thick = 15;              // thickness of the fan
fan_fitted = false;          // show the fan in the picture, or the cover for its hole

/* [9c. Bottom plate under the tank] */
bottom_plate = true;
bottom_rim = 15;             // how high its rim stands around the glass
mat = 3;                     // thickness of the soft foam mat between plate and glass

/* [10. Fit] */
gap = 0.3;           // more if parts are too tight

/* [Hidden] */
$fn = 40;
t = 2.4;  e = 0.01;
clip_w = 12;  leg = 1.8;
so = skirt_gap + t;                          // the cover is this much bigger than the glass on every side
H = tank_height;  L = tank_length;  W = tank_width;
top = H + cover_height;  bt = 2.4;  z0 = H + bt;       // bt: base plate
fy = W - glass - 1 - filter_depth;                    // front of the filter
yf = fy - 2;                                          // front of the fixed back frame
hr = 4;  yp = yf - 4.6;  zp = top - hr;               // hinge: radius and centre line
yl = yp - 5;                                          // back wall of the lid
nx = max(L >= 438 ? 3 : 1, L + 2*so <= print_x ? 1 : 2, ceil(L / (print_x - so)));  sw = L / nx;
ny = ceil((yp + hr + 1 + so + 6) / print_y);  sd = yl / ny;
li = L - 2*glass - 2;
nc = max(stages, ceil(li / (print_x - 3)));  cw = li / nc;
hf = H - glass - 8;                          // filter height
hw = H - glass - water_gap;                  // water height
nz = max(ceil(hf / (print_z - 8)), min(filter_parts, floor(hf / 52)));     hs = hf / nz;
low_ok = low_inlet >= 44 && low_inlet + 48 <= hw - level_range - 48;    // room for the bottom inlet under the lever
seat = 36;                                   // cassettes sit this high
ring = 1.6;
bw = cw - 2*t - 2*(ring + gap) - 1;  bd = filter_depth - 2*t - 2*(ring + gap) - 1;
ctop = hf + 6;                               // top of the cassette handle, from the filter bottom
pm = min(print_x, print_y);
nb = ctop - seat <= pm - 2 ? 1 : ceil((ctop - seat) / (pm - 14));  ch = (ctop - seat) / nb;
// pump cassette: a box for pump and sponge, and a head with the wide water outlet
pz = 2.3;  pu = 110 + max(0, water_gap - 30);                 // height of the floor, height of the head
pl = ctop - pz - pu;  np = ceil(pl / (pm - 14));  ph = pl / np;       // the box is split on high tanks
sponge = min(25, bw - 5.8 - water_pump[0] - 1.6);             // sponge beside the pump
hx = min(3.8 + water_pump[0]/2, bw/2);  hy = 6 + hose_in/2;  // the hose
ow = bw - 18;  oh = 13;  oz = min(hw + 12.5, hf - 9.5);       // wide spout, just above the water
pd = bd;  sgap = (filter_depth - bd)/2;  spout = sgap + spout_length;
fins = max(2, round(ow / 9));
fbh = min(food_height, ch - 22 - 42);  fbd = 26;  fbw = bw - 4.2;     // plant food box: height with its lid, depth, width
food_ok = bw >= 70 && fbh >= 40;  fmh = ch - 23.2 - fbh;           // height of the media room under it
// protein skimmer: a square column with an air stone at the bottom, a sliding neck and a foam cup above the water
sk = min(44, filter_depth - 2*(t + gap + ring) - 2);  skx = cw - t - gap - ring - 0.8 - sk;  skw = 1.8;  skz = 2.4;
sct = hw + 11;  skh = sct - skz;  skn = ceil(skh/(print_z - 10));  sks = skh/skn;      // top of the collar, height, sections
nid = 25;  nod = nid + 2.8;  cod = nod + 0.7 + 2*skw;            // neck: inside, outside. Outside of the collar
cuh = min(46, H + cover_height - glass - 3 - 4 - 2.4 - sct);     // height of the cup, it stays below the back panel
cuw = min(62, cw - 2*t - 20);
sk_ok = sk >= 40 && skx >= t + 28 && cuh >= 38 && nc >= 5;
ftx = kx(nx-1, 0.22) + 12.5;                  // small hole in lid and frame for the plant food tube
cols = max(1, round(bw / 42));               // columns of media blocks
back = 72;                                   // depth of the feeder, pump and electronics zone
// feeder: a food tube lies along the cover and the motor turns it. Lengths along x
fyc = yl - 40;                               // centre line, front to back
sh = 29;  dr = 20;                           // height of the centre line, radius of the food tube
tx = 28;  xm = tx + 86;                      // start of the tray, face of the motor
d1 = xm - 12.4;  d0 = d1 - 55;               // food tube, without its cap
dx = d1 - 7;                     // food falls here
tl = 111;                                    // length of the tray
px = L - 34;                                 // dosing pump wall
wm = nx >= 3 ? 18 : 14;                                     // from the edge of a lid piece to its light box
roomy = nx >= 3 && sw >= relay[0] + esp32[1] + 34 && yl >= 150 && 19 + max(relay[1], esp32[0]) + 3 <= (ny == 1 ? lb0(0) : sd - 8);
// air vents: a channel along the front, left and right side of the lid, closed to the electronics
vy = 13.3;  vx = 12.4;                       // inner walls of the channel
ve = wy1(0);                                 // the side channels end here
gx = 37;                                     // no slots at the finger grip
// light: near the hinge in the middle pieces. Small tanks with 1 or 2 pieces have it at the front, because the feeder and the pump are at the back
function lit(i, r) = nx >= 3 ? i > 0 && i < nx-1 && r == ny-1 && lb1(r) - wy0(r) >= 30 : wy1(r) - wy0(r) >= 30;
function lb1(r) = nx >= 3 ? yl - 17 : wy1(r);                                                   // back of the light box. Cables pass behind it
// sloped light: a holder stands on the clear sheet, the LED plate lies on it. Its front edge is low, so it looks to the back
function lpd(r) = min(light_depth, (lb1(r) - wy0(r) - 2*t - 4.1)/cos(light_tilt));             // depth of the LED plate
function lpa(r) = min(light_tilt, asin(min(1, max(0, (cover_height - 16.2)/lpd(r)))));          // it must stay under the lid top
function lhd(r) = lpd(r)*cos(lpa(r)) + 3.5;                                                     // depth of the holder
function lb0(r) = lb1(r) - lhd(r) - 2*t - 0.6;                                                  // front of the light box
lzs = H + 1.4 + clear_sheet + 0.2;  lzf = lzs + 3.2;                                            // holder stands here, front edge of the LED plate
// storage box
sbx0 = vx + 1.8 + 3.8;  sbx1 = sw - 17;  sby0 = vy + 1.6 + 3.1;  sby1 = ny == 1 ? wy1(0) - 1.4 : min(wy1(0), sd - 14);
stow = storage && nx >= 3 && sbx1 - sbx0 >= 40 && sby1 - sby0 >= 35;
// fan
fdw = fan_size + 1.2;  fcx = (L - vx - 1.8 + (nx-1)*sw + 12)/2;  fcy = vy + 1.6 + 1.6 + 0.9 + fdw/2;
fan_ok = fan_mount && nx >= 3 && fcy + fdw/2 + 1.6 <= (ny == 1 ? wy1(0) : sd - 8) && fdw + 4 <= L - vx - 1.8 - (nx-1)*sw - 12 && fan_thick <= cover_height - 15;
// display: in the middle piece, near the front
dpi = floor(nx/2);  dpx = dpi*sw + sw/2;  dpy = 24.5 + display_size[1]/2;
disp = display && nx >= 3 && sw >= display_size[0] + 24 && dpy + display_size[1]/2 + 10 <= yl - back + 8;
lip = 1.2;                                   // thickness of the edge in front of the glass
fk = [0.22, 0.78];                           // hinge fingers of the frame on each piece

assert(water_gap >= 28, "water_gap must be at least 28, or water can reach the latches");
assert(hw >= 150, "The tank is too low for this filter (needs about 185 mm of height)");
assert(yl >= 100, "The tank is too narrow for this cover: reduce filter_depth");
assert(cw >= 40, "Filter chambers are too narrow: use fewer stages");
assert(sw >= 145, "Pieces are too short: check tank_length and print_x");
assert(skirt >= 8 && skirt <= water_gap, "skirt must be from 8 to water_gap");
assert(sw + (nx > 1 ? so : 2*so) <= print_x && filter_depth >= 45, "filter_depth must be at least 45");
assert(cover_height >= 40, "cover_height must be at least 40 for the feeder motor and the dosing pump");

echo(str("PRINT LIST: lid ", nx, " x ", ny, " rows, base ", nx, " x ", ny, " rows, frame ", nx, ", panel ", nx, ", filter ", nc, " columns x ", nz,
  " levels, cassette ", nb, " levels x ", max(0, nc-2), ", cassette_front the same, clip ", 2*(nx-1)*ny + 2*nx*(ny-1) + 2*(nc-1), ", key ", nx-1, ", feeder_tray 1, feeder_drum 1, dose_dial 1, outlet_flap 1, drum_cap 1, feeder_drive 1, motor_cover 1, light_holder 1 for each light, storage_box ", stow ? 1 : 0, ", storage_lid ", stow ? 1 : 0, ", storage_knob ", stow ? 2 : 0, ", storage_arm ", stow ? 2 : 0, ", fan_cover ", fan_ok ? 1 : 0, ", pump_box ", np, " levels, pump_cover the same, pump_head 1, pump_spout 1, level_gate 1, inlet_shutter ", low_ok ? 1 : 0, ""));
echo(roomy ? "Electronics: all inside the cover" : "NOTE: this tank is too small for all boards inside the cover. Keep the boards in a dry box next to the tank.");
if (sponge < 12) echo("NOTE: no room for a sponge beside the pump. Put the pump in a sponge sleeve or use fewer stages.");
if (water_pump[0] > bw - 7.8 || water_pump[1] > pd - 4.2) echo("NOTE: the water pump is too big for its cassette. Use a smaller pump, fewer stages or a larger filter_depth.");
echo(str("Hinge rod: ", rod, " mm thick, ", L - 8, " mm long, or shorter pieces one after another"));
for (r = [0:ny-1]) let(n = len([for (i = [0:nx-1]) if (lit(i, r)) i])) if (n > 0) {
  echo(str("Clear sheets, row ", r, ": ", n, " pieces of ", round(10*(sw-2*wm-2*t-0.8))/10, " x ", round(10*(lb1(r)-lb0(r)-2*t-0.8))/10, " x ", clear_sheet));
  echo(str("LED plates (aluminium), row ", r, ": ", n, " pieces of ", round(10*(sw-2*wm-2*t-1.2))/10, " x ", round(10*lpd(r))/10, " x ", led_plate, ", slope ", round(lpa(r)), " degrees. Print light_holder ", n, " times"));
}
echo(stow ? str("Storage box: holds about ", 10*round((sbx1 - sbx0 - 3.2)*(sby1 - sby0 - 3.2)*(cover_height - bt - 9)/10000), " ml") : "NOTE: no storage box in this lid. It is switched off, or this tank is too small for it.");
echo(fan_ok ? str("Optional fan: ", fan_size, " x ", fan_size, " x ", fan_thick, " mm. Without a fan, screw fan_cover over its hole") : "NOTE: no place for a fan in this lid. It is switched off, or this tank is too small for it.");

echo(food_ok ? str("Optional plant food cassette: holds about ", 10*round((fbw - 4)*(fbd - 4)*(fbh - 7)/10000), " ml") : "NOTE: the optional plant food cassette does not fit this tank or printer.");
echo(sk_ok ? str("Optional protein skimmer for salt water: skimmer_body ", skn, " levels. Heater beside it: up to ", floor(skx - t - 4), " mm thick") : "NOTE: the optional protein skimmer does not fit this tank.");
echo(air_ok ? "Optional air pump tray: fits above the third filter cassette from the right" : "NOTE: the optional air pump tray does not fit this tank, or the pump is too big.");
echo(plant_ok ? str("Optional plants: pots in each back panel, from the left: ", pot_n, ". Print plant_panel only for the pieces with pots, and plant_pot or plant_hole_cover for each hole") : "NOTE: the optional plant pots do not fit this tank.");
echo(disp ? "Display: in the top of the middle lid piece. Print display_clip 4 times" : "NOTE: no display in this lid. It is switched off, or this tank is too small for it.");

module corners() translate([0, 0, -10]) linear_extrude(top + 60) translate([-so, -so]) offset(5) offset(-5) square([L + 2*so, W + 2*so]);
function xa(i) = i > 0 ? i*sw + 0.1 : -so;  function xb(i) = i < nx-1 ? (i+1)*sw - 0.1 : L + so;      // outer ends of a cover piece

// ---------- latch: one clip shape for every joint ----------
// Cut for two walls meeting at x = 0, top edge at z = 0
module clip_cut() {
  translate([-t-0.2, -clip_w/2-0.4, -2.2]) cube([2*t+0.4, clip_w+0.8, 3]);
  translate([-t-0.2, -clip_w/2-0.4, -12.2]) cube([2*t+0.4, clip_w+0.8, 4]);
}
module clip_use() {
  a = t + 0.15;
  translate([0, clip_w/2, 0]) rotate([90, 0, 0]) linear_extrude(clip_w) {
    translate([-a-leg, -2.1]) square([2*(a+leg), 1.9]);
    for (s = [-1, 1]) scale([s, 1]) {
      translate([a, -13]) square([leg, 12]);
      polygon([[a+e, -8.4], [a-1.1, -8.4], [a-1.1, -9.2], [a+e, -12.2]]);
    }
  }
}

// ---------- air and display ----------
// rows of slots along the front (a = 0), left (1) and right side (2) of a lid piece. Children: one slot, 1 mm long, moving along x
function vent_ranges(a, i) = a > 0 ? [[vy + 2, ve - 4]] : i == floor((nx-1)/2) ? [[i*sw + 14, grip - gx], [grip + gx, (i+1)*sw - 14]] : [[i*sw + 14, (i+1)*sw - 14]];
module vent_row(a, i, len, rib) for (q = vent_ranges(a, i)) if (q[1] - q[0] >= len) let(n = floor((q[1] - q[0] + rib)/(len + rib)), p = (q[1] - q[0] + rib)/n)
  for (k = [0:n-1]) translate([q[0] + k*p, 0, 0]) scale([p - rib, 1, 1]) children();
module on_side(a) if (a == 0) children(); else if (a == 1) multmatrix([[0,1,0,0],[1,0,0,0],[0,0,1,0]]) children(); else multmatrix([[0,-1,0,L],[1,0,0,0],[0,0,1,0]]) children();
function vent_sides(i) = [0, if (i == 0) 1, if (i == nx-1) 2];
module vent_walls(i) translate([0, 0, H + 1]) let(h = top - t - 0.3 - H - 1, a = i*sw + t + 0.5, b = (i+1)*sw - t - 0.5) {
  translate([a, vy, 0]) cube([b - a, 1.6, h]);
  if (i == 0) { translate([vx, vy, 0]) cube([1.8, ve - vy, h]); translate([-skirt_gap + 0.4, ve - 1.6, 0.001 + bt - 1]) cube([vx + skirt_gap, 1.6, h - bt + 1]); translate([0.01, ve - 1.6, 0]) cube([vx, 1.6, bt]); }
  if (i == nx-1) { translate([L - vx - 1.8, vy, 0]) cube([1.8, ve - vy, h]); translate([L - vx - 0.4, ve - 1.6, 0.001 + bt - 1]) cube([vx + skirt_gap, 1.6, h - bt + 1]); translate([L - vx - 0.01, ve - 1.6, 0]) cube([vx, 1.6, bt]); }
}
module at_clips() for (a = [-1, 1], b = [-1, 1]) translate([dpx + a*39, dpy + b*(display_size[1]/2 + 5.2), 0]) rotate(b > 0 ? 180 : 0) children();
module display_posts() {
  at_clips() translate([0, 0, top - lip - display_board]) cylinder(d=7.5, h=display_board + lip - 1);
  for (a = [-1, 1], b = [-1, 1]) translate([dpx + a*display_size[0]/2, dpy + b*display_size[1]/2, top - lip - 4.5]) mirror([a < 0 ? 1 : 0, 0, 0]) mirror([0, b < 0 ? 1 : 0, 0]) {   // corners that hold the glass in place
    translate([-9, 0.3, 0]) cube([10.8, 1.5, 4.5]); translate([0.3, -5, 0]) cube([1.5, 6.8, 4.5]);
  }
}
module display_hole() {
  g = 0.6;  a = display_size[0];  b = display_size[1];
  translate([dpx - a/2 - g/2, dpy - b/2 - g/2, top - t - 1]) cube([a + g, b + g, t + 1 - lip]);
  translate([dpx, dpy, top - lip - 1]) linear_extrude(5) offset(2) square([a - 3.4 - 4, b - 3.4 - 4], center=true);
  translate([dpx, dpy, top - 0.5]) linear_extrude(0.6, scale=[(a - 2.4)/(a - 3.4), (b - 2.4)/(b - 3.4)]) offset(2) square([a - 3.4 - 4, b - 3.4 - 4], center=true);
  at_clips() translate([0, 0, top - lip - display_board - 1]) cylinder(d=2.6, h=display_board + 0.6);
}
module display_clip() difference() {         // screw to the post, the other end presses on the circuit board
  hull() { cylinder(d=9, h=3); translate([-4.5, 9, 0]) cube([9, 1, 3]); }
  translate([0, 0, -1]) cylinder(d=3.4, h=6);
}
module display_clips() at_clips() translate([0, 0, top - lip - display_board - 3]) display_clip();
module display_dummy() translate([dpx - display_size[0]/2, dpy - display_size[1]/2, 0]) {           // only for the picture
  translate([0, 0, top - lip - 1.8]) cube([display_size[0], display_size[1], 1.8]); translate([4, 2, top - lip - 5.4]) cube([82, 54, 3.7]);
  translate([0, 0, top - lip - display_board]) cube([display_size[0], display_size[1], 1.6]); translate([24, 1, top - lip - display_depth]) cube([42, 5, 5.1]); translate([80, 9, top - lip - display_depth]) cube([5, 42, 5.1]);
}

// ---------- hinged lid: a flat shell, printed with its top on the print bed ----------
function wy0(r) = r*sd + 14;
function wy1(r) = r == ny-1 ? yl - back : (r+1)*sd - 14;
function kx(i, q) = i*sw + q*sw;
module cell(i, r, d, z1, z2, o = so) let(a = i > 0 ? i*sw + 0.1 : -o, b = i < nx-1 ? (i+1)*sw - 0.1 : L + o, c = r > 0 ? r*sd + 0.1 : -o, f = r < ny-1 ? (r+1)*sd - 0.1 : yl)
  translate([a + d, c + d, z1]) cube([b - a - 2*d, f - c - 2*d, z2 - z1]);
module posts(i, r) for (a = [0, 1], b = [0, 1]) translate([a ? (i+1)*sw - 7 : i*sw + 7, b ? (r+1)*sd - 7 : r*sd + 7, 0]) children();
grip = floor((nx-1)/2)*sw + sw/2;
module lid_shell(i, r) { lid_body(i, r); if (r == 0 && i == floor((nx-1)/2)) lid_handle(); }
module lid_handle() hull() for (q = [[44, 0.1, 0.1], [36, 7, 2]]) translate([grip - q[0], -so, H - skirt]) rotate([90, 0, 90]) linear_extrude(2*q[0]) polygon([[0.5, 0], [-q[1], 0], [-q[1], q[2]], [0, 9], [0.5, 9]]);      // lift the lid here
module lid_body(i, r) intersection() {
  corners();
  difference() {
    union() {
      difference() { cell(i, r, 0, z0, top); cell(i, r, t, z0 - 1, top - t); }
      difference() {                                  // edge outside the glass
        cell(i, r, 0, H - skirt, z0 + e);
        translate([-skirt_gap, -skirt_gap, H - skirt - 1]) cube([L + 2*skirt_gap, W, skirt + bt + 2]);
      }
      for (b = [7, sd - 7]) { if (i == 0) translate([-so + 1, r*sd + b - 1.5, z0 + 0.5]) cube([5, 3, cover_height - bt - 1.5]); if (i == nx-1) translate([L + so - 6, r*sd + b - 1.5, z0 + 0.5]) cube([5, 3, cover_height - bt - 1.5]); }      // ribs from the screw posts to the wall
      if (r == 0) for (b = [7, sw - 7]) translate([i*sw + b - 1.5, -so + 1, z0 + 0.5]) cube([3, 5, cover_height - bt - 1.5]);
      posts(i, r) translate([-4.8, -4.8, z0]) cube([9.6, 9.6, cover_height - bt - 1]);
      if (disp && r == 0 && i == dpi) display_posts();
      if (stow && r == 0 && i == 0) at_locks() translate([-slc - 3.5, -9, top - 6.5]) cube([3.5, 18, 6.5 - 1]);      // the locks of the storage lid hook under these
      if (r == ny-1) intersection() {                 // hinge barrel
        translate([xa(i), yl - t, top - 2*hr]) cube([xb(i) - xa(i), 20, 2*hr]);
        union() {
        hull() {
          translate([-so - 1, yp, zp]) rotate([0, 90, 0]) cylinder(r=hr, h=L + 2*so + 2);
          translate([-so - 1, yl - 1, top - 2*hr]) cube([L + 2*so + 2, 1, 2*hr]);
        }
        hinge_bar() polygon([[0, hr], [hr + 1, hr], [hr + 1, hr - 1.2], [hr - 1, 0], [0, 0]]);          // lip: closes the gap to the back frame
        }
      }
      if (r == ny-1) for (q = fk) intersection() {    // wall behind the hollow for each finger
        translate([kx(i, q) - 9.5, yl - 6, top - 2*hr - 5]) cube([19, 6 + e, 2*hr + 5]);
        translate([-1, yp, zp]) rotate([0, 90, 0]) cylinder(r=hr + 4.6, h=L+2);
      }
      if (r == ny-1) for (x = [-so, L + skirt_gap]) if (i == (x > 0 ? nx-1 : 0)) translate([x, yl - t, H - skirt]) cube([t, yp + 4 - yl + t, zp - H + skirt]);      // closes the gap at the sides
    }
    posts(i, r) translate([0, 0, z0 - 1]) cylinder(d=2.7, h=16);
    if (disp && r == 0 && i == dpi) display_hole();
    if (stow && r == 0 && i == 0) storage_hole();
    if (fan_ok && r == 0 && i == nx-1) fan_grille();
    if (side_vents && r == 0) for (a = vent_sides(i)) on_side(a) vent_row(a, i, 2.6, 2.8) translate([0, -so - 1, z0 + 17]) cube([1, t + 1.5, 14]);     // air out
    if (r == ny-1) {
      translate([-so - 1, yp, zp]) rotate([0, 90, 0]) cylinder(d=rod + 0.4, h=L + 2*so + 2);
      for (q = fk) translate([kx(i, q) - 7.5, 0, 0]) {
        translate([0, yl + 0.1, top - 2*hr - 1]) cube([15, 20, 2*hr + 2]);
        translate([0, yp, zp]) rotate([0, 90, 0]) cylinder(r=hr + 2.4, h=15, $fn=64);
      }
      if (i == 0) {                                   // opening for the feeder, and the 12 V socket
        translate([tx - 0.3, fyc - 23.3, top - 10]) cube([tl + 0.6, 46.6, 20]);
        translate([-so - 1, yl - 20, z0 + 18]) rotate([0, 90, 0]) cylinder(d=power_socket + 0.4, h=10);
      }
      if (i == nx-1) translate([L - 10, fyc - 11, z0 + 6]) cube([20, 22, 9]);    // dosing tubes
      if (food_ok) translate([ftx, yl - 6, z0 + 16]) rotate([-90, 0, 0]) cylinder(d=8, h=10);      // plant food tube
      if (i == floor(nx/2)) {
        translate([kx(i, 0.5) - 9, yl - 5, z0 + 5]) cube([18, 10, 10]);          // cables to the filter
        for (k = [-3:3]) translate([kx(i, 0.5) + k*5 - 1, yl - 5, z0 + 19]) cube([2, 10, 8]);
      }
    }
    // joints: clips and cable holes
    if (i > 0) joint_x(i, r);  if (i < nx-1) joint_x(i+1, r);
    if (r > 0) joint_y(i, r);  if (r < ny-1) joint_y(i, r+1);
  }
}
module hinge_bar(l = 0) translate([l > 0 ? 0 : -so, yp, zp]) rotate([90, 0, 90]) linear_extrude(l > 0 ? l : L + 2*so) children();      // drawn as (depth, height) from the hinge rod
function back_free(x) = min(abs(x + 1.3 - 32), abs(x + 1.3 - L + 32)) > 13 && min([for (j = [1:1:nx-1]) abs(x + 1.3 - j*sw)]) > 16.5 && min([for (j = [1:nc-1]) abs(x + 1.3 - glass - 1 - j*cw)]) > 5;      // away from cable holes, joints and arches
module lean() polygon([[4, 0], [4.35, 0], [5.75, 4.5], [4, 4.5]]);
module joint_x(j, r) translate([j*sw, r*sd, 0]) {
  for (q = [0.25, 0.75]) translate([0, q*sd, z0]) mirror([0, 0, 1]) clip_cut();
  translate([-5, sd*0.5 - 10, z0 + 8]) cube([10, 20, 12]);
}
module joint_y(i, j) translate([i*sw, j*sd, 0]) {
  for (q = [0.25, 0.75]) translate([q*sw, 0, z0]) rotate([0, 0, 90]) mirror([0, 0, 1]) clip_cut();
  translate([sw*0.5 - 10, -5, z0 + 8]) cube([20, 10, 12]);
}

// ---------- base plate: closes the lid from below and carries the lights, feeder, pump and boards ----------
module cradle(x, y, s) for (a = [0, 1], b = [0, 1]) translate([x + a*s[0], y + b*s[1], z0 - e]) mirror([a, 0, 0]) mirror([0, b, 0]) difference() {
  translate([-2.2, -2.2, 0]) cube([8, 8, 7]);
  translate([-0.4, -0.4, 4]) cube([20, 20, 5]);
}
module base(i, r) intersection() {
  corners();
  difference() {
    union() {
      cell(i, r, 0, H, z0, 0);
      if (lit(i, r)) translate([i*sw + wm, lb0(r), H + 1]) cube([sw - 2*wm, lb1(r) - lb0(r), 17]);
      if (fan_ok && r == 0 && i == nx-1) fan_duct();
      if (side_vents && r == 0) vent_walls(i);
      if (roomy && r == 0 && i == 1) {                // boards in front of the light, under the display
        cradle(bx, bdy, relay);
        cradle(bx + relay[0] + 8, bdy, [esp32[1], esp32[0]]);
      }
      if (r == ny-1) {
        if (roomy && i == nx-1) {
          cradle((nx-1)*sw + 14.5, yl - 8 - driver[0], [driver[1], driver[0]]);
          cradle((nx-1)*sw + 14.5 + driver[1] + 5, yl - 8 - buck[0], [buck[1], buck[0]]);
        }
        if (i == nx-1) difference() {                 // dosing pump wall
          union() {
            translate([px, fyc - pump_holes/2 - 7, H + 1]) cube([4, pump_holes + 14, cover_height - 5]);
            for (s = [-1, 1]) translate([px - 9, fyc + s*(pump_holes/2 + 5) - 1.5, H + 1]) cube([10, 3, 24]);
          }
          translate([px - 1, fyc, z0 + 17.5]) rotate([0, 90, 0]) { cylinder(d=pump_body + 0.8, h=8); for (s = [-1, 1]) translate([0, s*pump_holes/2, 0]) cylinder(d=pump_screw, h=8); }
        }
      }
    }
    if (lit(i, r)) translate([i*sw + wm, lb0(r), 0]) let(lw = sw - 2*wm, ld = lb1(r) - lb0(r)) {     // light box: the clear sheet drops in from inside
      translate([t, t, H + 1.4]) cube([lw - 2*t, ld - 2*t, 30]);
      translate([t + 3, t + 3, H - 1]) cube([lw - 2*t - 6, ld - 2*t - 6, 30]);
      translate([lw/2 - 5, ld - t - 1, H + 12]) cube([10, t + 2, 10]);
      translate([-1, ld - t - 10.3, lzs + 6]) rotate([0, 90, 0]) cylinder(d=3.4, h=lw + 2);             // screws for the light holder
    }
    if (fan_ok && r == 0 && i == nx-1) fan_hole();
    if (side_vents && r == 0) for (a = vent_sides(i)) on_side(a) vent_row(a, i, 14, 2.4) translate([0, glass + 1, H - 1]) cube([1, (a == 0 ? vy : vx) - glass - 1.2, 6]);     // air in from the tank
    posts(i, r) translate([0, 0, H - 1]) { cylinder(d=3.4, h=8); translate([0, 0, 0.9]) cylinder(d1=6.6, d2=3.4, h=1.7); }
    if (r == ny-1 && i == 0) {
      translate([dx - 8, fyc - 8, H - 1]) cube([16, 16, 5]);
      for (p = tray_screws) translate([p[0], fyc + p[1], H - 1]) { cylinder(d=3.4, h=6); translate([0, 0, 0.9]) cylinder(d1=6.6, d2=3.4, h=1.7); }
    }
    if (r == ny-1 && i == nx-1) translate([L - 14, fyc - 24, H - 1]) cylinder(d=7, h=5);     // dosing tube into the tank
  }
}
bx = sw + (sw - relay[0] - 8 - esp32[1])/2;  bdy = 19;

// ---------- sloped light holder: stands on the clear sheet inside the light box, held by a screw at each end ----------
module light_holder(r = ny-1) let(w = sw - 2*wm - 2*t - 0.6, d = lhd(r), a = lpa(r), tl = tan(a), z = lzf - lzs, pf = 3.2) difference() {   // x, y, z from its front left corner
  union() {
    for (x = [0, w - 5]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(5) polygon([[0, 0], [d, 0], [d, z + (d - pf)*tl], [pf, z], [2, z], [2, z + led_plate + 1.5], [0, z + led_plate + 1.5]]);
    cube([w, 2, z + led_plate + 1.5]);                                                  // front wall, holds the low edge of the LED plate
    translate([0, d - 2, 0]) cube([w, 2, 10]);
    if (light_fins > 0) for (f = [1 : light_fins]) let(y = pf + f*(d - pf)/(light_fins + 1)) translate([0, y - 0.7, 0]) cube([w, 1.4, z + (y - 0.7 - pf)*tl - 2.5]);
  }
  for (x = [2.5, w - 2.5], q = [13, lpd(r) - 6]) translate([x, pf, z]) rotate([a, 0, 0]) translate([0, q, -6.5]) cylinder(d=2.7, h=10);       // screws for the LED plate
  for (x = [-1, w - 9]) translate([x, d - 10, 6]) rotate([0, 90, 0]) cylinder(d=2.7, h=10);
}
module at_light(i, r) translate([i*sw + wm + t + 0.3, lb0(r) + t + 0.3, lzs]) children();
module led_dummy(r = ny-1) translate([0.3, 3.2, lzf - lzs]) rotate([lpa(r), 0, 0]) difference() {         // aluminium plate, not printed
  cube([sw - 2*wm - 2*t - 1.2, lpd(r), led_plate]);
  for (x = [2.2, sw - 2*wm - 2*t - 3.4], q = [13, lpd(r) - 6]) translate([x, q, -1]) cylinder(d=3.4, h=10);
}

// ---------- storage box: drops in from above and clicks under the lid top. Lift it out to wash it ----------
module rsq(x0, x1, y0, y1, c) translate([x0, y0]) offset(c) offset(-c) square([x1 - x0, y1 - y0]);
module storage_hole() {
  translate([0, 0, top - t - 1]) linear_extrude(t + 2) rsq(sbx0, sbx1, sby0, sby1, 4);
  translate([(sbx0 + sbx1)/2, sby0, top + 9.5]) sphere(r=11, $fn=60);          // finger dent
}
module storage_box() let(g = 0.4, h = top - 2.2 - z0 - 0.3) translate([0, 0, z0 + 0.3]) difference() {
  union() {
    linear_extrude(h) rsq(sbx0 + g, sbx1 - g, sby0 + g, sby1 - g, 3.6);
    for (y = [sby0 + g, sby1 - g]) translate([(sbx0 + sbx1)/2, y, top - t - 1.1 - z0 - 0.3]) rotate([0, 90, 0]) cylinder(r=0.9, h=24, center=true, $fn=4);       // click
  }
  translate([0, 0, 1.6]) linear_extrude(h) rsq(sbx0 + g + 1.6, sbx1 - g - 1.6, sby0 + g + 1.6, sby1 - g - 1.6, 2.2);
  translate([0, 0, -z0 - 0.3]) at_locks() translate([-slc - 1, -12.2, top - 11.4]) cube([5, 24.4, 20]);          // the locks turn through here
}
slc = 10;                                    // centre of a lock, from the edge of the hole
module at_locks() for (m = [0, 1]) translate([m ? sbx1 - slc : sbx0 + slc, (sby0 + sby1)/2, 0]) mirror([m, 0, 0]) children();
module storage_lid() let(g = 0.4, k = g + 1.6 + 0.2) difference() {       // flush with the lid top
  union() {
    translate([0, 0, top - 2]) linear_extrude(2) rsq(sbx0 + g, sbx1 - g, sby0 + g, sby1 - g, 3.6);
    difference() {
      translate([0, 0, top - 7]) linear_extrude(5 + e) rsq(sbx0 + k, sbx1 - k, sby0 + k, sby1 - k, 2);
      translate([0, 0, top - 8]) linear_extrude(6) rsq(sbx0 + k + 1.4, sbx1 - k - 1.4, sby0 + k + 1.4, sby1 - k - 1.4, 1);
      at_locks() translate([-slc - 1, -14, top - 8]) cube([slc + 12, 28, 6 - e]);
    }
    at_locks() translate([-slc + 1, -11.6, top - 6.5]) cube([slc + 9, 23.2, 4.5 + e]);
  }
  at_locks() { translate([0, 0, top - 4.5]) cylinder(r1=3.7, r2=8.3, h=4.6); translate([0, 0, top - 8]) cylinder(r=3.7, h=8); }
}
// Two locks hold the storage lid, so it cannot fall out when the big lid is open. A lock is a knob from above and an arm from below, joined by an
// M3 x 8 screw. Turn it with a coin: slot towards the edge = locked, slot along the edge = open
module storage_knob() difference() {          // z = top is its upper side. Printed upside down
  union() {
    translate([0, 0, top - 4.5]) cylinder(r1=3.4, r2=7.9, h=4.4);
    translate([0, 0, top - 6.7]) cylinder(r=3.4, h=3);
    translate([-2.4, -2.4, top - 8.5]) cube([4.8, 4.8, 3]);
  }
  translate([-6, -0.9, top - 1.7]) cube([12, 1.8, 3]);
  translate([0, 0, top - 9]) cylinder(d=2.6, h=6.2);
}
module storage_arm() difference() {
  hull() { translate([0, 0, top - 10.8]) cylinder(r=5.5, h=4); translate([-slc - 2.8, -4, top - 10.8]) cube([2, 8, 4]); }
  translate([-2.55, -2.55, top - 8.8]) cube([5.1, 5.1, 3]);
  translate([0, 0, top - 12]) cylinder(d=3.4, h=6);
}

// ---------- optional fan: sucks room air in through the lid top and blows it down onto the water ----------
module fan_duct() translate([fcx, fcy, 0]) difference() {                 // keeps the damp air away from the boards
  translate([-fdw/2 - 1.6, -fdw/2 - 1.6, H + 1]) cube([fdw + 3.2, fdw + 3.2, top - t - 0.3 - H - 1]);
  translate([-fdw/2, -fdw/2, H]) cube([fdw, fdw, cover_height]);
  translate([-fdw/2 + 4, fdw/2 - 1, z0 + fan_thick + 3]) cube([5, 4, 5]);                       // cable
}
module fan_hole() translate([fcx, fcy, 0]) {
  difference() {
    translate([0, 0, H - 1]) cylinder(d=fan_size - 3, h=bt + 2, $fn=90);
    for (q = [7 : 7 : fan_size/2 - 3]) translate([0, 0, H - 1]) difference() { cylinder(r=q + 0.9, h=9, $fn=60); translate([0, 0, -1]) cylinder(r=q - 0.9, h=11, $fn=60); }   // guard: no fingers, no jumping fish
    for (q = [0, 45, 90, 135]) rotate(q) translate([-fan_size/2, -1, H - 1]) cube([fan_size, 2, 9]);
  }
  fan_screws() translate([0, 0, H - 1]) { cylinder(d=4.5, h=8); cylinder(d1=10.5, d2=4.5, h=3); }
}
module fan_screws() for (a = [-1, 1], b = [-1, 1]) translate([a*fan_holes/2, b*fan_holes/2, 0]) children();
module fan_grille() translate([fcx, fcy, top - t - 1]) intersection() {
  cylinder(d=fan_size - 3, h=t + 2, $fn=90);
  for (x = [-fan_size/2 + 2.3 : 5.2 : fan_size/2]) for (s = [0, 1]) translate([x, s ? 1.2 : -fan_size/2, 0]) cube([2.8, fan_size/2 - 1.2, t + 2]);
}
module fan_cover() translate([fcx, fcy, z0]) difference() {               // closes the hole when there is no fan
  union() { translate([-fan_size/2, -fan_size/2, 0]) cube([fan_size, fan_size, 2]); fan_screws() cylinder(d=9, h=8); }
  fan_screws() translate([0, 0, -1]) cylinder(d=3.4, h=8);
}
module fan_dummy() translate([fcx, fcy, z0]) {                            // only for the picture
  difference() {
    translate([-fan_size/2, -fan_size/2, 0]) cube([fan_size, fan_size, fan_thick]);
    translate([0, 0, -1]) cylinder(d=fan_size - 3, h=fan_thick + 2, $fn=90);
    fan_screws() translate([0, 0, -1]) cylinder(d=4.3, h=fan_thick + 2);
  }
  fan_rotor();
}
module fan_rotor() { translate([0, 0, 1]) cylinder(d=fan_size*0.42, h=fan_thick - 2); for (q = [0 : 360/7 : 359]) rotate(q) translate([fan_size*0.19, 0, fan_thick/2]) rotate([35, 0, 0]) translate([0, -fan_size*0.11, -0.7]) cube([fan_size*0.265, fan_size*0.22, 1.4]); }

// ---------- fixed back frame: stands on the glass, holds the hinge, the cassettes hang below it ----------
module frame(i) intersection() {
  corners();
  translate([xa(i), 0, 0]) cube([xb(i) - xa(i), W + so + 1, top + 10]);
  difference() {
    union() {
      difference() {
        translate([-so, yf, H]) cube([L + 2*so, W + so - yf, cover_height]);
        hull() {                                      // inside, sloped so it prints without support
          translate([-skirt_gap, yf + t, H + 12.5]) cube([L + 2*skirt_gap, W + skirt_gap - yf - t, cover_height - 12.5 - 12.5]);
          translate([ox, oy0, top - 3 - e]) cube([L - 2*ox, oy1 - oy0, e]);
          translate([glass + 3, yf + t, H + 3]) cube([L - 2*glass - 6, W - glass - 3 - yf - t, e]);
        }
        translate([glass + 3, yf + t, H - 1]) cube([L - 2*glass - 6, W - glass - 3 - yf - t, 9]);
        hull() { translate([ox, oy0, top - 3 - e]) cube([L - 2*ox, oy1 - oy0, e]); translate([ox - 3, oy0 - 3, top]) cube([L - 2*ox + 6, oy1 - oy0 + 6, 1]); }
      }
      difference() {                                  // edge outside the glass
        translate([-so, yf, H - skirt]) cube([L + 2*so, W + so - yf, skirt + e]);
        translate([-skirt_gap, yf - 1, H - skirt - 1]) cube([L + 2*skirt_gap, W + skirt_gap - yf + 1, skirt + 1 + 2*e]);
      }
      difference() {                                  // skirt inside the glass
        translate([glass + 0.6, yf, H - 7]) cube([L - 2*glass - 1.2, W - glass - 0.6 - yf, 7 + e]);
        translate([glass + 3, yf + t, H - 8]) cube([L - 2*glass - 6, W - glass - 3 - yf - t, 20]);
      }
      for (j = [1:nc-1]) translate([glass + 1 + j*cw, 0, 0]) difference() {     // arches between the chambers
        union() {
          translate([-2.2, yf + 1, H]) cube([4.4, W + so - yf - 2, cover_height - 3]);
          translate([-2.2, yf + 1, H - 7]) cube([4.4, W - glass - 1.6 - yf, 8]);
        }
        translate([-5, 0, 0]) rotate([90, 0, 90]) linear_extrude(10) polygon([[oy0 - 1, top + 2 - 1], [(oy0 + oy1)/2, top - 3 - (oy1 - oy0)/2], [oy1 + 1, top + 1]]);
      }
      for (j = [1:1:nx-1]) translate([j*sw - 13, W - 8.4, H]) cube([26, 8 + so - 0.6, cover_height - 3]);
    }
    hinge_bar() { lean(); circle(r=hr + 2.8, $fn=64); }     // the open lid leans here, and its lip turns in this hollow
    for (j = [1:1:nx-1]) translate([j*sw, W - 4.6, H - 8]) linear_extrude(30) offset(0.15) bow();     // open below: push the keys in before the frame goes on the glass
    for (x = [32, L - 32]) translate([x - 9, W - 10, H + 14]) cube([18, 12 + so, 12]);                    // cables and air hose
    if (back_vents) for (x = [10 : 6 : L - 12]) if (back_free(x)) translate([x, W - 9, H + 11]) cube([2.6, 10 + so, 22]);      // dry air in at the bottom, damp air out at the top
    translate([kx(floor(nx/2), 0.5) - 9, yf - 1, H + 7]) cube([18, 6, 10]);
    if (food_ok) translate([ftx, yf - 1, z0 + 16]) rotate([-90, 0, 0]) cylinder(d=8, h=12);
  }
}
ox = glass + 4;  oy0 = fy + 4.4;  oy1 = W - glass - 5.2;    // cassette opening
module bow() polygon([[-9, -2.8], [0, -1.3], [9, -2.8], [9, 2.8], [0, 1.3], [-9, 2.8]]);
module fingers(i) difference() {
  union() {
  for (q = fk) translate([kx(i, q) - 7, 0, 0]) hull() {
    translate([0, yp, zp]) rotate([0, 90, 0]) cylinder(r=hr, h=14);
    translate([0, yf - e, top - 2*hr - 5]) cube([14, 1, 2*hr + 5 - 3]);
    translate([0, yf - e, top - 2*hr]) cube([14, 1, 2*hr - 1.3]);
  }
  for (q = fk) translate([kx(i, q) - 7, 0, 0]) hinge_bar(14) difference() {      // flat top, level with the lid
    polygon([[-4.4, hr], [-4.4, hr - 1.2], [-3, 0], [0, -2], [hr + 0.4, -5], [hr + 1, -5], [hr + 3.2, -1], [hr + 3.2, hr]]);
    difference() { lean(); circle(r=hr + 2, $fn=64); }
  }
  }
  translate([-so - 1, yp, zp]) rotate([0, 90, 0]) cylinder(d=rod + 0.4, h=L + 2*so + 2);
}
module frame_full(i) { frame(i); fingers(i); }
module panel(i, dent = true) intersection() {                      // lift-off strip above the cassettes
  translate([i*sw + (i > 0 ? 0.15 : 0), 0, 0]) cube([sw - (i > 0 ? 0.15 : 0) - (i < nx-1 ? 0.15 : 0), W, top]);
  difference() {
    hull() {
      translate([ox + gap, oy0 + gap, top - 3]) cube([L - 2*ox - 2*gap, oy1 - oy0 - 2*gap, e]);
      translate([ox - 3 + gap, oy0 - 3 + gap, top - e]) cube([L - 2*ox + 6 - 2*gap, oy1 - oy0 + 6 - 2*gap, e]);
    }
    if (dent) translate([kx(i, 0.5), oy1 - 9, top + 14]) scale([1.3, 1, 1]) sphere(r=16.4);       // finger dent
    if (dent) translate([kx(i, 0.5) - 12, oy1 - 1, top - 5]) cube([24, 10, 10]);
  }
}

// ---------- optional: back panel with plant pots. Only above the filter blocks and the sponge, never above heater or pump ----------
ppw = plant_pot_width;  pps = ppw + 5;                         // pot, distance from pot to pot
ppn = max(1, floor((bw - 5)/pps));                             // pots above one cassette
py0 = oy0 + 5.6;  py1 = oy1 - 3.3;                             // pot, front and back
pyb = fy + (filter_depth - bd)/2 + 12 + 1.2;                   // its lower part passes behind the cassette handle
pzs = glass + ctop + 1.2;                                      // above the handle
pzb = max(glass + hw - level_range - 5, glass + hw - 55 + 5);  // the bottom is under water, also at the lowest lever position
function pot_all() = [for (k = [0:nc-3], n = [0:ppn-1]) glass + 1 + (nc-1-k)*cw + cw/2 + (n - (ppn-1)/2)*pps];      // centres
function pot_x(i) = [for (x = pot_all()) if (x - ppw/2 - 3 >= max(i*sw, ox) && x + ppw/2 + 3 <= min((i+1)*sw, L - ox)) x];
pot_n = [for (i = [0:nx-1]) len(pot_x(i))];
plant_ok = py1 - pyb >= 22 && max(pot_n) > 0;
module pot_sq(g, y0 = py0) translate([-ppw/2 + g, y0 + g]) offset(4 - min(g, 2)) offset(-4 + min(g, 2)) square([ppw - 2*g, py1 - y0 - 2*g]);
module plant_panel(i) difference() {
  union() {
    panel(i, false);
    for (x = pot_x(i)) translate([x, 0, top - 8]) linear_extrude(6) pot_sq(-1.9);       // collar, makes the panel stiff
  }
  for (x = pot_x(i)) translate([x, 0, top - 9]) linear_extrude(12) pot_sq(-0.3);
}
module pot_shape(g, zb) {
  st = pyb - py0;
  hull() { translate([0, 0, pzs + st]) linear_extrude(top + 3 - pzs - st) pot_sq(g); translate([0, 0, pzs]) linear_extrude(e) pot_sq(g, pyb); }
  hull() { translate([0, 0, pzs]) linear_extrude(e) pot_sq(g, pyb); translate([0, 0, zb]) linear_extrude(e) pot_sq(g + 1.2, pyb); }
}
module pot_rim() hull() { translate([0, 0, top + 0.05]) linear_extrude(1) pot_sq(-2); translate([0, 0, top + 1.85]) linear_extrude(e) pot_sq(-1.2); }
module plant_pot() difference() {                              // printed upside down
  union() { intersection() { pot_shape(0, pzb); translate([-100, 0, 0]) cube([200, W, top + 1.86]); } pot_rim(); }
  pot_shape(1.4, pzb + 1.6);
  for (x = [-2:2]) translate([x*5.2 - 1.2, pyb - 5, pzb + 4]) cube([2.4, 60, pzs - pzb - 22]);                         // slots for water and roots
  for (y = [pyb + 6 : 5.2 : py1 - 7]) translate([-50, y, pzb + 4]) cube([100, 2.4, pzs - pzb - 22]);
  for (x = [-2:2]) translate([x*5.2 - 1.2, pyb + 5, pzb - 1]) cube([2.4, py1 - pyb - 10, 4]);
}
module plant_hole_cover() {                                    // for a hole without a plant. Printed upside down
  pot_rim();
  difference() { translate([0, 0, top - 5]) linear_extrude(5.1) pot_sq(0.1); translate([0, 0, top - 6]) linear_extrude(6) pot_sq(1.7); }
}
module at_pots() for (i = [0:nx-1], x = pot_x(i)) translate([x, 0, 0]) children();
module plant_dummy() translate([0, (pyb + py1)/2, top - 6]) for (q = [0 : 51 : 359]) rotate(q) { rotate([0, 14 + q/30, 0]) { cylinder(d=1.8, h=46 + q/18); translate([0, 0, 46 + q/18]) rotate([0, 38, 0]) scale([0.22, 0.62, 1]) sphere(r=13); } }      // only for the picture

module key() linear_extrude(20) offset(-0.05) bow();

// ---------- bottom plate: a flat tray under the tank. Its rim covers the lower edge of the glass ----------
bf = 4;  by = ceil((W + 2*so)/print_y);  bsd = W/by;                // floor thickness, rows
module bottom_keys_at(g = 0) { for (j = [1:1:nx-1], r = [0:by-1], q = bsd > 130 ? [0.25, 0.75] : [0.5]) translate([j*sw, (r + q)*bsd, 0]) rotate(0) children();
  for (i = [0:nx-1], r = [1:1:by-1], q = [0.25, 0.75]) translate([(i + q)*sw, r*bsd, 0]) rotate(90) children(); }
module bottom(i, r) intersection() {
  translate([xa(i), r > 0 ? r*bsd + 0.1 : -so, -50]) cube([xb(i) - xa(i), (r < by-1 ? (r+1)*bsd - 0.1 : W + so) - (r > 0 ? r*bsd + 0.1 : -so), 200]);
  translate([0, 0, -mat - bf]) difference() {
    translate([0, 0, 10]) intersection() { corners(); translate([-50, -50, -10]) cube([L + 100, W + 100, bf + mat + bottom_rim]); }
    translate([-skirt_gap, -skirt_gap, bf]) cube([L + 2*skirt_gap, W + 2*skirt_gap, 200]);
    bottom_keys_at() translate([0, 0, 0.8]) linear_extrude(10) offset(0.15) bow();             // keys go in from above
  }
}
module bottom_key() linear_extrude(bf - 1) offset(-0.05) bow();
module bottom_keys() bottom_keys_at() translate([0, 0, -mat - bf + 0.8]) bottom_key();
module mat_dummy() translate([0, 0, -mat]) cube([L, W, mat]);
if (bottom_plate) echo(str("Bottom plate: bottom ", nx, " x ", by, " rows, bottom_key ", (nx-1)*by*(bsd > 130 ? 2 : 1) + 2*nx*(by-1), ". Foam mat ", L, " x ", W, " x ", mat));

// ---------- lift-out cassette with removable blocks. Modelled standing, printed lying on its back ----------
function headroom(l) = l == nb-1 ? ctop - (hw - 55) : 30;       // open part above the blocks
module slots(w, h, y, d) {                           // rows of slots in the big faces
  n = max(1, round(h / 34));
  for (r = [0:n-1], x = [7 : 5 : w - 8]) translate([x, y, 6 + r*(h - 6)/n]) cube([2.4, d, (h - 6)/n - 6]);
}
function tabs(m) = m < 40 ? [m/2] : [m*0.25, m*0.75];
// Grilles and the pump cover slide down in two slanted grooves. Pull them up by the tab.
sl = 1.8;  sg = 0.4;                                 // lip that holds the grille, play
module groove(d, h) for (m = [0, 1]) translate([m*bw, 0, 0]) mirror([m, 0, 0]) linear_extrude(h) {
  polygon([[0, d], [1.8 + sl, d], [1.8, d - sl], [1.8, d - 3.1], [3.2, d - 3.1], [1.8, d - 4.5], [0, d - 4.5]]);
}
module slide(d, z0, z1, tab=true, click=0) {         // the plate, from z0 to z1
  module p(g) translate([0, d, 0]) polygon([[1.8 + sl + sg + g, 0], [1.8 + sg + g, -sl], [1.8 + sg + g, -2.7], [bw - 1.8 - sg - g, -2.7], [bw - 1.8 - sg - g, -sl], [bw - 1.8 - sl - sg - g, 0]]);
  hull() { translate([0, 0, z0]) linear_extrude(e) p(1); translate([0, 0, z0 + 4]) linear_extrude(z1 - z0 - 4) p(0); }
  if (tab) difference() {
    hull() for (x = [bw/2 - 12, bw/2 + 12]) { translate([x - 2, d - 2.7, z1 - 1]) cube([4, 2.7, 1]); translate([x, d - 2.7, z1 + 9]) rotate([-90, 0, 0]) cylinder(r=2, h=2.7); }
    translate([bw/2 - 9, d - 5, z1 + 1.5]) cube([18, 8, 5]);
  }
  if (click > 0) for (x = [bw/2 - 14, bw/2 + 14]) translate([x - 4, d - 2.7, click - 1.4]) rotate([0, 90, 0]) cylinder(r=0.9, h=8, $fn=4);   // clicks in under the shelf
}
module cassette(l) {
  hd = headroom(l);  mh = ch - hd;  lid = 2.2;
  difference() {
    union() {
      difference() {
        cube([bw, bd, l == nb-1 ? ch - 18 : ch]);
        translate([1.8, 1.8, 2]) cube([bw - 3.6, bd, mh - 4]);                  // blocks go here
        translate([1.8, bd - 3.1, 2]) cube([bw - 3.6, bd, ch]);                 // room for the grille
        translate([1.8, 1.8, mh]) cube([bw - 3.6, bd, ch]);                     // open head
        translate([-1, 6, mh + 2]) cube([bw + 2, bd, ch]);
      }
      groove(bd, mh + 2);
      for (c = [1:1:cols-1]) translate([c*bw/cols - 0.9, 1, 1]) cube([1.8, bd - lid - 8, mh - 2]);
      // handle
      if (l == nb-1) let(w = min(52, bw)) translate([bw/2 - w/2, 0, ch - 19]) difference() { cube([w, 12, 19]); translate([7, -1, -4]) cube([w - 14, 14, 17]); }
      translate([0, 0, ch - 22]) cube([bw, 12, 4]);
      if (l < nb-1) translate([0, 0, ch - 20]) cube([bw, 3, 20]);
      if (l > 0) for (x = [bw*0.25, bw*0.75]) translate([x, 0, 0]) hook(0);
    }
    if (l < nb-1) for (x = [bw*0.25, bw*0.75]) translate([x, 0, ch]) hook(0.3);
    for (x = [5 : 5 : bw - 6], y = [5 : 5 : bd - 9]) { translate([x, y, -1]) cube([2.6, 2.6, 3.2]); translate([x, y, mh - 2.2]) cube([2.6, 2.6, 4]); }     // water goes up through the blocks
    translate([0, -1, 0]) slots(bw, mh, 0, 3);
    for (x = [7 : 5 : bw - 8]) translate([x, -1, mh + 6]) cube([2.4, 4, ch - 22 - mh - 12]);
  }
}
module hook(g) { translate([-4 - g, -g, -8 - g]) cube([8 + 2*g, 3 + 3*g, 8 + 2*g]); translate([-8 - g, -g, -12 - g]) cube([16 + 2*g, 3 + 3*g, 5 + 2*g]); }
module cassette_front(l) {                           // grille, slides out upwards to change the blocks
  mh = ch - headroom(l);
  difference() { slide(bd, 2.3, mh + 2, true, mh - 2); slots(bw, mh, bd - 4, 6); }
}

// ---------- optional: cassette with a box for plant food ----------
// The dosing pump sucks the food up through a thin tube. Fill the lower part with gravel: it filters, and its weight keeps the cassette down.
module food_cassette() {
  lid = 2.2;  hl = nb > 1;
  difference() {
    union() {
      difference() {
        cube([bw, bd, ch - 18]);
        translate([1.8, bd - 3.1, 2]) cube([bw - 3.6, bd, ch]);
        translate([1.8, 1.8, 2]) cube([bw - 3.6, bd, fmh - 4]);                 // gravel or rings
        translate([1.8, 1.8, fmh]) cube([bw - 3.6, bd, ch]);
        translate([-1, 6, fmh + 2]) cube([bw + 2, bd, ch]);
      }
      groove(bd, fmh + 0.9);
      translate([0, 1.8 + 0.3 + fbd + 0.4, fmh - 1]) cube([bw, 1.6, 1.9]);      // low edge that keeps the box in. Lift the box over it
      translate([bw/2 - 19, 0, ch - 19]) difference() { cube([38, 12, 19]); translate([6, -1, -4]) cube([26, 14, 17]); }
      translate([0, 0, ch - 22]) cube([bw, 20, 4]);                             // the box cannot float up past this
      if (hl) for (x = [bw*0.25, bw*0.75]) translate([x, 0, 0]) hook(0);
    }
    for (x = [5 : 5 : bw - 6], y = [5 : 5 : bd - 9]) translate([x, y, -1]) cube([2.6, 2.6, 3.2]);
    n = floor((bw - 8)/9);  for (k = [0:n-1]) translate([4 + k*(bw - 8)/n + 1, 1.8 + fbd + 3.4, fmh - 3]) cube([(bw - 8)/n - 2, bd - lid - 7 - fbd - 1, 7]);      // water passes behind the box
    translate([0, -1, 0]) slots(bw, fmh, 0, 3);
    for (x = [8, bw - 8]) translate([x, 14, ch - 23]) cylinder(d=9, h=6);       // left: tube, right: refill
  }
}
module food_grille() difference() { slide(bd, 2.3, fmh + 2, true, fmh - 2); slots(bw, fmh, bd - 4, 6); }
module in_food() translate([2.1, 2.1, fmh]) children();
module food_box() difference() {             // print standing up, 5 walls. Must be watertight
  linear_extrude(fbh - 2) offset(2) offset(-2) square([fbw, fbd]);
  translate([0, 0, 2.4]) linear_extrude(fbh) offset(1) offset(-3) square([fbw, fbd]);
}
module food_lid() difference() {             // press it on. Printed upside down
  union() { translate([0, 0, fbh - 2]) linear_extrude(2) offset(2) offset(-2) square([fbw, fbd]); translate([0, 0, fbh - 6]) linear_extrude(4 + e) difference() { offset(1) offset(-3.2) square([fbw, fbd]); offset(1) offset(-4.8) square([fbw, fbd]); } }
  translate([8 - 2.1, 14 - 2.1, fbh - 7]) cylinder(d=5.6, h=10);  translate([bw - 8 - 2.1, 14 - 2.1, fbh - 7]) cylinder(d=8, h=10);
}
module food_all() { color("silver") food_cassette(); color("gainsboro") food_grille(); in_food() { color("seagreen") food_box(); color("crimson") food_lid(); } }

// ---------- optional: protein skimmer for salt water. It stands in the heater compartment ----------
// Air bubbles carry waste up the column. The foam climbs through the neck and falls into the cup.
module sq(a, h, z = 0) translate([(sk - a)/2, (sk - a)/2, z]) linear_extrude(h) offset(2) offset(-2) square(a);
module skimmer_whole() {
  m = sk/2;  z1 = skh - 24;  z0t = z1 - (sk - cod)/2 - 1;          // collar, start of the taper
  difference() {
    union() { sq(sk, z0t); hull() { sq(sk, e, z0t - e); translate([m, m, z1]) cylinder(d=cod, h=e); } translate([m, m, z1]) cylinder(d=cod, h=24, $fn=64); }
    sq(sk - 2*skw, z0t + 1, -1);
    hull() { sq(sk - 2*skw, e, z0t); translate([m, m, z1]) cylinder(d=nod + 0.7, h=e, $fn=64); }
    translate([m, m, z1 - e]) cylinder(d=nod + 0.7, h=40, $fn=64);
    for (a = [0:3], x = [-12, 0, 12]) translate([m, m, 0]) rotate(a*90) translate([x - 4, sk/2 - 4, -1]) cube([8, 8, 13]);       // water in, and the air tube
    for (x = [m - 9, m + 9]) translate([x, -1, 42]) rotate([-90, 0, 0]) cylinder(d=2.2, h=sk + 2, $fn=16);                        // pins above the air stone, 1.75 mm filament
    for (y = [8 : 4 : sk - 10], z = [0 : 1]) translate([-1, y, skh*0.5 + 14 + z*13]) cube([skw + 2, 2, 10]);                       // cleaned water out, towards the heater
  }
  for (a = [0:2]) translate([m, m, z1 + 4]) rotate(a*120 + 30) translate([(nod + 0.7)/2 - 0.42, -0.6, 0]) cube([1, 1.2, 19]);       // ribs that hold the neck
}
module skimmer_body(s) {                     // sections push onto each other
  intersection() { skimmer_whole(); translate([-1, -1, s*sks]) cube([sk + 2, sk + 2, sks]); }
  if (s < skn - 1) difference() {
    union() { sq(sk - 1, 8, (s+1)*sks - 8); sq(sk - 2*skw - 0.5, 8, (s+1)*sks - 1); }
    hull() { sq(sk - 2*skw, e, (s+1)*sks - 8 - e); sq(sk - 2*skw - 3.3, e, (s+1)*sks - 5.5); }
    sq(sk - 2*skw - 3.3, 20, (s+1)*sks - 6);
  }
}
module skimmer_neck() difference() { cylinder(d=nod, h=46, $fn=64); translate([0, 0, -1]) cylinder(d=nid, h=50, $fn=64); }      // slide it up or down to set the foam
module cup_shape(o, z, h) translate([-cuw + sk/2 + o, -sk/2 + o, z]) linear_extrude(h) offset(4) offset(-4) square([cuw - 2*o, sk - 2*o]);
module skimmer_cup() difference() {          // stands on the collar, lifts off for emptying
  union() { difference() { cup_shape(0, 0, cuh); cup_shape(1.6, 2, cuh); } cylinder(d=nod + 4.2, h=22, $fn=64); }
  translate([0, 0, -1]) cylinder(d=nod + 0.8, h=40, $fn=64);
}
module skimmer_lid() difference() {
  union() { cup_shape(0, cuh, 2); difference() { cup_shape(1.9, cuh - 4, 4 + e); cup_shape(3.3, cuh - 5, 5); } }
  for (x = [-3:3]) translate([x*4 - 1, sk/2 - 14, cuh - 1]) cube([2, 8, 5]);                                                      // air out
}
module at_skimmer() at_filter(nc-2) translate([skx, (filter_depth - sk)/2, skz]) children();
module at_cup() at_skimmer() translate([sk/2, sk/2, skh]) children();
module skimmer_all() { color("lightgray") at_skimmer() for (s = [0:skn-1]) skimmer_body(s); color("lightcyan", 0.6) at_cup() translate([0, 0, -19]) skimmer_neck(); color("white", 0.6) at_cup() { skimmer_cup(); skimmer_lid(); } }

// ---------- optional: tray for a small round air pump. It hangs in the arches of the back frame ----------
apr = air_pump[1]/2 + 1;  apw = 2.2;                          // room for a thin foam strip, wall
apm = (oy0 + oy1)/2;  apv = top - 3 - (oy1 - oy0)/2;          // middle and lowest point of the arches
apl = cw - 4.4 - 1.2;  apz = top - 3 - 2 - apr;               // length of the tray, middle of the pump
apb = apz - apr*1.05 - apw;                                   // underside, must stay above the cassette handles
air_ok = nc >= 5 && air_pump[0] + 4 <= apl - 2*apw && apb >= 5 + ctop + 0.5 && 2*(apr + apw) <= oy1 - oy0 - 2;
module at_air_tray() translate([glass + 1 + floor(nc/2)*cw + 2.2 + 0.6, apm, 0]) children();
module air_pump_tray() {
  ho = apr + apw;  c = ho*0.55;
  module out(g) polygon([[-c + g*0.4, apb + g], [c - g*0.4, apb + g], [ho - g, apb + ho - c + g*0.4], [ho - g, apz + 2], [-ho + g, apz + 2], [-ho + g, apb + ho - c + g*0.4]]);
  module vee(u) intersection() {                                 // same slope as the arches
    polygon([[0, apv + 0.3 + u], [(oy1 - oy0)/2 + 1, top + 1.3 + u], [-(oy1 - oy0)/2 - 1, top + 1.3 + u]]);
    translate([-ho, apv]) square([2*ho, apz + 9 - apv]);
  }
  difference() {
  union() {
    rotate([90, 0, 90]) linear_extrude(apl) out(0);
    for (m = [0, 1]) translate([m*apl, 0, 0]) mirror([m, 0, 0]) hull() {       // ears rest on the arches
      rotate([90, 0, 90]) linear_extrude(apw) vee(0);
      translate([-5.4, 0, 0]) rotate([90, 0, 90]) linear_extrude(e) vee(5.4);
    }
  }
  translate([apw, 0, 0]) rotate([90, 0, 90]) linear_extrude(apl - 2*apw) union() { out(apw); translate([-ho + apw, apz]) square([2*ho - 2*apw, 30]); }
  translate([-10, -5, apv - 3]) cube([apl + 20, 10, 40]);        // hose and cable
  for (x = [0.25, 0.5, 0.75]) translate([x*apl, 0, apb - 1]) cylinder(d=3, h=10);         // no water stays inside
  }
}

// ---------- auto feeder: the motor turns the whole food tube ----------
// The food hole rests at the top, so damp air stays out. In every turn the measuring chamber fills
// at the bottom and empties when its hole passes the bottom. Slide the tube left and lift it out to refill.
tray_screws = [[tx + 6, -14], [tx + 6, 14], [xm + 14, -16], [xm + 14, 16]];
module along(x) translate([x, fyc, z0 + sh]) rotate([0, 90, 0]) children();
module star(r) for (a = [0, 30, 60]) rotate(a) square(r*sqrt(2), center=true);
module feeder_tray() difference() {
  union() {
    difference() {
      translate([tx, fyc - 23, z0]) cube([tl, 46, top - z0]);
      translate([tx + 1.8, fyc - 21.2, z0 + 2.4]) cube([xm - 3 - tx - 1.8, 42.4, 60]);
      translate([xm, fyc - 21.8, z0 + 2.4]) cube([80, 43.6, 60]);                  // room for the motor, open at the end
      translate([xm - 4, fyc - 21.2, z0 + sh + 1]) cube([20, 42.4, 60]);
    }
    for (x = [d0 + 9, dx - 13]) translate([x, fyc - 22, z0 + 1]) cube([5, 44, sh + 5.9 - 1]);     // the tube clicks into these
    for (p = tray_screws) translate([p[0], fyc + p[1], z0]) cylinder(d=7, h=8);
    translate([dx - 8 - 3, fyc - 22, z0 + 1]) cube([d1 - dx + 13, 44, 7]);            // funnel
  }
  along(tx + 2) cylinder(r=dr + 0.35, h=xm - 3 - tx - 2 - 0.01, $fn=90);
  hull() { translate([dx - 7, fyc - 7, z0 - 1]) cube([14, 14, 1]); translate([dx - 9, fyc - 19, z0 + 8.1]) cube([19, 38, 1]); }
  along(xm - 4) cylinder(r=8.3, h=6);
  for (s = [-1, 1]) translate([xm - 4, fyc + 17.5*s, z0 + sh - 8]) rotate([0, 90, 0]) cylinder(d=3.4, h=6);
  for (p = tray_screws) translate([p[0], fyc + p[1], z0 - 1]) cylinder(d=2.7, h=8);
}
function ri_pt(r, a) = [r*cos(a), r*sin(a)];
// thread for the dose dial: one turn moves it 4 mm
module thread(r, h) linear_extrude(h, twist=-90*h, slices=ceil(h*10))
  polygon([for (q = [0 : 6 : 354]) let(m = r + 1.2*(1 - abs(q - 180)/180)) [m*cos(q), m*sin(q)]]);
function dose_gap(k) = 2.6 + 0.8*(k - 1);    // width of the measuring chamber and outlet at dial number k
module feeder_drum() along(d0) difference() {     // print it in clear plastic
  ri = dr - 1.8;  rb = dr - 3.9;  h = d1 - d0;  a = h - 10;    // a: start of the measuring chamber
  union() {
    difference() {
      cylinder(r=dr, h=h, $fn=90);
      translate([0, 0, -1]) cylinder(r=ri, h=a - 1.6 + 1, $fn=90);
      translate([0, 0, a]) cylinder(r=rb, h=20, $fn=90);
      translate([0, 0, a + 2.4]) thread(rb, 12);
      translate([0, 0, 3]) rotate_extrude($fn=90) translate([ri, 0]) circle(r=0.7, $fn=4);        // the cap clicks in here
    }
    translate([0, 0, a - 1]) cylinder(r=11.5, h=h - a + 1);
    // two spiral fins push the food to the measuring chamber. The slope on one side prints without support
    translate([0, 0, 7]) for (q = [0, 180]) rotate(q - 40 + 270) linear_extrude(a - 1.6 - 7 + 0.01, twist=270, slices=90)
      polygon([[(ri + 0.5)*cos(-6), (ri + 0.5)*sin(-6)], [(ri - 4.5)*cos(-3), (ri - 4.5)*sin(-3)], ri_pt(ri - 4.5, 1), ri_pt(ri - 2.2, 14), ri_pt(ri + 0.5, 27)]);
  }
  translate([rb - 4.6, -6, a - 3]) cube([4.6, 12, 3.01]);                                  // food enters here, at the bottom
  translate([-dr - 1, -6, a]) cube([6, 12, 6]);                                       // and leaves here
  flap_plate(0.25, 0);                                                                // seat of the outlet flap
  rotate(180 + fa) { translate([fr, 0, a - 1.4]) cylinder(d=1.15, h=20, $fn=24);          // 1 mm wire, pushed in from the motor end
    hull() for (x = [fr, fr + 4]) translate([x, 0, a + 0.2]) cylinder(r=1.35, h=8.05); }
  translate([0, 0, h - 6.8]) linear_extrude(8) star(5.4 + 0.25);
  translate([dr - 4.3, 0, h]) rotate([45, 0, 0]) translate([0, -0.8, -0.8]) cube([5, 1.6, 1.6]);   // mark for the dial
}
// Outlet flap on a 1 mm wire. It lies closed while the outlet is on top and falls open when the outlet turns down.
// The wire is on the side that goes first, so the flap is pulled along and cannot get caught
fa = 26;  fr = dr - 1.05;                    // place of the wire: angle from the outlet, distance from the centre
flap_open = 0;
module flap_plate(c, o) let(a = d1 - d0 - 10, q0 = 180 - 25 - c*3, q1 = 180 + fa) translate([0, 0, a - 1.4 - c + o]) 
  linear_extrude(9.4 + 2*c - 2*o) polygon([for (q = [0 : 24]) let(w = q0 + (q1 - q0)*q/24) (dr + (c > 0 ? 2 : 0))*[cos(w), sin(w)],
                                 for (q = [24 : -1 : 0]) let(w = q0 + (q1 - q0)*q/24) (dr - 1.6 + (c > 0 ? 0 : 0.1))*[cos(w), sin(w)]]);
module outlet_flap() along(d0) rotate(180 + fa) translate([fr, 0, 0]) rotate(flap_open) translate([-fr, 0, 0]) rotate(-180 - fa) let(a = d1 - d0 - 10) difference() {
  union() { flap_plate(0, 0); rotate(180 + fa) translate([fr, 0, a + 0.5]) cylinder(r=1.05, h=7.5, $fn=32); }
  rotate(180 + fa) { translate([fr, 0, a - 5]) cylinder(d=1.3, h=30, $fn=24); translate([fr - 1.3, -1.3, a - 5]) cube([4, 5, 5.5]); }
}
// Screw this into the motor end of the food tube until it stops, then turn it back to a number at the mark.
// 1 gives the least food, 5 the most. Turn it with a pen tip in one of the small holes
module dose_dial() along(d0) translate([0, 0, d1 - d0 - 10 + dose_gap(dose_set)]) rotate((dose_set - 1)*72) difference() {
  intersection() {
    rotate(dial0) thread(dr - 3.9 - 0.2, 4);
    union() { cylinder(r1=dr - 4.1, r2=dr - 2.1, h=2, $fn=90); translate([0, 0, 1.99]) cylinder(r=dr, h=3); }
  }
  translate([0, 0, -1]) cylinder(r=11.5 + 0.25, h=9, $fn=90);
  for (k = [1 : 5]) rotate(-(k - 1)*72) {
    translate([13.8, 0, 3.4]) rotate(-90) linear_extrude(2) text(str(k), size=3.4, font="Liberation Sans:style=Bold", halign="center", valign="center");
    rotate(-36) translate([13.8, 0, 1.4]) cylinder(d=2.6, h=5);
  }
}
dial0 = (dose_gap(1) - 2.4)*90;
module drum_cap() along(d0) difference() {
  union() {
    translate([0, 0, -8]) cylinder(r=dr, h=7.9, $fn=90);
    difference() {
      union() { translate([0, 0, -1]) cylinder(r=dr - 1.8 - 0.2, h=6.5, $fn=90); translate([0, 0, 3]) rotate_extrude($fn=90) translate([dr - 2.1, 0]) circle(r=0.6, $fn=4); }
      for (q = [0 : 60 : 150]) rotate(q) translate([-30, -0.8, 0.5]) cube([60, 1.6, 10]);          // springy
    }
  }
  translate([0, 0, -5]) cylinder(r1=5, r2=dr - 3.4, h=10.51, $fn=90);                 // sloped, so no food stays in the cap
  translate([-7, -1.5, -9]) cube([14, 3, 2.2]);                                      // turn it with a coin
}
module feeder_drive() along(xm - 12) difference() {
  union() { cylinder(r=7.6, h=10); translate([0, 0, -6]) linear_extrude(6.1) star(5.4); }
  translate([0, 0, 0.6]) intersection() { cylinder(d=5.3, h=20); translate([-1.65, -5, 0]) cube([3.3, 10, 20]); }
}
module motor_cover() difference() {
  x0 = d1 + 1.2;  w = tx + tl - x0;
  union() {
    intersection() { along(x0) cylinder(r=dr, h=w, $fn=90); translate([0, 0, top]) cube([L, W, 40]); }
    translate([x0, fyc - 21.2 + 0.3, top - 6]) cube([w - 2, 42.4 - 0.6, 6.01]);
    translate([x0, fyc - 23, top]) cube([w, 46, 1.6]);
  }
  difference() {
    intersection() { along(x0 + 1.6) cylinder(r=dr - 1.8, h=w - 3.2, $fn=90); translate([0, 0, top - 7]) cube([L, W, 47]); }
    for (m = [0, 1]) translate([x0 + 1.6 + m*(w - 3.2), 0, top + 2]) rotate([0, m ? -45 : 45, 0]) translate([-20, 0, 0]) cube([20, W, 40]);
  }
  translate([x0 + 1.6, fyc - 19.2, top - 7]) cube([w - 5.2, 38.4, 7.1]);
  translate([x0 - 1, fyc - 18.2, top - 7]) cube([20, 36.4, 7.1]);
}

// ---------- back filter ----------
// Water: in at the top right, down and up through the chambers, pump cassette at the left end.
// The feeder is on the left, so food does not fall next to the intake.
function media(k) = k < nc-2;
module openings(k) {
  o = filter_depth;
  for (s = [0, 1]) let(j = s ? k : k-1) if (j >= 0 && j < nc-1)
    translate([s ? cw-12 : -1, 10, j % 2 == 0 ? 4 : hw-50]) cube([13, o-20, j % 2 == 0 ? seat-13 : 40]);
  if (k == 0) for (x = [14 : 5 : cw-17]) translate([x, -4, hw-42]) cube([3, 12, 46]);       // fish-safe slots
  if (k == 0 && low_ok) for (x = [-3 : 3]) translate([cw/2 + x*min(8, (cw - 24)/7) - 1.5, -4, low_inlet]) cube([3, 12, 8]);      // bottom inlet
  if (k == nc-1) {                               // hole for the spout, open at the top so it prints without support
    translate([cw/2, -1, oz]) oval(ow + 1, oh + 0.8, t + 2);
    translate([cw/2 - ow/2 - 0.5, -1, oz]) cube([ow + 1, t + 2, 60]);
  }
}
// Water level lever: a gate slides on the front of the intake. Water flows over its top edge.
gate_h = 46;  gate_y = -2.3;  gate_t = 2.4;
module rails(a, b, t0 = hw - 27.5) {
  translate([6, -2.2, a]) cube([cw - 12, 2.2 + e, b - a]);
  for (m = [0, 1]) translate([m*cw, 0, 0]) mirror([m, 0, 0]) {
    translate([4, -7, a]) cube([3.6, 7 + e, b - a]);
    translate([4, -7, a]) cube([6.4, 1.9, b - a]);
    intersection() {                              // teeth every 5 mm
      translate([0, -10, a]) cube([20, 12, b - a]);
      for (z = [t0 : 5 : hf - 3]) translate([7.5, -5.2, z]) rotate([-90, 0, 0]) cylinder(r=1, h=3.1, $fn=4);
    }
  }
}
module level_gate() {                             // z = 0 is the bottom edge. Printed flat
  g = 7.6 + gap;  w = cw - 2*g;  hh = H - glass - 5 - (hw - level_range - gate_h);
  difference() {
    union() {
      translate([g + 0.7, gate_y - gate_t, 0]) cube([w - 1.4, gate_t - 0.15, gate_h]);
      for (m = [0, 1]) translate([m*cw, 0, 0]) mirror([m, 0, 0]) {
        translate([g + 0.7, gate_y - gate_t, 0]) cube([4.6, gate_t - 0.15, hh]);
        translate([g + 0.9, gate_y - 0.15, tooth]) rotate([90, 0, 0]) cylinder(r=1.5, h=gate_t - 0.15, $fn=4);
      }
      translate([g + 0.7, gate_y - gate_t, hh - 8]) cube([w - 1.4, gate_t - 0.15, 8]);
      translate([cw/2 - 16, gate_y - gate_t - 3, hh - 8]) cube([32, gate_t + 2.8, 8]);     // finger bar
    }
    for (m = [0, 1]) translate([m*cw, 0, 0]) mirror([m, 0, 0]) translate([g + 3, gate_y - 5, gate_h + 1]) cube([1.2, 10, 30]);  // makes the click springy
  }
}
// Bottom inlet: takes in dirt near the gravel. Slide it down to close it. It is small on purpose,
// so most of the water still comes over the lever and the lever still sets the water level.
module inlet_shutter() {
  g = 7.6 + gap;  w = cw - 2*g;  hh = 40;
  difference() {
    union() {
      translate([g + 0.7, gate_y - gate_t, 0]) cube([w - 1.4, gate_t - 0.15, 14]);
      for (m = [0, 1]) translate([m*cw, 0, 0]) mirror([m, 0, 0]) {
        translate([g + 0.7, gate_y - gate_t, 0]) cube([4.6, gate_t - 0.15, hh]);
        translate([g + 0.9, gate_y - 0.15, 24]) rotate([90, 0, 0]) cylinder(r=1.5, h=gate_t - 0.15, $fn=4);
      }
      translate([g + 0.7, gate_y - gate_t, hh - 6]) cube([w - 1.4, gate_t - 0.15, 6]);
      translate([cw/2 - 14, gate_y - gate_t - 6, hh - 6]) cube([28, gate_t + 5.8, 6]);     // finger bar
    }
    for (m = [0, 1]) translate([m*cw, 0, 0]) mirror([m, 0, 0]) translate([g + 3, gate_y - 5, 15]) cube([1.2, 10, 18]);
  }
}
tooth = gate_h + 10;           // click bump, measured from the bottom edge
module filter_piece(k, s) translate([cw, 0, 0]) mirror([1, 0, 0]) filter_shape(k, s);
module filter_shape(k, s) {
  o = filter_depth;  z0 = s*hs;  z1 = z0 + hs;
  difference() {
    union() {
      difference() {
        translate([0, 0, z0]) cube([cw, o, hs]);
        translate([t, t, s == 0 ? 2 : z0-1]) cube([cw-2*t, o-2*t, hs+2]);
      }
      if (s == 0 && media(k)) difference() {   // shelf: all water must pass through the media box
        translate([1, 1, seat-7]) cube([cw-2, o-2, 7]);
        hull() {
          translate([t, t, seat-7-e]) cube([cw-2*t, o-2*t, e]);
          translate([t+6, t+6, seat-1]) cube([cw-2*t-12, o-2*t-12, e]);
        }
        translate([t+6, t+6, seat-2]) cube([cw-2*t-12, o-2*t-12, 4]);
      }
      if (k == 0 && z1 > hw - 48 - level_range) rails(s == 0 && low_ok ? hw - 48 - level_range : z0, z1);
      if (k == 0 && s == 0 && low_ok) difference() {
        rails(low_inlet - 12, min(low_inlet + 46, hs), low_inlet - 2 + 24 - 2.5);
        translate([0, 0, low_inlet - 12]) rotate([90, 0, 90]) linear_extrude(cw) polygon([[0, 0], [-9, 9], [-9, -1], [0, -1]]);
      }
      if (s < nz-1) {                          // rim that the next level clicks onto
        u = t + gap;  v = u + ring;
        difference() {
          translate([1, 1, z1-6]) cube([cw-2, o-2, 6]);
          hull() {
            translate([t, t, z1-6-e]) cube([cw-2*t, o-2*t, e]);
            translate([v, v, z1-2]) cube([cw-2*v, o-2*v, e]);
          }
          translate([v, v, z1-3]) cube([cw-2*v, o-2*v, 5]);
        }
        difference() {
          union() {
            translate([u, u, z1-1]) cube([cw-2*u, o-2*u, 8.5]);
            for (y = [u, o-u]) translate([cw/2-5, y, z1+4]) rotate([0, 90, 0]) cylinder(r=0.9, h=10, $fn=4);
          }
          translate([v, v, z1-2]) cube([cw-2*v, o-2*v, 12]);
        }
      }
      if (s == 0 && k < nc-1) for (y = [5.5, o-5.5]) translate([cw-e, y, 9]) rotate([0, 90, 0]) cylinder(r1=2.6, r2=1, h=2);
    }
    openings(k);
    if (s > 0) for (y = [-1, o-t-1]) translate([cw/2-5.5, y, z0+2.8]) cube([11, t+2, 2.4]);
    if (s == 0 && k > 0) for (y = [5.5, o-5.5]) translate([-e, y, 9]) rotate([0, 90, 0]) cylinder(r1=3, r2=1.4, h=2.2);
    if (s == nz-1) for (q = [0.25, 0.75]) {
      if (k > 0) translate([0, q*o, hf]) clip_cut();
      if (k < nc-1) translate([cw, q*o, hf]) clip_cut();
    }
  }
}
// ---------- pump cassette: lift it out with the pump inside. Printed lying on its front ----------
// Water goes through the sponge to the pump, up the hose and out of the wide outlet.
module oval(w, h, l) rotate([-90, 0, 0]) linear_extrude(l) offset(h/2 - 0.01) square([w - h + 0.02, 0.02], center=true);
module pump_box(l) {
  xs = bw - 1.8 - sponge - 1.6;  side = sponge >= 12;
  difference() {
    union() {
      difference() { cube([bw, pd, ph]); translate([1.8, 1.8, -1]) cube([bw - 3.6, pd, ph + 2]); }
      groove(pd, ph);
      translate([0, 0, ph - 20]) cube([bw, 3.8, 20]);
      if (l == 0) cube([bw, pd, 2]);
      if (l == np-1) translate([0, 0, ph - 2]) cube([bw, pd - 3.1, 2]);
      if (side) translate([xs, 1, 0]) cube([1.6, pd - 4.2, ph]);
      if (l > 0) for (x = [bw*0.25, bw*0.75]) translate([x, 0, 0]) hook(0);
    }
    for (x = [bw*0.25, bw*0.75]) translate([x, 0, ph]) hook(0.3);
    for (z = [6 : 5 : ph - 8]) translate([side ? xs - 1 : bw - 3, 6, z]) cube([40, pd - 17, 2.4]);          // through the sponge
    if (l == np-1) {
      translate([hx, hy, ph - 4]) cylinder(d=hose_in + 6, h=6);
      if (side) for (y = [5.5 : 5 : pd - 11]) translate([xs + 3.4, y, ph - 4]) cube([sponge - 3.6, 3.4, 6]);
      translate([5, pd - 11, ph - 4]) cube([8, 12, 6]);                                                        // cable
    }
  }
}
module pump_cover(l) slide(pd, l == 0 ? 2.3 : 0.2, ph, l == np-1, l == np-1 ? ph - 2 : 0);      // slides out upwards to reach pump and sponge
spread = 2.4;                                // width of the gaps
module pin(x, z, r) translate([x, 0, z]) rotate([-90, 0, 0]) cylinder(r=r, h=30, $fn=4);
module pump_head() {
  gw = min(66, bw);
  zo = oz - pz - pl;  zt = zo + oh/2;  zw = zo - oh/2 - 24;  zs = 24;  x0 = (bw - ow)/2;  y1 = 17;      // outlet middle and top, full width from, top of the hose
  zb = zo - oh/2 - 12;
  module fan(g) hull() {
    translate([x0 - g, 2 - g, zw]) cube([ow + 2*g, y1 - 2 + 2*g, zt - zw + g]);
    translate([hx - 6 - g, 2 - g, zs - e]) cube([12 + 2*g, y1 - 2 + 2*g, e]);
  }
  difference() {
    union() {
      cube([bw, 2, pu]);
      intersection() { fan(2); translate([0, 0, -1]) cube([bw, 60, pu + 1]); }
      translate([hx - hose_in/2 - 3, 0, zs - 2.4]) cube([hose_in + 6, hy + hose_in/2 + 3, 5]);
      translate([hx, hy, 0]) {                                                                                // male hose connector
        translate([0, 0, 4]) cylinder(d=hose_in, h=zs - 5);
        for (z = [4, 9, 14]) translate([0, 0, z]) cylinder(d1=hose_in - 0.4, d2=hose_in + 1.4, h=3.5);
      }
      for (x = [-0.3, 0, 0.3]) translate([hx + x*hose_in - 0.4, 1, 4]) cube([0.8, hy - 1 - hose_in*0.35, zs - 5]);     // thin supports, cut them out after printing
      translate([bw/2 - gw/2, 0, zt]) cube([gw, y1 + 2, pu - zt]);
      translate([bw/2, y1 + 1, pu - 12]) linear_extrude(12) difference() {                                    // handle, level with the other cassettes
        translate([-gw/2, 0]) square([gw, pd - 3.4 - y1 - 1]);
        polygon([[-gw/2 + 8, -1], [gw/2 - 8, -1], [gw/2 - 8, 8], [gw/2 - 15, 15], [-gw/2 + 15, 15], [-gw/2 + 8, 8]]);
      }
      for (x = [0, bw - 1.8]) { translate([x, 0, 0]) cube([1.8, pd - 3.4, 9]); translate([x, 0, pu - 32]) cube([1.8, pd - 3.4, 9]); translate([x, 0, 0]) cube([1.8, 8, pu]); }
      for (x = [bw*0.25, bw*0.75]) translate([x, 0, 0]) hook(0);
    }
    difference() {
      fan(0);
      for (f = [1 : fins-1]) translate([x0 + f*ow/fins - 0.7, 0, zb]) cube([1.4, 30, pu]);
      difference() {                          // bar with narrow gaps: makes the water come out evenly
        translate([-1, 0, zb]) cube([bw + 2, 30, 4]);
        for (f = [0 : fins-1]) translate([x0 + (f + 0.5)*ow/fins - spread/2, -1, zb - 1]) cube([spread, 40, 6]);
      }
      pin(hx, zs + 13, 6);                    // pins break up the jet, and carry the roof while printing
      for (q = [0 : 20], p = [-12 : 12]) let(x = hx + (p + (q % 2)/2)*11, z = zs + 24 + q*8) if (z < zb - 4 && x > x0 && x < x0 + ow) pin(x, z, 2.4);
    }
    translate([hx, hy, -1]) cylinder(d=hose_in - 3.2, h=zs + 2);
    translate([bw/2, -1, zo]) oval(ow, oh, 5.5);                                                              // the spout goes in here
  }
}
module pump_spout() {                                // pushed in from the tank side. y = 0 is the pump head. Pull it out before you lift the cassette
  difference() {
    union() {
      translate([0, -spout, 0]) oval(ow - 0.4, oh - 0.4, spout + 0.02);
      hull() { oval(ow - 0.1, oh - 0.1, 0.5); translate([0, 4, 0]) oval(ow - 0.7, oh - 0.7, 0.5); }                 // gets tight in the head
      hull() { translate([0, -sgap - 2.2, 0]) oval(ow + 6, oh + 6, 1.8); translate([0, -sgap - 5.4, 0]) oval(ow - 0.4, oh - 0.4, 0.5); }   // rim to hold it
      translate([0, 2.6, -oh/2 + 0.2]) rotate([0, 90, 0]) cylinder(r=0.5, h=ow*0.6, center=true, $fn=4);
    }
    difference() { translate([0, -60, 0]) oval(ow - 2.9, oh - 2.9, 90); for (f = [1 : fins-1]) translate([-ow/2 + f*ow/fins - 0.6, -60, -20]) cube([1.2, 90, 40]); }
  }
}
// ---------- everything in place ----------
module lid_open(a = lid_angle) translate([0, yp, zp]) rotate([-a, 0, 0]) translate([0, -yp, -zp]) children();
module at_filter(k) translate([glass + 1 + (nc-1-k)*cw, fy, glass]) children();
module at_cassette(k, l) at_filter(k) translate([(cw - bw)/2, (filter_depth - bd)/2, seat + l*ch]) children();
module turned(a) translate([0, fyc, z0 + sh]) rotate([a, 0, 0]) translate([0, -fyc, -z0 - sh]) children();
rest = 35;                                   // the food hole rests a little to the front, so nothing falls out when the lid is open
module at_pump(l) at_filter(nc-1) translate([(cw - bw)/2, sgap, pz + l*ph]) children();
module spout_in() at_pump(np) translate([bw/2, 0, oz - pz - pl]) pump_spout();
module pump_dummy() {                          // only for the picture
  p = [min(water_pump[0], bw - 7.8), min(water_pump[1], pd - 4.4), water_pump[2]];
  translate([3.8, 1.9, 2.1]) cube(p);
}
module sponge_dummy() if (sponge >= 12) translate([bw - 1.8 - sponge + 0.1, 4, 2.1]) cube([sponge - 2.4, pd - 12, pl - 4.4]);
module lid_clips() { for (j = [1:1:nx-1], r = [0:ny-1], q = [0.25, 0.75]) translate([j*sw, (r + q)*sd, z0]) mirror([0, 0, 1]) clip_use();
  for (i = [0:nx-1], r = [1:1:ny-1], q = [0.25, 0.75]) translate([(i + q)*sw, r*sd, z0]) rotate([0, 0, 90]) mirror([0, 0, 1]) clip_use(); }
module filter_clips() for (k = [0:nc-2], q = [0.25, 0.75]) at_filter(k) translate([0, q*filter_depth, hf]) clip_use();
module gate_in(a = level_set) at_filter(0) translate([0, 0, hw - level_range - gate_h + a]) level_gate();
module shutter_in(a = low_set) if (low_ok) at_filter(0) translate([0, 0, low_inlet - 2 + a]) inlet_shutter();
module keys() for (j = [1:1:nx-1]) translate([j*sw, W - 4.6, H]) key();

if (part == "assembly") {
  if ($preview) color("lightblue", 0.18) difference() { cube([L, W, H]); translate([glass, glass, glass]) cube([L - 2*glass, W - 2*glass, H]); }
  lid_open() {
    for (i = [0:nx-1], r = [0:ny-1]) { color("#2b2e33") lid_shell(i, r); color("#3a3e45") base(i, r); }
    for (i = [0:nx-1], r = [0:ny-1]) if (lit(i, r)) at_light(i, r) { color("orange") light_holder(r); color("silver") led_dummy(r); }
    if (stow) { color("#58b06f") storage_box(); color("#3a8f52") storage_lid(); color("orange") at_locks() { storage_knob(); storage_arm(); } }
    if (fan_ok) { if (fan_fitted) color("#15181c") fan_dummy(); else color("crimson") fan_cover(); }
    if (disp) { color("#101418") display_dummy(); color("crimson") display_clips(); }
    color("#25282c") { feeder_tray(); motor_cover(); drum_cap(); } color("crimson") turned(rest) { feeder_drive(); dose_dial(); outlet_flap(); } color("lightcyan", 0.5) turned(rest) feeder_drum(); color("crimson") lid_clips();
  }
  if (bottom_plate) { for (i = [0:nx-1], r = [0:by-1]) color("#2b2e33") bottom(i, r); color("crimson") bottom_keys(); color("#15181c") mat_dummy(); }
  for (i = [0:nx-1]) { color("#2b2e33") frame_full(i); color("#33373d") if (plants && plant_ok && pot_n[i] > 0) plant_panel(i); else panel(i); }
  if (plants && plant_ok) at_pots() { color("gainsboro") plant_pot(); color("seagreen") plant_dummy(); }
  for (k = [0:nc-1]) { for (s = [0:nz-1]) color("#4a5058") at_filter(k) filter_piece(k, s);
    if (skimmer && sk_ok && k == nc-2) skimmer_all();
    if (air_pump_tray && air_ok && k == 0) color("silver") at_air_tray() air_pump_tray();
    if (food_cassette && food_ok && k == 1) at_cassette(k, nb-1) food_all();
    if (media(k)) for (l = [0:nb-(food_cassette && food_ok && k == 1 ? 2 : 1)]) at_cassette(k, l) { color("silver") cassette(l); color("gainsboro") cassette_front(l); } }
  color("silver") for (l = [0:np-1]) at_pump(l) { pump_box(l); pump_cover(l); }  color("silver") { at_pump(np) pump_head(); spout_in(); }
  color("orange") { gate_in(); shutter_in(); }
  color("crimson") { filter_clips(); keys(); }
}
if (part == "lid") translate([-piece*sw, 0, top]) mirror([0, 0, 1]) mirror([0, 1, 0]) translate([0, -level*sd, 0]) lid_shell(piece, level);
if (part == "base") translate([-piece*sw, -level*sd, -H]) base(piece, level);
if (part == "frame") translate([-piece*sw, W, top]) rotate([180, 0, 0]) frame_full(piece);
if (part == "panel") translate([-piece*sw, W, top]) rotate([180, 0, 0]) panel(piece);
if (part == "plant_panel") translate([-piece*sw, W, top]) rotate([180, 0, 0]) plant_panel(piece);
if (part == "plant_pot") translate([0, W, top + 1.86]) rotate([180, 0, 0]) plant_pot();
if (part == "plant_hole_cover") translate([0, W, top + 1.86]) rotate([180, 0, 0]) plant_hole_cover();
if (part == "filter") translate([0, 0, -level*hs]) {
  filter_piece(piece, level);
}
if (part == "cassette") rotate([90, 0, 0]) cassette(level);
if (part == "cassette_front") translate([0, 0, bd]) rotate([-90, 0, 0]) cassette_front(level);
if (part == "clip") translate([0, 0, clip_w/2]) rotate([90, 0, 0]) clip_use();
if (part == "key") key();
if (part == "bottom") translate([-piece*sw, -level*bsd, mat + bf]) bottom(piece, level);
if (part == "bottom_key") bottom_key();
if (part == "display_clip") display_clip();
if (part == "light_holder") light_holder(level);
if (part == "storage_box") translate([-sbx0, -sby0, -z0 - 0.3]) storage_box();
if (part == "storage_lid") translate([-sbx0, sby1, top]) rotate([180, 0, 0]) storage_lid();
if (part == "storage_knob") translate([0, 0, top - 0.1]) rotate([180, 0, 0]) storage_knob();
if (part == "storage_arm") translate([0, 0, -top + 10.8]) storage_arm();
if (part == "fan_cover") translate([-fcx, -fcy, -z0]) fan_cover();
if (part == "food_cassette") rotate([90, 0, 0]) food_cassette();
if (part == "food_grille") translate([0, 0, bd]) rotate([-90, 0, 0]) food_grille();
if (part == "food_box") food_box();
if (part == "skimmer_body") translate([0, 0, -level*sks]) skimmer_body(level);
if (part == "skimmer_neck") skimmer_neck();
if (part == "air_pump_tray") translate([0, 0, -apb]) air_pump_tray();
if (part == "skimmer_cup") skimmer_cup();
if (part == "skimmer_lid") translate([0, 0, cuh + 2]) rotate([180, 0, 0]) skimmer_lid();
if (part == "food_lid") translate([0, 0, fbh]) mirror([0, 0, 1]) mirror([0, 1, 0]) food_lid();
if (part == "feeder_tray") translate([-tx, -fyc, -z0]) feeder_tray();
if (part == "feeder_drum") rotate([0, 90, 0]) translate([-d1, -fyc, -z0 - sh]) feeder_drum();
if (part == "dose_dial") rotate([0, -90, 0]) translate([-d1 + 10 - dose_gap(dose_set), -fyc, -z0 - sh]) dose_dial();
if (part == "outlet_flap") rotate([0, 90, 0]) translate([-d1 + 2, -fyc, -z0 - sh]) outlet_flap();
if (part == "drum_cap") rotate([0, -90, 0]) translate([-d0 + 8, -fyc, -z0 - sh]) drum_cap();
if (part == "feeder_drive") rotate([0, 90, 0]) translate([-xm + 2, -fyc, -z0 - sh]) feeder_drive();
if (part == "motor_cover") rotate([0, -90, 0]) translate([-d1 - 1.2, -fyc, -top]) motor_cover();
if (part == "pump_box") rotate([90, 0, 0]) pump_box(level);
if (part == "pump_cover") translate([0, 0, bd]) rotate([-90, 0, 0]) pump_cover(level);
if (part == "pump_spout") translate([0, 0, spout]) rotate([90, 0, 0]) pump_spout();
if (part == "pump_head") rotate([90, 0, 0]) pump_head();
if (part == "inlet_shutter") translate([0, 0, gate_y - 0.15]) rotate([-90, 0, 0]) inlet_shutter();
if (part == "level_gate") translate([0, 0, gate_y - 0.15]) rotate([-90, 0, 0]) level_gate();
