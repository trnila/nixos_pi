part = "spacer_relays"; // ["holder", "spacer_pi", "spacer_relays"]

$fn = 100;
screw_d = 3.2;
screw_distance = screw_d + 3;
relays_w2 = 44.3 + screw_d;
wall = 2;
relays_pcb_distance = 4; // distance between two relay pcb

screw_dist1 = 58;
screw_dist2 = 49;
rpi_hole_d = 2.8;
rpi_w1 = screw_dist1 + rpi_hole_d + 2;
rpi_w2 = screw_dist2 + rpi_hole_d + 2;
header_side = 0.51;
rpi_40pin_w1 = 2.54 * 20 + 3 * header_side;
rpi_40pin_w2 = 2.54 * 2 + header_side;

if (part == "holder") {
  difference() {
    // shield base
    cube([rpi_w1, rpi_w2, wall], center=true);

    // shield screws
    for (x = [-1, 1], y = [-1, 1]) {
      translate([x * screw_dist1 / 2, y * screw_dist2 / 2, 0])
        cylinder(d=rpi_hole_d, h=wall, center=true);
    }

    // 40 pin cutout
    translate([0, (rpi_w2 - rpi_40pin_w2) / 2, 0])
      cube([rpi_40pin_w1, rpi_40pin_w2, wall], center=true);
  }

  // relay connector
  translate([0, 0, (screw_distance + wall) / 2])
    difference() {
      cube([rpi_w1, relays_pcb_distance, screw_distance], center=true);

      for (y = [-1, 1]) {
        translate([y * relays_w2 / 2, 0, 0.25])
          rotate([90, 0, 0])
            cylinder(d=screw_d, h=relays_pcb_distance, center=true);
      }
    }
} else if (part == "spacer_pi") {
  spacer_h = 9;
  difference() {
    cylinder(d=rpi_hole_d + wall, h=spacer_h, center=true, $fn=6);
    cylinder(d=rpi_hole_d, h=spacer_h, center=true);
  }
} else if (part == "spacer_relays") {
  difference() {
    cylinder(d=screw_d + wall, h=relays_pcb_distance, center=true, $fn=6);
    cylinder(d=screw_d, h=relays_pcb_distance, center=true);
  }
} else {
  assert(0, "unknown part");
}
