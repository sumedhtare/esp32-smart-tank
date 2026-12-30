// Smart fish tank cover, back filter, auto feeder and dosing pump mount.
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
part = "assembly"; // [assembly, exploded, lid, deck, deck_top, filter, basket, clip, locator, feeder, auger, feeder_cap, outlet, electronics_box]
// which piece, first is 0. lid, deck, deck_top: from the left. filter: from the right, 0 = sponge. electronics_box: 0 = box, 1 = cover
piece = 0;
// filter: height section, 0 is the bottom. lid: row, 0 is the back. basket: 0
level = 0;

/* [4. Lights] */
light_room = 18;     // height inside the light box
clear_sheet = 3;     // thickness of the clear acrylic sheet under the lights

/* [5. Back filter] */
stages       = 5;    // sponge, carbon, ceramic rings, heater, pump
filter_depth = 55;   // front to back
hose_hole    = 12;   // water pump hose, inside diameter

/* [6. Dosing pump: measure yours] */
pump_body = 28;      // diameter of the motor body that goes through the wall
pump_holes = 48;     // distance between the two screw holes
pump_screw = 3.2;

/* [7. Auto feeder, for a 28BYJ-48 motor] */
hopper_extra = 25;   // how far the food box rises above the cover
reverse_screw = false; // true if food moves towards the motor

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
t = 2.4;  fl = 3;  e = 0.01;
house = 50;                     // inside height of the back box
ledge = 10;                     // the lid rests on this
lip = 8;                        // front finger lip
clip_w = 12;  leg = 1.8;
drop_zone = 40;                 // space in front of the filter: falling food and the boards
dd = glass + 1 + filter_depth + drop_zone;   // depth of the back box
ld = tank_width - dd - 0.5;                  // depth of the lid on the tank
nx = max(tank_length >= 438 ? 3 : 1, ceil(tank_length / print_x));  sw = tank_length / nx;
ny = ceil((ld + lip) / print_y);   sd = (ld + lip) / ny;
li = tank_length - 2*glass - 2;
nc = max(stages, ceil(li / (print_x - 3)));  cw = li / nc;
hf = tank_height - glass - 8;                // filter height
hw = tank_height - glass - water_gap;        // water height
nz = ceil(hf / (print_z - 8));     hs = hf / nz;
seat = 36;                                   // filter boxes sit this high
ring = 1.6;
bw = cw - 2*t - 2*(ring + gap) - 1;  bd = filter_depth - 2*t - 2*(ring + gap) - 1;
bh = hw - 55 - seat;  nb = ceil(bh / print_z);
drop_b = glass + 1 + filter_depth + 15;      // food falls this far from the back
drop_y = dd + ledge - drop_b;
feeder_x = nx > 1 ? sw/2 : tank_length*0.35;
// The boards go in the second piece. Shorter tanks use a separate box next to the tank.
bay_w = 34 + relay[0] + esp32[1] + 9;
bay = nx >= 3 && sw >= bay_w + t && dd - 2*t >= relay[1] + driver[1] + 8.6;
az = 28;                                     // height of the feeder screw
motor_y = drop_b - t - 24;                   // motor face, measured from the food hole
hop0 = 18;  hop1 = motor_y - 5;
hop_top = house + 2.4 + hopper_extra;

assert(water_gap >= 28, "water_gap must be at least 28, or water can reach the latches");
assert(hw >= 150, "The tank is too low for this filter (needs about 185 mm of height)");
assert(ld >= 70, "The tank is too narrow: reduce filter_depth");
assert(dd + ledge <= print_y, "The back box is too deep for this printer: reduce filter_depth");
assert(cw >= 40, "Filter chambers are too narrow: use fewer stages");
assert(sw >= 110, "Pieces are too short: check tank_length and print_x");
assert(filter_depth >= 45, "filter_depth must be at least 45 for the feeder motor");
assert(max(house + 3, hop_top) <= print_z, "print_z is too small: reduce hopper_extra");

echo(str("PRINT LIST: lid ", nx, " x ", ny, " rows, deck ", nx, ", deck_top ", nx, ", filter ", nc, " columns x ", nz,
  " levels, basket ", max(0, nc-2)*nb, ", clip ", 2*(nx-1)*(ny+1) + 2*nx*(ny-1) + 2*(nc-1), ", locator ", 2*nx + 2, ", feeder 1, auger 1, feeder_cap 1, outlet 1", bay ? "" : ", electronics_box 1 + cover"));
echo(bay ? "Electronics: inside the second back box piece" : "Electronics: this tank is too short for the boards, print electronics_box");
for (i = [0:nx-1], j = [0:ny-1]) echo(str("Clear sheet for lid ", i, " row ", j, ": ",
  round(10*(bx1(i)-bx0(i)-2*t-gap*2))/10, " x ", round(10*(by1(j)-by0(j)-2*t-gap*2))/10, " x ", clear_sheet));

// ---------- latch: one clip shape for every joint ----------
// Cut for two walls meeting at x = 0, top edge at z = 0
module clip_cut() {
  translate([-t-e, -clip_w/2-0.4, -2.2]) cube([2*t+2*e, clip_w+0.8, 3]);
  translate([-t-e, -clip_w/2-0.4, -12.2]) cube([2*t+2*e, clip_w+0.8, 4]);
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

// ---------- lid with light boxes, modelled upside down as it prints ----------
function first(i) = i == 0;
function lastx(i) = i == nx-1;
function bx0(i) = i*sw + (first(i) ? glass + 2 : 9);
function bx1(i) = (i+1)*sw - (lastx(i) ? glass + 2 : 9);
function by0(j) = j*sd + (j == 0 ? ledge + 2 : 9);
function by1(j) = j == ny-1 ? ld - glass - 2 : (j+1)*sd - 9;
module lid_print(i, j) {
  x0 = i*sw;  x1 = x0 + sw;  y0 = j*sd;  y1 = y0 + sd;
  a = bx0(i); b = bx1(i); c = by0(j); d = by1(j);
  top = fl + 3 + light_room;
  ry0 = max(y0, ledge + 2);  ry1 = min(y1, ld - glass - 2);
  rh = fl + 16;
  difference() {
    union() {
      translate([x0, y0, 0]) cube([sw, sd, fl]);
      // strips that rest on the glass
      if (first(i)) translate([0, max(y0, ledge+1), 0]) cube([glass, min(y1, ld) - max(y0, ledge+1), fl+3]);
      if (lastx(i)) translate([tank_length-glass, max(y0, ledge+1), 0]) cube([glass, min(y1, ld) - max(y0, ledge+1), fl+3]);
      if (j == ny-1) translate([x0, ld-glass, 0]) cube([sw, glass, fl+3]);
      // light box
      translate([a, c, 0]) cube([b-a, d-c, top]);
      // joining walls
      if (!first(i)) translate([x0, ry0, 0]) cube([t, ry1-ry0, rh]);
      if (!lastx(i)) translate([x1-t, ry0, 0]) cube([t, ry1-ry0, rh]);
      if (j > 0) translate([a, y0, 0]) cube([b-a, t, rh]);
      if (j < ny-1) translate([a, y1-t, 0]) cube([b-a, t, rh]);
    }
    // inside of the light box, with a sloped shelf for the clear sheet
    translate([a+t, c+t, fl]) cube([b-a-2*t, d-c-2*t, top-fl-clear_sheet-3]);
    hull() {
      translate([a+t, c+t, top-clear_sheet-3-e]) cube([b-a-2*t, d-c-2*t, e]);
      translate([a+t+3, c+t+3, top-clear_sheet-e]) cube([b-a-2*t-6, d-c-2*t-6, e]);
    }
    translate([a+t+3, c+t+3, top-clear_sheet-2*e]) cube([b-a-2*t-6, d-c-2*t-6, 1]);
    translate([a+t, c+t, top-clear_sheet]) cube([b-a-2*t, d-c-2*t, clear_sheet+1]);
    // cable hole, towards the back
    translate([(a+b)/2, c-1, fl+7]) rotate([-90, 0, 0]) cylinder(d=8, h=t+2);
    // air slots above the lights
    for (k = [-3:3]) translate([(a+b)/2 + k*9 - 1, (c+d)/2 - min(20, (d-c)/4), -1]) cube([2, 2*min(20, (d-c)/4), fl+2]);
    for (q = [0.22, 0.78]) {
      if (!first(i)) translate([x0, ry0 + q*(ry1-ry0), rh]) clip_cut();
      if (!lastx(i)) translate([x1, ry0 + q*(ry1-ry0), rh]) clip_cut();
      if (j > 0) translate([a + q*(b-a), y0, rh]) rotate(90) clip_cut();
      if (j < ny-1) translate([a + q*(b-a), y1, rh]) rotate(90) clip_cut();
    }
  }
}
module lid_place() translate([0, ld, tank_height + 3 + fl]) rotate([180, 0, 0]) children();

// ---------- back box: feeder, electronics, dosing pump ----------
// Holds a board by its corners, 4 mm above the floor. Fix it with a drop of hot glue.
module holder(s) {
  c = 0.4;
  for (x = [0, 1], y = [0, 1]) translate([x*s[0], y*s[1], 0]) scale([x ? -1 : 1, y ? -1 : 1, 1]) {
    translate([-c-1.4, -c-1.4, 0]) cube([6, 6, 4]);
    translate([-c-1.4, -c-1.4, 0]) cube([1.4, 6, 8]);
    translate([-c-1.4, -c-1.4, 0]) cube([6, 1.4, 8]);
  }
}
// Relay and ESP32 at the back, motor driver and converter in front. 0,0 is the front left corner.
module boards(depth) {
  translate([0, depth-relay[1]-3, 0]) holder(relay);
  translate([relay[0]+4+esp32[1], depth-esp32[0]-3, 0]) rotate(90) holder(esp32);
  translate([0, 1.9, 0]) holder(driver);
  translate([driver[0]+6, 1.9, 0]) holder(buck);
}
module electronics_box(cover) {
  w = relay[0]+esp32[1]+4+8;  d = relay[1]+driver[1]+11;  h = fl+36;
  if (cover == 0) difference() {
    union() { difference() { cube([w+2*t, d+2*t, h]); translate([t, t, fl]) cube([w, d, h]); }
      translate([t+4, t+1, fl-e]) boards(d-1); }
    translate([-1, t+12, fl+18]) rotate([0, 90, 0]) cylinder(d=power_socket+0.4, h=t+2);
    for (k = [0:3]) translate([w+t-1, t+12+k*12, fl+18]) rotate([0, 90, 0]) cylinder(d=8, h=t+2);
  }
  else { cube([w+2*t, d+2*t, t]);
    difference() { translate([t+gap, t+gap, 0]) cube([w-2*gap, d-2*gap, t+5]); translate([t+gap+2, t+gap+2, t]) cube([w-2*gap-4, d-2*gap-4, 9]); } }
}

module deck(i) {
  x0 = i*sw;  x1 = x0 + sw;  yb = ledge + dd;  h = fl + house;
  difference() {
    union() {
      translate([x0, 0, 0]) cube([sw, yb, fl]);
      translate([x0, ledge, 0]) cube([sw, t, h]);
      translate([x0, yb-t, 0]) cube([sw, t, h]);
      translate([x0, ledge, 0]) cube([t, dd, h]);
      translate([x1-t, ledge, 0]) cube([t, dd, h]);
      translate([x0+20, yb-glass-16, 0]) cylinder(d=19, h=fl+6);        // raised edge keeps drips out
      if (bay && i == 1) translate([x0+34, ledge+t, fl-e]) boards(dd-2*t);
      if (lastx(i)) translate([x1-22, ledge+13, 0]) cylinder(d=11, h=fl+6);
    }
    translate([x0+20, yb-glass-16, -1]) cylinder(d=14, h=20);           // cables
    for (s = [0, 1]) if (s == 0 ? !first(i) : !lastx(i)) translate([s ? x1 : x0, 0, 0]) {
      translate([-t-e, ledge+dd/2-8, fl+20]) cube([2*t+2*e, 16, house]); // cables between pieces
      for (q = [0.2, 0.8]) translate([0, ledge + q*dd, h]) clip_cut();
    }
    if (first(i)) translate([feeder_x, drop_y, 0]) {                    // food hole and feeder screws
      translate([-7, -8, -1]) cube([14, 14, fl+2]);
      for (s = [-1, 1]) translate([16*s, -4, -1]) cylinder(d=3.4, h=fl+2);
    }
    if (bay && i == 1) translate([x0+20, yb-t-1, fl+30]) rotate([-90, 0, 0]) cylinder(d=power_socket+0.4, h=t+2); // 12 V socket
    if (lastx(i)) {                                                     // dosing pump on the right side
      translate([x1-t-1, ledge+dd/2, fl+house/2]) rotate([0, 90, 0]) cylinder(d=pump_body+0.6, h=t+2);
      for (s = [-1, 1]) translate([x1-t-1, ledge+dd/2+s*pump_holes/2, fl+house/2]) rotate([0, 90, 0]) cylinder(d=pump_screw+0.2, h=t+2);
      translate([x1-t-1, ledge+13, fl+10]) rotate([0, 90, 0]) cylinder(d=7, h=t+2);   // tube in
      translate([x1-22, ledge+13, -1]) cylinder(d=6.5, h=20);                          // tube to the water
    }
    for (p = locators(i)) translate([p[0]-4-0.05, p[1]-2-0.05, -1]) cube([8.1, 4.1, fl+2]);
  }
}
// small blocks under the back box that stop it sliding off the glass: [x, y, turn]
function locators(i) = concat(
  [for (q = [0.4, 0.85]) [(i+q)*sw - (lastx(i) && q > 0.5 ? 12 : 0), ledge+dd-glass-1-3, 0]],
  first(i) ? [[glass+1+6, ledge+32, 0]] : [], lastx(i) ? [[tank_length-glass-1-6, ledge+32, 0]] : []);
module locator() { translate([-6, -3, 0]) cube([12, 6, 5]); translate([-4, -2, 0]) cube([8, 4, 5+fl]); }

module deck_top(i) {  // as used, flat side up
  x0 = i*sw + gap/2;  w = sw - gap;  z = 0;
  difference() {
    union() {
      translate([x0, ledge, 0]) cube([w, dd, t]);
      for (y = [ledge+t+gap, ledge+dd-t-gap-2]) translate([x0 + w*0.25, y, -5]) cube([w*0.5, 2, 5+e]);
    }
    if (first(i)) translate([feeder_x-22.6, drop_y+hop0-2.6, -10]) cube([45.2, hop1-hop0+5.2, 20]);
  }
}

// ---------- auto feeder ----------
module feeder() {  // food hole at 0,0; motor towards +y
  r = 8.5;
  difference() {
    union() {
      translate([-11, -11, 0]) cube([22, motor_y+11, az+11]);
      translate([-21.5, motor_y-3, 0]) cube([43, 3, az+11]);
      translate([-21, -11, 0]) cube([42, 14, 3]);
      hull() {
        translate([-11, hop0-2, az+3]) cube([22, hop1-hop0+4, e]);
        translate([-22, hop0-2, az+16]) cube([44, hop1-hop0+4, e]);
      }
      translate([-22, hop0-2, az+16]) cube([44, hop1-hop0+4, hop_top-az-16]);
    }
    translate([0, -8, az]) rotate([-90, 0, 0]) cylinder(r=r, h=motor_y+20);
    translate([-7, -8, -1]) cube([14, 14, az+1]);
    // food box
    hull() {
      translate([-r, hop0, az]) cube([2*r, hop1-hop0, 4]);
      translate([-20, hop0, az+17]) cube([40, hop1-hop0, e]);
    }
    translate([-20, hop0, az+17-e]) cube([40, hop1-hop0, hop_top]);
    for (s = [-1, 1]) {
      translate([17.5*s, motor_y-4, az-8]) rotate([-90, 0, 0]) cylinder(d=3.4, h=6);  // motor screws, 35 mm apart
      translate([16*s, -4, -1]) cylinder(d=3.4, h=6);
    }
  }
}
auger_len = motor_y - 2 + 7;
module auger() {  // stands on the motor end; the sloped blade needs no support
  pitch = 12;  R = 7.9;  c = 3.2;
  m = reverse_screw ? -1 : 1;
  difference() {
    union() {
      cylinder(r=c, h=auger_len);
      cylinder(r=5, h=10);
      translate([0, 0, 10-e]) cylinder(r1=5, r2=c, h=3);
      linear_extrude(auger_len, twist=-m*360*auger_len/pitch, slices=round(auger_len*3), convexity=10)
        polygon(concat([for (k=[0:12]) let(q=c-0.5+(R-c+0.5)*k/12) [q, 0]],
          [for (k=[12:-1:0]) let(q=c-0.5+(R-c+0.5)*k/12, w=m*360/pitch*(0.9+(R-q))) [q*cos(w), q*sin(w)]]));
    }
    translate([0, 0, -1]) intersection() { cylinder(d=5.3, h=10.5); translate([-1.65, -5, 0]) cube([3.3, 10, 12]); }
  }
}
module feeder_cap() {
  difference() {
    union() {
      translate([-23, hop0-3, 0]) cube([46, hop1-hop0+6, 2]);
      translate([-20+gap, hop0+gap, 0]) cube([40-2*gap, hop1-hop0-2*gap, 7]);
    }
    translate([-18, hop0+2, 2]) cube([36, hop1-hop0-4, 10]);
  }
}

// ---------- back filter ----------
// Water: in at the top right, down and up through the chambers, pump at the left end.
// The feeder is on the left, so food does not fall next to the intake.
function media(k) = k < nc-2;
module openings(k) {
  o = filter_depth;
  for (s = [0, 1]) let(j = s ? k : k-1) if (j >= 0 && j < nc-1)
    translate([s ? cw-12 : -1, 10, j % 2 == 0 ? 4 : hw-50]) cube([13, o-20, j % 2 == 0 ? seat-13 : 40]);
  if (k == 0) for (x = [t+5 : 6 : cw-t-7]) translate([x, -1, hw-60]) cube([2.5, 12, 64]);       // fish-safe slots
  if (k == nc-1) translate([cw/2, -1, hw-20]) rotate([-90, 0, 0]) cylinder(d=hose_hole+0.6, h=12);
}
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
module basket() {
  h = bh/nb;
  difference() {
    cube([bw, bd, h]);
    translate([1.6, 1.6, 2]) cube([bw-3.2, bd-3.2, h]);
    for (x = [6 : 5 : bw-8], y = [6 : 5 : bd-8]) translate([x, y, -1]) cube([3, 3, 4]);
    for (x = [-1, bw-3]) translate([x, bd/2, h-6]) rotate([0, 90, 0]) cylinder(d=4, h=4);   // tie a cord here to lift it out
  }
}
module outlet() {  // flange outside, hose inside
  difference() {
    union() { cylinder(d=hose_hole+10, h=2); cylinder(d=hose_hole, h=2+t+16); }
    translate([0, 0, -1]) cylinder(d=hose_hole-3.2, h=40);
  }
}

// ---------- everything in place ----------
module assembly(x = 0) {
  fy = tank_width - glass - 1 - filter_depth;
  if ($preview) color("lightblue", 0.18) difference() {
    cube([tank_length, tank_width, tank_height]);
    translate([glass, glass, glass]) cube([tank_length-2*glass, tank_width-2*glass, tank_height]);
  }
  translate([glass+1, fy, glass]) for (k = [0:nc-1]) translate([(nc-1-k)*(cw + x*0.15), 0, 0]) {
    for (s = [0:nz-1]) color(k % 2 ? "teal" : "mediumturquoise") translate([0, 0, s*x*0.4]) filter_piece(k, s);
    if (media(k)) color("orange") for (b = [0:nb-1]) translate([(cw-bw)/2, (filter_depth-bd)/2, seat + b*bh/nb + x*2.2]) basket();
    if (k < nc-1) color("crimson") for (q = [0.25, 0.75]) translate([0, q*filter_depth, hf + x*0.8]) clip_use();
  }
  translate([glass+1 + 0.5*cw, fy - 2 - x*0.5, glass + hw - 20]) rotate([-90, 0, 0]) color("orange") outlet();
  translate([0, tank_width - dd - ledge, tank_height + x*3.4]) {
    for (i = [0:nx-1]) translate([i*x*0.3, 0, 0]) {
      color(i % 2 ? "slategray" : "lightslategray") deck(i);
      color("gainsboro", x > 0 || !$preview ? 1 : 0.35) translate([0, 0, fl + house + x*1.6]) deck_top(i);
      color("crimson") for (p = locators(i)) translate([p[0], p[1], -5]) locator();
      if (i < nx-1) color("crimson") for (q = [0.2, 0.8]) translate([(i+1)*sw, ledge + q*dd, fl+house]) clip_use();
    }
    translate([feeder_x, drop_y, fl + x*0.7]) {
      color("orange") feeder();
      color("white") translate([0, motor_y-2, az]) rotate([90, 0, 0]) auger();
      color("orange") translate([0, hop0+hop1, hop_top+2+x]) rotate([180, 0, 0]) feeder_cap();
    }
  }
  translate([0, -x*1.2, x*3.4]) lid_place() for (i = [0:nx-1], j = [0:ny-1]) translate([i*x*0.3, 0, 0]) {
    color((i+j) % 2 ? "slategray" : "lightslategray") lid_print(i, j);
  }
}

if (part == "assembly") assembly();
if (part == "exploded") assembly(60);
if (part == "lid") translate([-piece*sw, -level*sd, 0]) lid_print(piece, level);
if (part == "deck") translate([-piece*sw, 0, 0]) deck(piece);
if (part == "deck_top") translate([-piece*sw, tank_width, t]) rotate([180, 0, 0]) deck_top(piece);
if (part == "filter") translate([0, 0, -level*hs]) filter_piece(piece, level);
if (part == "basket") basket();
if (part == "clip") translate([0, 0, clip_w/2]) rotate([90, 0, 0]) clip_use();
if (part == "locator") rotate([90, 0, 0]) locator();
if (part == "feeder") feeder();
if (part == "auger") auger();
if (part == "feeder_cap") feeder_cap();
if (part == "outlet") outlet();
if (part == "electronics_box") electronics_box(piece);
