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
part = "assembly"; // [assembly, lid, base, frame, panel, filter, cassette, cassette_front, clip, key, feeder_tray, feeder_drum, dose_dial, outlet_flap, drum_cap, feeder_drive, motor_cover, pump_box, pump_cover, pump_head, pump_spout, level_gate, inlet_shutter]
// which piece, first is 0. lid, base, frame, panel: from the left. filter: from the right, 0 = sponge
piece = 0;
// filter and cassette: height section, 0 is the bottom. lid and base: row, 0 is the front
level = 0;
lid_angle = 0;       // how far the lid is open in the picture, 0 to 108

/* [4. Cover] */
cover_height = 40;   // whole thickness of the flat cover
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

/* [7. Auto feeder, for a 28BYJ-48 motor] */
dose_set = 3;        // [1:5] dose dial in the assembly picture. You set the real one by hand

/* [8. Electronics: length and width of each board, measure yours] */
relay = [75, 55];    // 4-channel relay board
esp32 = [55, 28];    // ESP32 board
driver = [35, 32];   // ULN2003 board for the feeder motor
buck = [43, 21];     // 12 V to 5 V converter
power_socket = 12;   // hole for a round 12 V panel socket

/* [9. Fit] */
gap = 0.3;           // more if parts are too tight

/* [Hidden] */
$fn = 40;
t = 2.4;  e = 0.01;
clip_w = 12;  leg = 1.8;
H = tank_height;  L = tank_length;  W = tank_width;
top = H + cover_height;  bt = 2.4;  z0 = H + bt;       // bt: base plate
fy = W - glass - 1 - filter_depth;                    // front of the filter
yf = fy - 2;                                          // front of the fixed back frame
hr = 4;  yp = yf - 4.6;  zp = top - hr;               // hinge: radius and centre line
yl = yp - 5;                                          // back wall of the lid
nx = max(L >= 438 ? 3 : 1, ceil(L / print_x));  sw = L / nx;
ny = ceil((yp + hr) / print_y);  sd = yl / ny;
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
roomy = nx >= 3 && sw >= relay[0] + esp32[1] + 34 && yl >= 150;
fk = [0.22, 0.78];                           // hinge fingers of the frame on each piece

assert(water_gap >= 28, "water_gap must be at least 28, or water can reach the latches");
assert(hw >= 150, "The tank is too low for this filter (needs about 185 mm of height)");
assert(yl >= 100, "The tank is too narrow for this cover: reduce filter_depth");
assert(cw >= 40, "Filter chambers are too narrow: use fewer stages");
assert(sw >= 145, "Pieces are too short: check tank_length and print_x");
assert(sw <= print_x && filter_depth >= 45, "filter_depth must be at least 45");
assert(cover_height >= 40, "cover_height must be at least 40 for the feeder motor and the dosing pump");

echo(str("PRINT LIST: lid ", nx, " x ", ny, " rows, base ", nx, " x ", ny, " rows, frame ", nx, ", panel ", nx, ", filter ", nc, " columns x ", nz,
  " levels, cassette ", nb, " levels x ", max(0, nc-2), ", cassette_front the same, clip ", 2*(nx-1)*ny + 2*nx*(ny-1) + 2*(nc-1), ", key ", nx-1, ", feeder_tray 1, feeder_drum 1, dose_dial 1, outlet_flap 1, drum_cap 1, feeder_drive 1, motor_cover 1, pump_box ", np, " levels, pump_cover the same, pump_head 1, pump_spout 1, level_gate 1, inlet_shutter ", low_ok ? 1 : 0, ""));
echo(roomy ? "Electronics: all inside the cover" : "NOTE: this tank is too small for all boards inside the cover. Keep the boards in a dry box next to the tank.");
if (sponge < 12) echo("NOTE: no room for a sponge beside the pump. Put the pump in a sponge sleeve or use fewer stages.");
if (water_pump[0] > bw - 7.8 || water_pump[1] > pd - 4.2) echo("NOTE: the water pump is too big for its cassette. Use a smaller pump, fewer stages or a larger filter_depth.");
echo(str("Hinge rod: ", rod, " mm thick, ", L - 8, " mm long, or shorter pieces one after another"));
for (r = [0:ny-1]) echo(str("Clear sheets, row ", r, ": ", nx, " pieces of ", round(10*(sw-2*wm-2*t-0.8))/10, " x ", round(10*(wy1(r)-wy0(r)-2*t-0.8))/10, " x ", clear_sheet));

module corners() translate([0, 0, -10]) linear_extrude(top + 60) offset(5) offset(-5) square([L, W]);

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

// ---------- hinged lid: a flat shell, printed with its top on the print bed ----------
wm = 14;
function wy0(r) = r*sd + 14;
function wy1(r) = r == ny-1 ? yl - back : (r+1)*sd - 14;
function kx(i, q) = i*sw + q*sw;
module cell(i, r, d, z1, z2) translate([i*sw + d + (i > 0 ? 0.1 : 0), r*sd + d + (r > 0 ? 0.1 : 0), z1])
  cube([sw - 2*d - (i > 0 ? 0.1 : 0) - (i < nx-1 ? 0.1 : 0), sd - 2*d - (r > 0 ? 0.1 : 0) - (r < ny-1 ? 0.1 : 0), z2 - z1]);
module posts(i, r) for (a = [0, 1], b = [0, 1]) translate([a ? (i+1)*sw - 7 : i*sw + 7, b ? (r+1)*sd - 7 : r*sd + 7, 0]) children();
grip = floor((nx-1)/2)*sw + sw/2;
module lid_shell(i, r) intersection() {
  corners();
  difference() {
    union() {
      difference() { cell(i, r, 0, z0, top); cell(i, r, t, z0 - 1, top - t); }
      posts(i, r) translate([-4.8, -4.8, z0]) cube([9.6, 9.6, cover_height - bt - 1]);
      if (r == ny-1) intersection() {                 // hinge barrel
        cell2 = i*sw;
        translate([cell2 + (i > 0 ? 0.1 : 0), yl - t, top - 2*hr]) cube([sw - 0.2, 20, 2*hr]);
        hull() {
          translate([-1, yp, zp]) rotate([0, 90, 0]) cylinder(r=hr, h=L+2);
          translate([-1, yl - 1, top - 2*hr]) cube([L+2, 1, 2*hr]);
        }
      }
      if (r == 0 && i == floor((nx-1)/2)) hull() { translate([grip - 34, 1, z0]) cube([68, 12, 15]); translate([grip - 34, 1, z0]) cube([68, 1, 27]); }
    }
    if (r == 0 && i == floor((nx-1)/2)) translate([grip, -1, z0 - 1]) hull() {   // finger grip, out of sight from above
      translate([-31, 0, 0]) cube([62, 11, 1]); translate([-31, 0, 8]) cube([62, 4, 5]);
    }
    posts(i, r) translate([0, 0, z0 - 1]) cylinder(d=2.7, h=16);
    if (r == ny-1) {
      translate([-1, yp, zp]) rotate([0, 90, 0]) cylinder(d=rod + 0.4, h=L+2);
      for (q = fk) translate([kx(i, q) - 7.5, yl + 0.4, top - 2*hr - 1]) cube([15, 20, 2*hr + 2]);
      if (i == 0) {                                   // opening for the feeder, and the 12 V socket
        translate([tx - 0.3, fyc - 23.3, top - 10]) cube([tl + 0.6, 46.6, 20]);
        translate([-1, yl - 20, z0 + 18]) rotate([0, 90, 0]) cylinder(d=power_socket + 0.4, h=10);
      }
      if (i == nx-1) translate([L - 10, fyc - 11, z0 + 6]) cube([20, 22, 9]);    // dosing tubes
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
      cell(i, r, 0, H, z0);
      if (wy1(r) - wy0(r) >= 30) translate([i*sw + wm, wy0(r), H + 1]) cube([sw - 2*wm, wy1(r) - wy0(r), 17]);
      if (r == ny-1) {
        if (roomy && i == 1) {
          cradle(bx, yl - 8 - relay[1], relay);
          cradle(bx + relay[0] + 8, yl - 8 - esp32[0], [esp32[1], esp32[0]]);
        }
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
    if (wy1(r) - wy0(r) >= 30) translate([i*sw + wm, wy0(r), 0]) {     // light box: the clear sheet drops in from inside
      translate([t, t, H + 1.4]) cube([sw - 2*wm - 2*t, wy1(r) - wy0(r) - 2*t, 30]);
      translate([t + 3, t + 3, H - 1]) cube([sw - 2*wm - 2*t - 6, wy1(r) - wy0(r) - 2*t - 6, 30]);
      translate([sw/2 - wm - 5, wy1(r) - wy0(r) - t - 1, H + 12]) cube([10, t + 2, 10]);
    }
    posts(i, r) translate([0, 0, H - 1]) { cylinder(d=3.4, h=8); translate([0, 0, 0.9]) cylinder(d1=6.6, d2=3.4, h=1.7); }
    if (r == 0 && i == floor((nx-1)/2)) translate([grip - 31, -1, H - 1]) cube([62, 11, 6]);
    if (r == ny-1 && i == 0) {
      translate([dx - 8, fyc - 8, H - 1]) cube([16, 16, 5]);
      for (p = tray_screws) translate([p[0], fyc + p[1], H - 1]) { cylinder(d=3.4, h=6); translate([0, 0, 0.9]) cylinder(d1=6.6, d2=3.4, h=1.7); }
    }
    if (r == ny-1 && i == nx-1) translate([L - 14, fyc - 24, H - 1]) cylinder(d=7, h=5);     // dosing tube into the tank
  }
}
bx = sw + (sw - relay[0] - 8 - esp32[1])/2;

// ---------- fixed back frame: stands on the glass, holds the hinge, the cassettes hang below it ----------
module frame(i) intersection() {
  corners();
  translate([i*sw + (i > 0 ? 0.1 : 0), 0, 0]) cube([sw - (i > 0 ? 0.1 : 0) - (i < nx-1 ? 0.1 : 0), W + 1, top + 10]);
  difference() {
    union() {
      difference() {
        translate([0, yf, H]) cube([L, W - yf, cover_height]);
        hull() {                                      // inside, sloped so it prints without support
          translate([t, yf + t, H + 9]) cube([L - 2*t, W - yf - 2*t, cover_height - 9 - 9]);
          translate([ox, oy0, top - 3 - e]) cube([L - 2*ox, oy1 - oy0, e]);
          translate([glass + 3, yf + t, H + 3]) cube([L - 2*glass - 6, W - glass - 3 - yf - t, e]);
        }
        translate([glass + 3, yf + t, H - 1]) cube([L - 2*glass - 6, W - glass - 3 - yf - t, 9]);
        hull() { translate([ox, oy0, top - 3 - e]) cube([L - 2*ox, oy1 - oy0, e]); translate([ox - 3, oy0 - 3, top]) cube([L - 2*ox + 6, oy1 - oy0 + 6, 1]); }
      }
      difference() {                                  // skirt inside the glass
        translate([glass + 0.6, yf, H - 7]) cube([L - 2*glass - 1.2, W - glass - 0.6 - yf, 7 + e]);
        translate([glass + 3, yf + t, H - 8]) cube([L - 2*glass - 6, W - glass - 3 - yf - t, 20]);
      }
      for (j = [1:nc-1]) translate([glass + 1 + j*cw, 0, 0]) difference() {     // arches between the chambers
        union() {
          translate([-2.2, yf + 1, H]) cube([4.4, W - yf - 2, cover_height - 3]);
          translate([-2.2, yf + 1, H - 7]) cube([4.4, W - glass - 1.6 - yf, 8]);
        }
        translate([-5, 0, 0]) rotate([90, 0, 90]) linear_extrude(10) polygon([[oy0 - 1, top + 2 - 1], [(oy0 + oy1)/2, top - 3 - (oy1 - oy0)/2], [oy1 + 1, top + 1]]);
      }
      for (j = [1:1:nx-1]) translate([j*sw - 13, W - 8.4, H]) cube([26, 8, cover_height - 3]);
    }
    translate([0, yp, zp]) rotate([90, 0, 90]) linear_extrude(L) polygon([[4, 0], [4.35, 0], [5.75, 4.5], [4, 4.5]]);    // the open lid leans here
    for (j = [1:1:nx-1]) translate([j*sw, W - 4.6, H - 1]) linear_extrude(23) offset(0.15) bow();
    for (x = [32, L - 32]) translate([x - 9, W - 10, H + 14]) cube([18, 12, 12]);                    // cables and air hose
    translate([kx(floor(nx/2), 0.5) - 9, yf - 1, H + 7]) cube([18, 6, 10]);
  }
}
ox = glass + 4;  oy0 = fy + 4.4;  oy1 = W - glass - 5.2;    // cassette opening
module bow() polygon([[-9, -2.8], [0, -1.3], [9, -2.8], [9, 2.8], [0, 1.3], [-9, 2.8]]);
module fingers(i) difference() {
  for (q = fk) translate([kx(i, q) - 7, 0, 0]) hull() {
    translate([0, yp, zp]) rotate([0, 90, 0]) cylinder(r=hr, h=14);
    translate([0, yf - e, top - 2*hr - 5]) cube([14, 1, 2*hr + 5 - 3]);
    translate([0, yf - e, top - 2*hr]) cube([14, 1, 2*hr - 1.3]);
  }
  translate([-1, yp, zp]) rotate([0, 90, 0]) cylinder(d=rod + 0.4, h=L + 2);
}
module frame_full(i) { frame(i); fingers(i); }
module panel(i) intersection() {                      // lift-off strip above the cassettes
  translate([i*sw + (i > 0 ? 0.15 : 0), 0, 0]) cube([sw - (i > 0 ? 0.15 : 0) - (i < nx-1 ? 0.15 : 0), W, top]);
  difference() {
    hull() {
      translate([ox + gap, oy0 + gap, top - 3]) cube([L - 2*ox - 2*gap, oy1 - oy0 - 2*gap, e]);
      translate([ox - 3 + gap, oy0 - 3 + gap, top - e]) cube([L - 2*ox + 6 - 2*gap, oy1 - oy0 + 6 - 2*gap, e]);
    }
    translate([kx(i, 0.5), oy1 - 9, top + 14]) scale([1.3, 1, 1]) sphere(r=16.4);       // finger dent
    translate([kx(i, 0.5) - 12, oy1 - 1, top - 5]) cube([24, 10, 10]);
  }
}
module key() linear_extrude(20) offset(-0.05) bow();

// ---------- lift-out cassette with removable blocks. Modelled standing, printed lying on its back ----------
function headroom(l) = l == nb-1 ? ctop - (hw - 55) : 30;       // open part above the blocks
module slots(w, h, y, d) {                           // rows of slots in the big faces
  n = max(1, round(h / 34));
  for (r = [0:n-1], x = [7 : 5 : w - 8]) translate([x, y, 6 + r*(h - 6)/n]) cube([2.4, d, (h - 6)/n - 6]);
}
function tabs(m) = m < 40 ? [m/2] : [m*0.25, m*0.75];
module cassette(l) {
  hd = headroom(l);  mh = ch - hd;  lid = 2.2;
  difference() {
    union() {
      difference() {
        cube([bw, bd - lid, l == nb-1 ? ch - 18 : ch]);
        translate([1.8, 1.8, 2]) cube([bw - 3.6, bd, mh - 4]);                  // blocks go here
        translate([1.8, 1.8, mh]) cube([bw - 3.6, bd, ch]);                     // open head
        translate([-1, 6, mh + 2]) cube([bw + 2, bd, ch]);
      }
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
    for (x = [-1, bw - 3], z = tabs(mh)) translate([x, bd - lid - 5, z - 4]) cube([4, 2.2, 8]);
  }
}
module hook(g) { translate([-4 - g, -g, -8 - g]) cube([8 + 2*g, 3 + 3*g, 8 + 2*g]); translate([-8 - g, -g, -12 - g]) cube([16 + 2*g, 3 + 3*g, 5 + 2*g]); }
module cassette_front(l) {                           // grille that snaps on, open it to change the blocks
  mh = ch - headroom(l);
  difference() {
    union() {
      translate([0, bd - 2.2 + 0.05, 0]) cube([bw, 2.15, mh]);
      for (x = [2.1, bw - 3.7], z = tabs(mh)) translate([x, 0, z - 3.5]) {
        translate([0, bd - 7.2, 0]) cube([1.6, 5.2, 7]);
        translate([x < 10 ? 0.8 : 0.8, bd - 6.0, 0]) cylinder(r=1.1, h=7, $fn=4);
      }
    }
    slots(bw, mh, bd - 4, 6);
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
      difference() { cube([bw, pd - 2.2, ph]); translate([1.8, 1.8, -1]) cube([bw - 3.6, pd, ph + 2]); }
      translate([0, 0, ph - 20]) cube([bw, 3.8, 20]);
      if (l == 0) cube([bw, pd - 2.2, 2]);
      if (l == np-1) translate([0, 0, ph - 2]) cube([bw, pd - 2.2, 2]);
      if (side) translate([xs, 1, 0]) cube([1.6, pd - 3.6, ph]);
      if (l > 0) for (x = [bw*0.25, bw*0.75]) translate([x, 0, 0]) hook(0);
    }
    for (x = [bw*0.25, bw*0.75]) translate([x, 0, ph]) hook(0.3);
    for (z = [6 : 5 : ph - 8]) translate([side ? xs - 1 : bw - 3, 6, z]) cube([40, pd - 17, 2.4]);          // through the sponge
    if (l == np-1) {
      translate([hx, hy, ph - 4]) cylinder(d=hose_in + 6, h=6);
      if (side) for (y = [5.5 : 5 : pd - 11]) translate([xs + 3.4, y, ph - 4]) cube([sponge - 3.6, 3.4, 6]);
      translate([5, pd - 11, ph - 4]) cube([8, 12, 6]);                                                        // cable
    }
    for (x = [-1, bw - 3], z = tabs(ph)) translate([x, pd - 7.2, z - 4]) cube([4, 2.2, 8]);
  }
}
module pump_cover(l) {                               // snaps on, open it to reach pump and sponge
  translate([0, pd - 2.2 + 0.05, 0]) cube([bw, 2.15, ph]);
  for (x = [2.1, bw - 3.7], z = tabs(ph)) translate([x, 0, z - 3.5]) {
    translate([0, pd - 7.2, 0]) cube([1.6, 5.2, 7]);
    translate([0.8, pd - 6.0, 0]) cylinder(r=1.1, h=7, $fn=4);
  }
}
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
        translate([-gw/2, 0]) square([gw, pd - 2.5 - y1 - 1]);
        polygon([[-gw/2 + 8, -1], [gw/2 - 8, -1], [gw/2 - 8, 8], [gw/2 - 15, 15], [-gw/2 + 15, 15], [-gw/2 + 8, 8]]);
      }
      for (x = [0, bw - 1.8]) { translate([x, 0, 0]) cube([1.8, pd, 9]); translate([x, 0, pu - 32]) cube([1.8, pd, 9]); translate([x, 0, 0]) cube([1.8, 8, pu]); }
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
    color("#25282c") { feeder_tray(); motor_cover(); drum_cap(); } color("crimson") turned(rest) { feeder_drive(); dose_dial(); outlet_flap(); } color("lightcyan", 0.5) turned(rest) feeder_drum(); color("crimson") lid_clips();
  }
  for (i = [0:nx-1]) { color("#2b2e33") frame_full(i); color("#33373d") panel(i); }
  for (k = [0:nc-1]) { for (s = [0:nz-1]) color("#4a5058") at_filter(k) filter_piece(k, s);
    if (media(k)) for (l = [0:nb-1]) at_cassette(k, l) { color("silver") cassette(l); color("gainsboro") cassette_front(l); } }
  color("silver") for (l = [0:np-1]) at_pump(l) { pump_box(l); pump_cover(l); }  color("silver") { at_pump(np) pump_head(); spout_in(); }
  color("orange") { gate_in(); shutter_in(); }
  color("crimson") { filter_clips(); keys(); }
}
if (part == "lid") translate([-piece*sw, 0, top]) mirror([0, 0, 1]) mirror([0, 1, 0]) translate([0, -level*sd, 0]) lid_shell(piece, level);
if (part == "base") translate([-piece*sw, -level*sd, -H]) base(piece, level);
if (part == "frame") translate([-piece*sw, W, top]) rotate([180, 0, 0]) frame_full(piece);
if (part == "panel") translate([-piece*sw, W, top]) rotate([180, 0, 0]) panel(piece);
if (part == "filter") translate([0, 0, -level*hs]) {
  filter_piece(piece, level);
}
if (part == "cassette") rotate([90, 0, 0]) cassette(level);
if (part == "cassette_front") translate([0, 0, bd]) rotate([-90, 0, 0]) cassette_front(level);
if (part == "clip") translate([0, 0, clip_w/2]) rotate([90, 0, 0]) clip_use();
if (part == "key") key();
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
