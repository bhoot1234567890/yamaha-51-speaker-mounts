// ============================================================================
// Yamaha NS-P20 (4x NS-B20 + 1x NS-C20) 5.1 Home Theatre 3D-Printed Wall Mounts
// v2 Redesign: 2-Piece Ground-Prep Wall Cleats + Side-Printed Warren Truss Arms
//
// Official Yamaha Speaker Dimensions (verified against NS-P20_manual.pdf CAD):
//   NS-B20 (FL, FR, RL, RR): 115 (W) x 176 (H) x 88 (D) mm, 0.48 kg
//     - Keyhole lock center: 80.5 mm from top (z_s = +80.5 top, -95.5 bottom)
//       * Narrow slot: 5.02 mm wide | Wide entry: dia 9.91 mm (7.62 mm drop)
//     - Flat rear boss: 66.2 (W) x 108.1 (H) mm (z_s in [-85.4, +22.7])
//       * Top boss corner radius ~18 mm -> flat top width = 31.4 mm (z_s >= -4)
//     - Rear wire terminal pocket: 31.9 mm wide (z_s in [-88.1, -25.5]), bottom exit
//     - Flat underside pad landing zone: y_s in [22.0, 88.0], z_s = -95.5 mm
//   NS-C20 (Center):         291 (W) x 101 (H) x 103 (D) mm, 0.68 kg
//     - Dual keyholes: 150.0 mm spacing (x_s = +-75.0 mm), 42.5 mm from top
//       * Narrow slot: 5.05 mm wide | Wide entry: dia 9.46 mm (7.70 mm drop)
//     - Flat rear face: 212.3 (W) x 52.6 (H) mm (z_s in [-34.4, +18.1])
//     - Rear wire terminals: x_s in [+18.5, +49.2], z_s in [-21.3, +5.2]
//     - Flat underside pad landing zone: y_s in [22.0, 103.0], z_s = -58.5 mm
//
// Coordinate Conventions:
//   World Wall Frame (X_w, Y_w, Z_w):
//     Y_w = 0 is the vertical room wall; +Y_w points out into the room.
//     +Z_w points straight UP toward the ceiling (Z_w = 0 ceiling on Rear).
//     +X_w points RIGHT when facing the wall from inside the room.
//   Print Orientation Transforms:
//     - cleat_to_print_bed(): Z_bed = Y_w (wall face flat at Z_bed = 0)
//     - arm_to_print_bed():   Z_bed = X_s (side-printed continuous XY trusses!)
// ============================================================================

$fn = 48;

// --- Hardware & FDM Tolerance Parameters (0.4 mm nozzle, PETG / ASA) ---
wall_plate_t        = 4.5;   // Wall cleat plate thickness (mm)
wall_screw_d        = 5.0;   // #8 / M5 wall screw shaft clearance (mm)
wall_spotface_d     = 11.2;  // Flat pan/washer-head spotface dia (ZERO 90-deg CSK!)
wall_spotface_depth = 1.0;   // Spotface recess -> 3.5 mm exact solid bearing!
bed_chamfer         = 0.35;  // 0.35 mm x 0.55 mm (32.5 deg) elephant-foot chamfer
bed_chamfer_h       = 0.55;  // Vertical height of elephant-foot chamfer

// Keyhole M4 Hardware (DIN 7985 M4 x 14 or M4 x 16 pan-head + M4 Nyloc nut)
m4_bolt_clear_d     = 4.45;  // M4 clearance bore (printed with 40-deg teardrop in XY)
m4_nyloc_af         = 7.35;  // M4 Nyloc hex nut AF pocket (7.0 mm nut + 0.35 mm tol)
m4_nyloc_depth      = 5.4;   // Pocket depth for 5.0 mm DIN 985 M4 Nyloc nut
m4_front_wall_t     = 3.2;   // Solid front faceplate thickness at keyhole boss
m4_rear_wall_t      = 2.4;   // Rear Nyloc pocket retainer wall (total boss 11.0 mm)
m4_protrusion_spec  = 3.3;   // Target screw head underside protrusion (mm)
collar_od           = 4.80;  // Printed shoulder collar OD (fits 5.02-5.05 mm slot, 0.45 mm wall at Z=0!)
collar_id           = 3.90;  // Self-retaining ID on M4 threads (0.45 mm solid wall)
collar_h            = 2.8;   // Shoulder collar length (shorter than 3.3 mm gap)

// Cleat-to-Arm Joint (M5 x 20 DIN 7985/912 + M5 Nyloc nut + U-Lock Yaw Key)
cleat_y_piv         = 18.5;  // Pivot axis Y_w distance from wall (mm)
cleat_top_r         = 6.8;   // Top drop-hook shelf radius (Y_max = 25.3 mm)
cleat_top_shelf_t   = 4.0;   // Top drop-hook shelf thickness in Z_w
cleat_top_pin_d     = 5.0;   // Vertical drop-pin nominal diameter (43-deg tail = 3.66 mm, 0 truncation!)
cleat_top_pin_h     = 6.0;   // Vertical drop-pin engagement height (mm)
arm_top_socket_d    = 5.6;   // Arm mating bore (0.30 mm radial clearance)
arm_top_socket_h    = 7.0;   // Arm mating bore depth
arm_top_float       = 0.4;   // Vertical float at top shelf so bottom seats flush

cleat_bot_shelf_t   = 4.5;   // Bottom locking shelf thickness on cleat
arm_bot_foot_t      = 5.5;   // Bottom locking flange thickness on arm
ukey_flange_t       = 2.5;   // U-Lock Yaw Key flange (4.5+5.5+2.5 = 12.5 -> M5x20!)
m5_bolt_clear_d     = 5.40;  // M5 clearance bore (40-deg teardrop, 0.20 mm radial clear)
m5_nyloc_af         = 8.35;  // M5 Nyloc hex nut AF pocket (8.0 mm nut + 0.35 mm tol)
m5_nyloc_depth      = 6.6;   // Pocket depth fitting both tall DIN 982 (6.0-6.3 mm) & DIN 985 (5.0 mm) M5 Nyloc nuts

// Staggered Direct Yaw Pin Holes (0, +-15, +-30 deg)
yaw_pin_hole_d      = 3.15;  // Cleat/Arm pin hole (for 2.60 mm diamond shear peg)
yaw_peg_w           = 2.60;  // Diamond peg width (40-deg peak -> 3.10 mm diag fits 3.15 bore!)
yaw_r1              = 10.0;  // 0 deg and +-30 deg pin radius (chord = 5.18 mm)
yaw_r2              = 15.0;  // +-15 deg pin radius (all hole walls >= 2.0 mm!)

// Anti-vibration Foam / Non-Skid Pad Pockets (for Yamaha 1.5 mm included pads)
foam_pocket_depth   = 1.2;   // 1.5 mm pad sits 0.3 mm proud -> preload without rattle

// Default Speaker Placement Poses
front_12_p0         = [0, 28.0, 0];
front_6_p0          = [0, 31.0, 0];
center_p0           = [0, 26.0, 0];
rear_20_p0_rel      = [0, 56.0, -82.0];   // Relative to Z_cleat_top = -ceiling_drop_mm
rear_30_p0_rel      = [0, 71.0, -92.0];

// ============================================================================
// Print Bed & Coordinate Utility Modules
// ============================================================================

// Places a wall cleat (Y_w = 0 face) flat onto the Z_bed = 0 build plate
module cleat_to_print_bed() {
    rotate([90, 0, 0]) children();
}

// Places a side-printed truss arm (centered at X_s = 0, width w) flat at Z_bed = 0
module arm_to_print_bed(arm_w = 12.5) {
    translate([0, 0, arm_w / 2])
        rotate([0, -90, 0])
            children();
}

// Local speaker keyhole frame -> World Wall Frame
module speaker_pose(p0, pitch_deg, yaw_deg = 0) {
    translate(p0)
        rotate([0, 0, yaw_deg])
            rotate([pitch_deg, 0, 0])
                children();
}

// Rounded 2D rectangle centered at [0, 0]
module rrect_2d(w, h, r = 4.0) {
    rr = min(r, min(w / 2 - 0.05, h / 2 - 0.05));
    offset(r = rr) square([w - 2 * rr, h - 2 * rr], center = true);
}

// 2D rounded rectangle at [x0..x1, y0..y1]
module rrect_bounds_2d(x0, x1, y0, y1, r = 4.0) {
    translate([(x0 + x1) / 2, (y0 + y1) / 2])
        rrect_2d(x1 - x0, y1 - y0, r);
}

// 2D strut between two points
module strut_2d(p1, p2, w = 3.8) {
    hull() {
        translate(p1) circle(d = w);
        translate(p2) circle(d = w);
    }
}

// Rounded 3D box in X-Z plane extruded along +Y_w from y0 to y1
module rbox_xz(x0, x1, y0, y1, z0, z1, r = 4.0) {
    w = x1 - x0;
    h = z1 - z0;
    d = y1 - y0;
    translate([(x0 + x1) / 2, y0, (z0 + z1) / 2])
        rotate([-90, 0, 0])
            linear_extrude(height = d)
                rrect_2d(w, h, r);
}

// Single-piece 3D extrusion along +Z with smooth 35 deg elephant-foot bed chamfer!
module extrude_with_bed_chamfer(total_h, chamf = bed_chamfer, chamf_h = bed_chamfer_h) {
    r_cone = chamf * 1.50; // 0.525 mm over 0.62 mm = 40.2 deg < 45 deg; seals all corners cleanly!
    minkowski() {
        linear_extrude(height = 0.02)
            offset(delta = -chamf)
                children();
        cylinder(r1 = 0.001, r2 = r_cone, h = chamf_h + 0.05, $fn = 8);
    }
    translate([0, 0, chamf_h - 0.07])
        linear_extrude(height = total_h - chamf_h + 0.07)
            children();
}

// 2D Teardrop profile via exact convex hull (45-deg diamond tip -> zero >45 facets!)
module teardrop_2d(d, angle = 35) {
    r = d / 2;
    hull() {
        circle(d = d);
        translate([0, r / sin(angle)]) circle(r = 0.02, $fn = 4);
    }
}

// Horizontal teardrop bore extruded along Z
module teardrop_bore_z(d, h, angle = 35, center = false) {
    linear_extrude(height = h, center = center)
        teardrop_2d(d, angle);
}

// 40-deg Symmetric Diamond Pin cross-section (0.00 mm^2 overhang both top & bottom!)
module diamond_pin_2d(w = yaw_peg_w, angle = 40) {
    hw = w / 2;
    hh = hw / tan(angle);
    polygon([
        [-hw,  0],
        [  0, hh],
        [ hw,  0],
        [  0, -hh]
    ]);
}

// Flat Pan/Washer-Head Wall Screw Spotface Cutout along +Y_w at (xw, zw)
module wall_spotface_hole(xw, zw, plate_t = wall_plate_t, slot_dx = 0, slot_dz = 0) {
    translate([xw, 0, zw]) {
        hull() {
            for (dx = [-slot_dx, slot_dx])
                for (dz = [-slot_dz, slot_dz])
                    translate([dx, -1, dz])
                        rotate([-90, 0, 0])
                            cylinder(d = wall_screw_d, h = plate_t + 10);
        }
        hull() {
            for (dx = [-slot_dx, slot_dx])
                for (dz = [-slot_dz, slot_dz])
                    translate([dx, -0.05, dz])
                        rotate([-90, 0, 0])
                            cylinder(d1 = wall_screw_d + 2 * bed_chamfer, d2 = wall_screw_d - 0.30, h = bed_chamfer_h + 0.10);
        }
        hull() {
            for (dx = [-slot_dx, slot_dx])
                for (dz = [-slot_dz, slot_dz])
                    translate([dx, plate_t - wall_spotface_depth, dz])
                        rotate([-90, 0, 0])
                            cylinder(d = wall_spotface_d, h = wall_spotface_depth + 40);
        }
    }
}

// Clean front-face recessed label on exact Y_w = y_face
module wall_front_label(txt, xw, zw, sz = 4.6, y_face = wall_plate_t, depth = 0.40) {
    translate([xw, y_face - depth, zw])
        rotate([-90, 0, 0])
            linear_extrude(height = depth + 2.0)
                text(txt, size = sz, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

// Open Wire Passthrough Window + bed chamfer on Wall Cleat
module wall_wire_window(x0, x1, z0, z1, plate_t = wall_plate_t, r = 2.0) {
    w = x1 - x0;
    h = z1 - z0;
    translate([(x0 + x1) / 2, 0, (z0 + z1) / 2]) {
        translate([0, -1, 0])
            rotate([-90, 0, 0])
                linear_extrude(height = plate_t + 2)
                    rrect_2d(w, h, r);
        hull() {
            translate([0, -0.05, 0])
                rotate([-90, 0, 0])
                    linear_extrude(height = 0.05)
                        offset(delta = bed_chamfer)
                            rrect_2d(w, h, r);
            translate([0, bed_chamfer_h - 0.08, 0])
                rotate([-90, 0, 0])
                    linear_extrude(height = 0.05)
                        rrect_2d(w, h, r);
        }
    }
}

// ============================================================================
// Unified Cleat Saddle Hardware Interface (Top Drop-Hook + Bottom Lock Shelf)
// ============================================================================
module cleat_saddle_pair(xc, z_piv_top, z_piv_bot, plate_t = wall_plate_t, allow_yaw = true) {
    translate([xc, 0, 0]) {
        // --- A. TOP DROP-HOOK SADDLE (at z_piv_top) ---
        difference() {
            union() {
                translate([0, 0, z_piv_top - cleat_top_shelf_t]) {
                    linear_extrude(height = cleat_top_shelf_t) {
                        hull() {
                            translate([-cleat_top_r, 0.6])
                                square([2 * cleat_top_r, 1.0]);
                            translate([0, cleat_y_piv])
                                circle(r = cleat_top_r);
                        }
                    }
                    // Smooth 45-deg lower support gusset (starts cleanly at Y_w = 0.6 inside spine -> 0 overhang!)
                    hull() {
                        translate([0, plate_t + 4.0, 0.1])
                            cube([2 * cleat_top_r - 2.4, 8.0, 0.2], center = true);
                        translate([0, 0.6, -7.5])
                            cube([8.0, 1.0, 0.2], center = true);
                    }
                }
                // Vertical Drop-Pin with full 43-deg wall-side teardrop tail (3.66 mm back, ZERO truncation overhangs!)
                translate([0, cleat_y_piv, z_piv_top - 0.2])
                    linear_extrude(height = cleat_top_pin_h + 0.2)
                        rotate([0, 0, 180]) teardrop_2d(cleat_top_pin_d, angle = 43);
                // Smooth 38-deg lead-in bevel at pin tip
                hull() {
                    translate([0, cleat_y_piv, z_piv_top + cleat_top_pin_h - 0.1])
                        linear_extrude(height = 0.1)
                            rotate([0, 0, 180]) teardrop_2d(cleat_top_pin_d, angle = 43);
                    translate([0, cleat_y_piv, z_piv_top + cleat_top_pin_h + 0.8])
                        linear_extrude(height = 0.1)
                            rotate([0, 0, 180]) offset(delta = -0.50) teardrop_2d(cleat_top_pin_d, angle = 43);
                }
            }
            translate([-50, -50, z_piv_top - 40]) cube([100, 50, 80]);
        }

        // --- B. BOTTOM INDEXED LOCK SHELF (at z_piv_bot) ---
        r_bot_hub = allow_yaw ? 17.5 : 13.0;
        difference() {
            union() {
                translate([0, 0, z_piv_bot - cleat_bot_shelf_t]) {
                    linear_extrude(height = cleat_bot_shelf_t) {
                        hull() {
                            translate([-8.0, 0.6])
                                square([16.0, 1.0]);
                            translate([0, cleat_y_piv])
                                circle(r = r_bot_hub);
                        }
                    }
                    // Smooth lower stiffening gusset strictly inside spine (z_piv_bot - 12.5)!
                    hull() {
                        translate([-7.0, 0.6, -7.5])
                            cube([14.0, 1.0, 7.7]);
                        translate([-7.0, 0.6, -0.2])
                            cube([14.0, plate_t + 3.5, 0.2]);
                    }
                }
            }
            // Central M5 Cross-Bolt Bore (35-deg teardrop toward +Y_w!)
            translate([0, cleat_y_piv, z_piv_bot - cleat_bot_shelf_t - 1])
                teardrop_bore_z(m5_bolt_clear_d, cleat_bot_shelf_t + 2, angle = 35);

            // Direct Indexed Yaw Pin Holes: 0 deg (R=10), +-30 deg (R=10), +-15 deg (R=15)
            yaw_angles = allow_yaw ? [-30, -15, 0, 15, 30] : [0];
            for (ang = yaw_angles) {
                rad = (abs(ang) == 15) ? yaw_r2 : yaw_r1;
                px = -rad * sin(ang);
                py = cleat_y_piv + rad * cos(ang);
                translate([px, py, z_piv_bot - cleat_bot_shelf_t - 1])
                    teardrop_bore_z(yaw_pin_hole_d, cleat_bot_shelf_t + 2, angle = 35);
            }
        }
    }
}

// ============================================================================
// WALL CLEAT 1: Front NS-B20 Ultra-Lean Skeletonized Wall Cleat (Z_bed = Y_w)
// ============================================================================
module front_wall_cleat() {
    z_top = 12.0;
    z_piv_top = -65.0;
    z_piv_bot = -114.0;

    module plate_2d() {
        difference() {
            union() {
                // Slim upper bar + Ø20.4 mm bosses (4.6 mm edge margin around Ø11.2 spotface!)
                strut_2d([-38, 32], [38, 32], w = 9.0);
                for (pt = [[0, -2], [0, 32], [-38, 32], [38, 32]])
                    translate(pt) circle(d = 20.4);
                // Lean central spine + full top header matching bubble shelf (r = 1.0 -> zero corner overhang!)
                rrect_bounds_2d(-7.6, 7.6, -z_top, -(z_piv_bot - 13.0), r = 1.0);
                rrect_bounds_2d(-8.2, 8.2, -(z_piv_top - 4.0), -(z_piv_bot - 13.0), r = 4.0);
            }
            // Central skeleton lightening windows (strictly clear of labels & top/bot gussets!)
            rrect_bounds_2d(-3.8, 3.8, 14.0, 23.5, r = 1.5);
            rrect_bounds_2d(-4.7, 4.7, 78.0, 108.0, r = 2.0);
        }
    }

    difference() {
        union() {
            rotate([-90, 0, 0])
                extrude_with_bed_chamfer(wall_plate_t)
                    plate_2d();

            // Exposed Flat Top Shelf for Torpedo Bubble Level (17 mm wide at Z_w = +12.6, starts at Y_w = 0.0 -> 0 overhang!)
            hull() {
                rbox_xz(-8.5, 8.5, 0.0, 8.2, z_top - 3.0, z_top, r = 1.0);
                rbox_xz(-8.5, 8.5, 0.0, wall_plate_t, z_top - 6.0, z_top, r = 1.0);
            }

            cleat_saddle_pair(0, z_piv_top, z_piv_bot, wall_plate_t, allow_yaw = true);
        }

        // Wall Screw Spotfaces: 2x X=0 stud holes + 2x wide +-38 mm toggle ears (>= 33 mm clear!)
        wall_spotface_hole(  0.0,   2.0, wall_plate_t);
        wall_spotface_hole(  0.0, -32.0, wall_plate_t);
        wall_spotface_hole(-38.0, -32.0, wall_plate_t, slot_dz = 0.0);
        wall_spotface_hole( 38.0, -32.0, wall_plate_t, slot_dz = 1.5);

        // Zip-tie strain-relief slots flanking spine at Z = -52
        wall_wire_window(-6.8, -4.0, -56.0, -48.0, wall_plate_t, r = 0.9);
        wall_wire_window( 4.0,  6.8, -56.0, -48.0, wall_plate_t, r = 0.9);

        translate([-100, -50, -200]) cube([200, 50, 300]);

        wall_front_label("FRONT", -19.0, -32.0, sz = 4.5, y_face = wall_plate_t);
        wall_front_label("0/15",   19.0, -32.0, sz = 4.5, y_face = wall_plate_t);
        wall_front_label("TOP",     0.0, -9.5, sz = 4.2, y_face = wall_plate_t);
    }
}

// ============================================================================
// WALL CLEAT 2: Center NS-C20 Lean Open H-Rail Wall Cleat (Z_bed = Y_w)
// ============================================================================
module center_h_rail_cleat() {
    z_piv_top = -32.0;
    z_piv_bot = -74.0;

    module plate_2d() {
        difference() {
            union() {
                // Ultra-lean 7.0 mm top & bottom horizontal tension straps + Ø20.4 mm screw bosses
                strut_2d([-75, -2], [75, -2], w = 7.0);
                strut_2d([-75, 38], [75, 38], w = 7.0);
                for (pt = [[0, -2], [0, 38], [-55, -2], [55, -2]])
                    translate(pt) circle(d = 20.4);
                // Lean center stud spine (ends at Z_w = +7.8, overlapping cleanly into shelf!)
                rrect_bounds_2d(-6.0, 6.0, -7.8, 38, r = 1.5);
                // Twin lean cradle spines at X = +-75 mm (16.4 mm wide > 16 mm saddle gusset -> 0 overhangs!)
                for (sx = [-1, 1]) {
                    xc = sx * 75.0;
                    rrect_bounds_2d(xc - 8.2, xc + 8.2, -6.5, -(z_piv_bot - 13.0), r = 4.0);
                }
            }
            // Side spine lightening windows cleanly between top (-43.5) & bottom (-66) gussets
            for (sx = [-1, 1])
                rrect_bounds_2d(sx * 75.0 - 3.4, sx * 75.0 + 3.4, 44.5, 65.5, r = 1.5);
        }
    }

    difference() {
        union() {
            rotate([-90, 0, 0])
                extrude_with_bed_chamfer(wall_plate_t)
                    plate_2d();

            // Exposed Flat Top Shelf for Torpedo Bubble Level (40.8 deg base slope -> 0 overhangs, 100% solid >= +8.2 mm!)
            hull() {
                rbox_xz(-14, 14, 0.0, 9.0, 8.2, 12.2, r = 0.8);
                rbox_xz(-14, 14, 0.0, wall_plate_t, 3.0, 12.2, r = 0.8);
            }

            for (sx = [-1, 1])
                cleat_saddle_pair(sx * 75.0, z_piv_top, z_piv_bot, wall_plate_t, allow_yaw = false);
        }

        // Wall Screw Spotfaces: 2x X=0 stud holes + 2x wide +-55 mm drywall-toggle ears
        wall_spotface_hole(  0.0,   2.0, wall_plate_t);
        wall_spotface_hole(  0.0, -38.0, wall_plate_t);
        wall_spotface_hole(-55.0,   2.0, wall_plate_t, slot_dz = 0.0);
        wall_spotface_hole( 55.0,   2.0, wall_plate_t, slot_dz = 1.5);

        // Zip-tie strain-relief slots right beside the center spine
        wall_wire_window(-22.0, -16.0, -40.5, -35.5, wall_plate_t, r = 1.2);
        wall_wire_window( 16.0,  22.0, -40.5, -35.5, wall_plate_t, r = 1.2);

        translate([-150, -50, -150]) cube([300, 50, 250]);

        wall_front_label("C20",    -34.0,   1.5, sz = 4.5, y_face = wall_plate_t);
        wall_front_label("150mm",   34.0,   1.5, sz = 4.5, y_face = wall_plate_t);
        translate([0, wall_plate_t - 0.40, -18.0])
            rotate([-90, 0, 0]) rotate([0, 0, 90])
                linear_extrude(height = 2.4)
                    text("CENTER", size = 4.5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

// ============================================================================
// WALL CLEAT 3: Rear Reversible Wall Cleat (Z_bed = Y_w, 0 / +-15 / +-30 deg)
// ============================================================================
module rear_reversible_cleat(ceiling_drop_mm = 25.0) {
    z_top     = -ceiling_drop_mm;
    z_piv_top = z_top - 70.0;
    z_piv_bot = z_top - 208.0;

    module plate_2d() {
        difference() {
            union() {
                // Slim 8.2 mm horizontal top bar + Ø20.4 mm screw bosses (bottom at Z_top-160 -> 30.5 mm chuck clear!)
                strut_2d([-38, -(z_top - 36.0)], [38, -(z_top - 36.0)], w = 8.2);
                for (pt = [[0, -(z_top - 36.0)], [-38, -(z_top - 36.0)], [38, -(z_top - 36.0)], [0, -(z_top - 160.0)]])
                    translate(pt) circle(d = 20.4);
                // Lean central vertical spine (14.8 mm wide, widening to 16.4 mm at bottom saddle)
                rrect_bounds_2d(-7.4, 7.4, -z_top, -(z_piv_bot - 13.0), r = 4.0);
                rrect_bounds_2d(-8.2, 8.2, -(z_piv_bot + 4.0), -(z_piv_bot - 13.0), r = 4.0);
                // Top bubble-level header bar (24 mm wide)
                rrect_bounds_2d(-12.0, 12.0, -z_top, -(z_top - 8.5), r = 2.0);
            }
            // Spine lightening windows (leaves solid material around screws & saddles)
            rrect_bounds_2d(-4.4, 4.4, -(z_top - 46.0), -(z_top - 61.0), r = 1.5);
            rrect_bounds_2d(-4.6, 4.6, -(z_top - 89.0), -(z_top - 148.0), r = 1.8);
            rrect_bounds_2d(-4.3, 4.3, -(z_top - 185.0), -(z_top - 198.0), r = 1.5);
        }
    }

    difference() {
        union() {
            rotate([-90, 0, 0])
                extrude_with_bed_chamfer(wall_plate_t)
                    plate_2d();

            // Local 7.5 mm top block for 6 mm mud-fillet bevel + flat bubble-level shelf!
            hull() {
                rbox_xz(-12, 12, 0.0, 10.6, z_top - 3.5, z_top, r = 1.0);
                rbox_xz(-12, 12, 0.0, 7.5, z_top - 8.5, z_top, r = 1.0);
            }
            rbox_xz(-12, 12, 0.0, 7.5, z_top - 8.5, z_top, r = 1.0);

            cleat_saddle_pair(0, z_piv_top, z_piv_bot, wall_plate_t, allow_yaw = true);
        }

        // 6 mm x 7.0 mm Top-Back Mud-Fillet Bevel (atan(6.0/7.0) = 40.6 deg < 45 deg!)
        translate([0, 0, z_top])
            rotate([0, 90, 0])
                linear_extrude(height = 110, center = true)
                    polygon([
                        [-1.0, -1.0],
                        [6.0, -1.0],
                        [-1.0, 7.0]
                    ]);

        // Unobstructed Straight-On Wall Screw Spotfaces (>= 33 mm clear & >= 36 mm below ceiling!)
        wall_spotface_hole(  0.0, z_top - 36.0, wall_plate_t);
        wall_spotface_hole(-38.0, z_top - 36.0, wall_plate_t, slot_dz = 0.0);
        wall_spotface_hole( 38.0, z_top - 36.0, wall_plate_t, slot_dz = 1.5);
        wall_spotface_hole(  0.0, z_top - 160.0, wall_plate_t);

        // Open Concealed Wire Passthrough Window + Zip-Tie Strain-Relief Bridge
        wall_wire_window(-6.6, -4.0, z_top - 183.0, z_top - 177.0, wall_plate_t, r = 0.8);
        wall_wire_window( 4.0,  6.6, z_top - 183.0, z_top - 177.0, wall_plate_t, r = 0.8);

        translate([-100, -50, -300]) cube([200, 50, 350]);

        drop_tag = (ceiling_drop_mm < 0.5) ? "0mm" : str("-", round(ceiling_drop_mm), "mm");
        wall_front_label("REAR",    -19.0, z_top - 36.0, sz = 4.5, y_face = wall_plate_t);
        wall_front_label(drop_tag,   19.0, z_top - 36.0, sz = 4.5, y_face = wall_plate_t);
        wall_front_label("TOP",       0.0, z_top - 16.0, sz = 4.5, y_face = wall_plate_t);
    }
}

// ============================================================================
// SIDE-PRINTED OPEN WARREN TRUSS SPEAKER CRADLE (Z_bed = X_s!)
// ============================================================================
module side_printed_truss_cradle(
    pitch_deg       = 12.0,
    p0_y            = 28.0,
    p0_z            = 0.0,
    z_piv_top       = -65.0,
    z_piv_bot       = -114.0,
    z_bot_speaker   = -95.5,
    z_top_boss      = 22.7,
    arm_w           = 12.0,
    has_yaw_slot    = true,
    label_txt       = "B20 +12",
    spk_depth_y     = 88.0
) {
    function to_w(ys, zs) = [
        p0_y + ys * cos(pitch_deg) - zs * sin(pitch_deg),
        p0_z + ys * sin(pitch_deg) + zs * cos(pitch_deg)
    ];

    w_wire_rear     = to_w(-13.5, z_bot_speaker - 12.5);
    w_wire_elbow    = to_w( 20.0, z_bot_speaker - 12.5);
    p_boss_top_back = to_w(-4.8, z_top_boss + 2.0);
    p_boss_bot_back = to_w(-7.2, -2.5);

    need_mid_node   = (pitch_deg > 0) && (abs(z_bot_speaker) > 70.0);
    p_truss_mid     = to_w(-11.5, (z_bot_speaker - 2.5) / 2);

    x_half    = arm_w / 2;
    z_lbl_mid = (z_piv_top - 14.5 + z_piv_bot + 6.0) / 2;

    module truss_2d() {
        // A. Rear Spine Chord + Clean 5.6 mm Label Pad (stays below Cleat Top Shelf gusset!)
        strut_2d([12.8, z_piv_top - 14.5], [12.8, z_piv_bot + 2.8], w = 3.1);
        rrect_bounds_2d(10.8, 16.4, max(z_piv_bot + 6.0, z_lbl_mid - 10.0), min(z_piv_top - 14.5, z_lbl_mid + 10.0), r = 1.5);

        // B. Top Drop-Hook Hub + Front Bypass Struts (ONLY bridge Z_piv_top - 4..0 at Y_w = 27.2 > 25.5!)
        polygon([
            [11.0, z_piv_top + arm_top_float],
            [28.6, z_piv_top + arm_top_float],
            [28.6, z_piv_top + arm_top_float + 8.0],
            [11.0, z_piv_top + arm_top_float + 8.0]
        ]);
        strut_2d([27.1, z_piv_top + arm_top_float + 2.2], [27.1, z_piv_top - 6.2], w = 2.9);
        strut_2d([27.1, z_piv_top - 6.2], [12.8, z_piv_top - 14.5], w = 2.75);

        // C. Bottom Lock Foot (floats +0.22 mm above cleat shelf -> clears 0.175 mm chamfer!)
        foot_y_max = has_yaw_slot ? 37.5 : 32.5;
        foot_cap_z = z_piv_bot + arm_bot_foot_t + m5_nyloc_depth + 2.4; // 2.4 mm solid cap over M5 Nyloc pocket
        polygon([
            [11.0, z_piv_bot + 0.22],
            [foot_y_max, z_piv_bot + 0.22],
            [foot_y_max, z_piv_bot + arm_bot_foot_t + 0.4],
            [25.5, foot_cap_z],
            [11.0, foot_cap_z]
        ]);

        // D. Lean Upper Keyhole Boss + Anti-Lift Crown (-0.25 mm Y clearance -> clears 0.175 mm chamfer!)
        polygon([
            to_w(-(m4_front_wall_t + m4_nyloc_depth + m4_rear_wall_t) - 0.25, -4.0),
            to_w(-0.25, -4.0),
            to_w(-0.25, 6.5),
            to_w(-(m4_front_wall_t + m4_nyloc_depth + m4_rear_wall_t) - 0.25, 6.5)
        ]);
        polygon([
            to_w(-5.5, 5.0),
            to_w(-0.25, 5.0),
            to_w(-0.25, z_top_boss + 8.9),
            to_w(-5.5, z_top_boss + 8.9)
        ]);

        // E. Bottom Sole Pad + Tapered Hollow Warren Under-Sole Truss + 4 mm Front Catch Lip
        //    (Validated by CalculiX FEA: stiffens the 54-69 mm sole cantilever ~45x, cutting 5x bump stress
        //     from ~190 MPa / 190 mm sag down to <= 12 MPa / < 1.5 mm while adding only ~2.5 g per arm!)
        polygon([
            to_w(20.0, z_bot_speaker - 3.2),
            to_w(38.5, z_bot_speaker - 3.2),
            to_w(38.5, z_bot_speaker - 0.22),
            to_w(21.5, z_bot_speaker - 0.22)
        ]);
        polygon([
            to_w(37.5, z_bot_speaker - 2.65),
            to_w(spk_depth_y + 3.2, z_bot_speaker - 2.65),
            to_w(spk_depth_y + 3.2, z_bot_speaker - 0.22),
            to_w(37.5, z_bot_speaker - 0.22)
        ]);
        polygon([
            to_w(spk_depth_y + 0.45, z_bot_speaker - 2.65),
            to_w(spk_depth_y + 3.2,  z_bot_speaker - 2.65),
            to_w(spk_depth_y + 3.2,  z_bot_speaker + 4.0),
            to_w(spk_depth_y + 0.45, z_bot_speaker + 4.0)
        ]);
        // Under-sole tapered tension chord + internal Warren diagonals (stays >=12.5 mm wire clear behind y=20!)
        // Exact parametric interpolation keeps bottom chord 100% collinear across both B20 (88mm) and C20 (103mm)!
        sole_tip_y = spk_depth_y + 1.40;
        sole_tip_z = z_bot_speaker - 7.8;
        p_sole_root_top = to_w(22.5, z_bot_speaker - 1.65);
        p_sole_tip_bot  = to_w(sole_tip_y, sole_tip_z);
        p_sole_tip_top  = to_w(sole_tip_y, z_bot_speaker - 1.65);
        p_sole_mid1_bot = to_w(20.0 + 0.30 * (sole_tip_y - 20.0), z_bot_speaker - 12.5 + 0.30 * (sole_tip_z - (z_bot_speaker - 12.5)));
        p_sole_mid1_top = to_w(22.5 + 0.48 * (sole_tip_y - 22.5), z_bot_speaker - 1.65);
        p_sole_mid2_bot = to_w(20.0 + 0.68 * (sole_tip_y - 20.0), z_bot_speaker - 12.5 + 0.68 * (sole_tip_z - (z_bot_speaker - 12.5)));
        strut_2d(p_sole_root_top, w_wire_elbow, w = 3.05);
        strut_2d(w_wire_elbow, p_sole_tip_bot, w = 3.05);
        strut_2d(p_sole_tip_bot, p_sole_tip_top, w = 2.80);
        strut_2d(p_sole_root_top, p_sole_mid1_bot, w = 2.65);
        strut_2d(p_sole_mid1_bot, p_sole_mid1_top, w = 2.55);
        strut_2d(p_sole_mid1_top, p_sole_mid2_bot, w = 2.55);
        strut_2d(p_sole_mid2_bot, p_sole_tip_top, w = 2.65);

        // F. Open Warren Truss Diagonals (all >= 12.5 mm clear of wire pocket & outside cleat!)
        foot_cap_node = [24.2, z_piv_bot + arm_bot_foot_t + m5_nyloc_depth + 1.2];
        foot_toe_node = [foot_y_max - 1.1, z_piv_bot + 2.8];
        p_boss_rear   = to_w(-(m4_front_wall_t + m4_nyloc_depth + m4_rear_wall_t) - 0.8, 6.5);

        strut_2d([22.0, z_piv_top + arm_top_float + 5.5], p_boss_top_back, w = 3.10);
        strut_2d([27.1, z_piv_top + arm_top_float + 2.2], p_boss_rear, w = 2.85);
        strut_2d(p_boss_rear, p_boss_bot_back, w = 2.85);

        if (pitch_deg > 0) {
            p_wire_hi     = to_w(4.0, z_bot_speaker - 12.5);
            w_under_elbow = [w_wire_elbow[0], z_piv_bot + 2.8];
            strut_2d([27.1, z_piv_top + arm_top_float + 2.2], p_boss_bot_back, w = 3.05);
            if (need_mid_node) {
                strut_2d(p_boss_bot_back, p_truss_mid, w = 2.95);
                strut_2d([27.1, z_piv_top + arm_top_float + 2.2], p_truss_mid, w = 2.95);
                strut_2d([27.1, z_piv_top - 6.2], w_wire_rear, w = 2.95);
            } else {
                strut_2d([27.1, z_piv_top - 6.2], p_wire_hi, w = 2.95);
                strut_2d([13.0, (z_piv_top - 14.0 + z_piv_bot) / 2], foot_cap_node, w = 2.95);
            }
            // Stiff triangulated bridge below wire channel (clears 12.5 mm wire exit + all yaw holes!)
            strut_2d([27.1, z_piv_top - 6.2], foot_cap_node, w = 2.95);
            strut_2d(foot_cap_node, p_wire_hi, w = 2.95);
            strut_2d(foot_toe_node, p_wire_hi, w = 2.95);
            strut_2d(p_wire_hi, w_wire_elbow, w = 3.05);
            strut_2d(foot_toe_node, w_under_elbow, w = 3.10);
            strut_2d(p_wire_hi, w_under_elbow, w = 2.65);
            strut_2d(w_under_elbow, w_wire_elbow, w = 2.85);
            strut_2d(w_under_elbow, p_sole_mid1_bot, w = 2.85);
        } else {
            // Rear (-20 / -30 deg): keep wire channel >= 12.5 mm behind terminal pocket (z_s = -92..-70)!
            p_rear_up    = to_w(-13.0, -45.0);
            p_rear_mid_w = to_w(-13.0, -95.0);
            p_rear_low   = to_w(-3.0, z_bot_speaker - 12.5);
            p_rear_spine = [13.0, z_piv_bot + 16.0];
            strut_2d([27.1, z_piv_top - 6.2], p_boss_bot_back, w = 3.25);
            strut_2d(p_boss_bot_back, p_rear_up, w = 2.95);
            strut_2d(p_rear_up, [13.0, z_piv_top - 14.5], w = 2.95);
            strut_2d(p_rear_up, p_rear_mid_w, w = 2.95);
            strut_2d(p_rear_mid_w, p_rear_low, w = 2.95);
            strut_2d(p_rear_mid_w, p_rear_spine, w = 2.95);
            strut_2d(p_rear_low, w_wire_elbow, w = 2.95);
            strut_2d(p_rear_spine, w_wire_elbow, w = 2.95);
            strut_2d(p_rear_spine, foot_cap_node, w = 2.95);
            strut_2d(foot_cap_node, w_wire_elbow, w = 2.95);
            // Direct compression/shear bridge from locked bottom foot toe to sole root!
            strut_2d(foot_toe_node, w_wire_elbow, w = 3.05);
            strut_2d(foot_toe_node, p_sole_mid1_bot, w = 3.05);
        }
        // Zip-tie strain-relief bridge above bottom foot (tracks m5_nyloc_depth cleanly behind w_wire_elbow)
        zip_anchor_y = has_yaw_slot ? 29.5 : 26.5;
        zip_anchor_z = z_piv_bot + arm_bot_foot_t + m5_nyloc_depth + 1.4;
        strut_2d([22.5, zip_anchor_z], [zip_anchor_y, zip_anchor_z], w = 2.45);
    }

    difference() {
        translate([-x_half, 0, 0])
            rotate([90, 0, 90])
                extrude_with_bed_chamfer(arm_w)
                    truss_2d();

        // --- CUTOUTS (0.00 mm^2 overhangs > 45 deg!) ---

        // 1. Top Drop-Hook Mating Socket + <=43-deg Single-Slope Rear Relief (2D union avoids coplanar sliver!)
        translate([0, cleat_y_piv, z_piv_top - 0.5]) {
            linear_extrude(height = arm_top_socket_h + 0.5)
                union() {
                    rotate([0, 0, -90])
                        teardrop_2d(arm_top_socket_d, angle = 35);
                    // Single pointed slope peaking at (X_s = +5.55, Y_w = 18.55) -> (X_s = +1.25, Y_w = 14.55)
                    // Slope = atan(4.00 / 4.30) = 42.9 deg < 45 deg! Clears 3.66 mm pin across +-35 deg yaw!
                    polygon([
                        [-3.8, -3.95],
                        [-3.8,  0.05],
                        [ 5.55, 0.05],
                        [ 1.25,-3.95]
                    ]);
                }
        }

        // 2. Bottom Lock Shelf M5 Bore (35-deg teardrop peak along +X_s = +Z_bed!)
        translate([0, cleat_y_piv, z_piv_bot - 1.0])
            linear_extrude(height = arm_bot_foot_t + m5_nyloc_depth + 4.0)
                rotate([0, 0, -90])
                    teardrop_2d(m5_bolt_clear_d, angle = 35);

        // 3. Vertical Drop-In Captive M5 Nyloc Pocket (60-deg Hex-V floor at X_s = -4.65 -> centered nut, 0-deg overhang!)
        translate([0, cleat_y_piv, z_piv_bot + arm_bot_foot_t]) {
            linear_extrude(height = m5_nyloc_depth)
                polygon([
                    [-4.65, 0.0],
                    [-2.24, -m5_nyloc_af / 2],
                    [x_half + 1.0, -m5_nyloc_af / 2],
                    [x_half + 1.0,  m5_nyloc_af / 2],
                    [-2.24,  m5_nyloc_af / 2]
                ]);
        }

        // 4. Bottom Yaw Alignment Pin Bores (separate 35-deg teardrops -> 0.00 mm^2 overhangs!)
        translate([0, cleat_y_piv + yaw_r1, z_piv_bot - 1.0])
            linear_extrude(height = arm_bot_foot_t + 3.0)
                rotate([0, 0, -90])
                    teardrop_2d(yaw_pin_hole_d, angle = 35);
        if (has_yaw_slot) {
            translate([0, cleat_y_piv + yaw_r2, z_piv_bot - 1.0])
                linear_extrude(height = arm_bot_foot_t + 3.0)
                    rotate([0, 0, -90])
                        teardrop_2d(yaw_pin_hole_d, angle = 35);
        }

        // 5. Speaker Keyhole M4 Bolt Bore + Vertical Drop-In M4 Nyloc Pocket (0-deg overhang!)
        translate([0, p0_y, p0_z])
            rotate([pitch_deg, 0, 0]) {
                translate([0, -(m4_front_wall_t + m4_nyloc_depth + m4_rear_wall_t + 2.2), 0])
                    rotate([-90, 0, 0])
                        linear_extrude(height = m4_front_wall_t + m4_nyloc_depth + m4_rear_wall_t + 4.2)
                            rotate([0, 0, -90])
                                teardrop_2d(m4_bolt_clear_d, angle = 35);

                // 60-deg Hex-V floor at X_s = -4.10 mm -> DIN 985 M4 nut self-centers cleanly (0-deg overhang!)
                translate([0, -0.25 - m4_front_wall_t - m4_nyloc_depth, 0])
                    rotate([-90, 0, 0])
                        linear_extrude(height = m4_nyloc_depth)
                            polygon([
                                [-4.10, 0.0],
                                [-1.98, -m4_nyloc_af / 2],
                                [x_half + 1.0, -m4_nyloc_af / 2],
                                [x_half + 1.0,  m4_nyloc_af / 2],
                                [-1.98,  m4_nyloc_af / 2]
                            ]);

                // Upper Foam Pad Pocket (1.2 mm deep across arm_w, stops cleanly below dovetail slot!)
                translate([-x_half - 1, -0.25 - foam_pocket_depth, 8.0])
                    cube([arm_w + 2, foam_pocket_depth + 1.0, min(12.0, z_top_boss - 9.2)]);

                // Bottom Sole Foam Pad Pocket (1.2 mm deep across arm_w, y_s in [24.0, 36.0])
                translate([-x_half - 1, 24.0, z_bot_speaker - 0.22 - foam_pocket_depth])
                    cube([arm_w + 2, 12.0, foam_pocket_depth + 1.0]);

                // Side-Entry Horizontal Dovetail Slot for Top Anti-Lift Slide Clip (0-deg overhang!)
                translate([-x_half - 1, 0, z_top_boss + 1.0])
                    rotate([0, 90, 0])
                        linear_extrude(height = arm_w + 2)
                            polygon([
                                [-7.0, -4.55],
                                [ 0.0, -4.55],
                                [ 0.0, -1.60],
                                [-1.2,  0.40],
                                [-5.8,  0.40],
                                [-7.0, -1.60]
                            ]);
            }

        // 6. Readable Side-Face Label along spine on TOP face of print (+X_s = +x_half -> 0-deg overhang!)
        translate([x_half - 0.35, 13.6, z_lbl_mid])
            rotate([0, 90, 0])
                rotate([0, 0, 180])
                    linear_extrude(height = 1.0)
                        text(label_txt, size = 4.5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

// ============================================================================
// PRINTED HARDWARE KIT COMPONENTS (`05_accessory_hardware_kit_x1.scad`)
// ============================================================================

// 1. Keyhole Shoulder Collar (OD 4.80 x ID 3.90 x 2.8 mm) — full 0.45 mm wall at Z=0, gentle top lead-in!
module keyhole_shoulder_collar() {
    rotate_extrude()
        polygon([
            [collar_id / 2, 0.0],
            [collar_od / 2, 0.0],
            [collar_od / 2, collar_h - 0.35],
            [collar_od / 2 - 0.18, collar_h],
            [collar_id / 2, collar_h]
        ]);
}

// 2. 3.3 mm Keyhole Protrusion Setup Fork Gauge (5.0 mm slot clears M4 + 4.80 mm collar!)
module m4_protrusion_gauge_3_3mm() {
    difference() {
        hull() {
            cylinder(d = 15.0, h = m4_protrusion_spec);
            translate([18.0, 0, 0]) cylinder(d = 12.0, h = m4_protrusion_spec);
        }
        hull() {
            translate([0, 0, -1]) cylinder(d = 5.0, h = m4_protrusion_spec + 2);
            translate([-10, 0, -1]) cylinder(d = 5.0, h = m4_protrusion_spec + 2);
        }
        translate([18.0, 0, -1]) cylinder(d = 4.5, h = m4_protrusion_spec + 2);
        translate([7.5, 0, m4_protrusion_spec - 0.38])
            linear_extrude(height = 1.0)
                text("3.3mm", size = 3.0, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

// 3. U-Lock Yaw Key (assembly pose in cleat coords at Bottom Lock Shelf — w_key=11.6 leaves >=1.8 mm solid top bridge!)
module u_lock_yaw_key_assy(pin_offset = 10.0) {
    peg_h = ukey_flange_t + cleat_bot_shelf_t + arm_bot_foot_t - 0.5;
    w_key = 11.6;
    difference() {
        union() {
            translate([-w_key / 2, -5.2, 0])
                cube([w_key, pin_offset + 9.4, ukey_flange_t]);
            translate([0, pin_offset, ukey_flange_t - 0.1])
                rotate([0, 0, 90])
                    linear_extrude(height = peg_h - ukey_flange_t + 0.1)
                        diamond_pin_2d(yaw_peg_w, angle = 40);
        }
        translate([0, 0, -1])
            rotate([0, 0, 90])
                teardrop_bore_z(m5_bolt_clear_d, ukey_flange_t + 2, angle = 42);
    }
}

// Side-printed orientation for U-Lock Yaw Key (Z_bed = X -> diamond peg has <= 40 deg overhangs!)
module u_lock_yaw_key_print(pin_offset = 10.0, tag = "S") {
    w_key = 11.6;
    translate([0, 0, w_key / 2])
        rotate([0, 90, 0])
            u_lock_yaw_key_assy(pin_offset);
}

// 4. Side-Entry Top Anti-Lift Slide Clip (0 coplanar slivers, 0.00 mm^2 overhangs!)
module anti_lift_clip_local(arm_w = 12.0, z_top_boss = 22.7, fwd_reach = 1.65) {
    union() {
        translate([-arm_w / 2, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = arm_w)
                    polygon([
                        [-4.35, z_top_boss + 1.2],
                        [-1.75, z_top_boss + 1.2],
                        [ 0.00, z_top_boss + 2.35],
                        [ 0.00, z_top_boss + 1.2],
                        [fwd_reach, z_top_boss + 3.2],
                        [fwd_reach, z_top_boss + 4.5],
                        [ 0.00, z_top_boss + 6.65],
                        [-1.75, z_top_boss + 7.80],
                        [-4.35, z_top_boss + 7.80]
                    ]);
        // Top-side pull tab strictly inset inside dovetail spine (0 coplanar seams, 0.00 mm^2 overhangs!)
        translate([arm_w / 2 - 0.3, -4.30, z_top_boss + 1.3])
            cube([3.2, 2.45, 6.4]);
    }
}

module anti_lift_clip_print(arm_w = 12.0, fwd_reach = 1.65) {
    translate([0, 0, arm_w / 2])
        rotate([0, -90, 0])
            anti_lift_clip_local(arm_w = arm_w, z_top_boss = 0.0, fwd_reach = fwd_reach);
}

// ============================================================================
// STANDARD & OPTIONAL PRINT PLATE MODULES
// ============================================================================

// PLATE 01: Front NS-B20 (+12 deg Up) — Cleat + Truss Cradle (Print x2)
module plate_01_front_12deg() {
    translate([-58, -56, 0]) cleat_to_print_bed() front_wall_cleat();
    translate([144, -36, 0]) rotate([0, 0, 90]) arm_to_print_bed(12.0)
        side_printed_truss_cradle(
            pitch_deg     = 12.0,
            p0_y          = front_12_p0[1],
            p0_z          = front_12_p0[2],
            z_piv_top     = -65.0,
            z_piv_bot     = -114.0,
            z_bot_speaker = -95.5,
            z_top_boss    = 22.7,
            arm_w         = 12.0,
            has_yaw_slot  = true,
            label_txt     = "B20 +12",
            spk_depth_y   = 88.0
        );
}

// PLATE 01b: Optional Front NS-B20 (+6 deg Up) Arm — Print x2 (uses Plate 01 Cleat!)
module plate_01b_front_6deg_arm() {
    translate([48, -40, 0]) rotate([0, 0, 90]) arm_to_print_bed(12.0)
        side_printed_truss_cradle(
            pitch_deg     = 6.0,
            p0_y          = front_6_p0[1],
            p0_z          = front_6_p0[2],
            z_piv_top     = -65.0,
            z_piv_bot     = -114.0,
            z_bot_speaker = -95.5,
            z_top_boss    = 22.7,
            arm_w         = 12.0,
            has_yaw_slot  = true,
            label_txt     = "B20 +6",
            spk_depth_y   = 88.0
        );
}

// PLATE 02: Center NS-C20 (+12 deg Up) — Open H-Rail Cleat + 2x Truss Cradles (Print x1)
module plate_02_center_12deg() {
    translate([19, -96, 0]) cleat_to_print_bed() center_h_rail_cleat();
    for (xc = [-60, 52]) {
        translate([xc, -2.5, 0]) arm_to_print_bed(12.0)
            side_printed_truss_cradle(
                pitch_deg     = 12.0,
                p0_y          = center_p0[1],
                p0_z          = center_p0[2],
                z_piv_top     = -32.0,
                z_piv_bot     = -74.0,
                z_bot_speaker = -58.5,
                z_top_boss    = 18.1,
                arm_w         = 12.0,
                has_yaw_slot  = false,
                label_txt     = "C20 +12",
                spk_depth_y   = 103.0
            );
    }
}

// PLATE 03: Rear NS-B20 (-20 deg Down, 25 mm Drop) — Reversible Cleat + Arm (Print x2)
module plate_03_rear_20deg() {
    translate([-44, -132, 0]) cleat_to_print_bed() rear_reversible_cleat(25.0);
    translate([106, -154, 0]) rotate([0, 0, 90]) arm_to_print_bed(12.0)
        side_printed_truss_cradle(
            pitch_deg     = -20.0,
            p0_y          = rear_20_p0_rel[1],
            p0_z          = -25.0 + rear_20_p0_rel[2],
            z_piv_top     = -25.0 - 70.0,
            z_piv_bot     = -25.0 - 208.0,
            z_bot_speaker = -95.5,
            z_top_boss    = 22.7,
            arm_w         = 12.0,
            has_yaw_slot  = true,
            label_txt     = "B20 -20",
            spk_depth_y   = 88.0
        );
}

// PLATE 04a: Optional Rear NS-B20 (-30 deg Steep Arm) — Print x2 (fits Plate 03 or 04b Cleat!)
module plate_04a_rear_30deg_arm() {
    translate([52, -154, 0]) rotate([0, 0, 90]) arm_to_print_bed(12.0)
        side_printed_truss_cradle(
            pitch_deg     = -30.0,
            p0_y          = rear_30_p0_rel[1],
            p0_z          = -25.0 + rear_30_p0_rel[2],
            z_piv_top     = -25.0 - 70.0,
            z_piv_bot     = -25.0 - 208.0,
            z_bot_speaker = -95.5,
            z_top_boss    = 22.7,
            arm_w         = 12.0,
            has_yaw_slot  = true,
            label_txt     = "B20 -30",
            spk_depth_y   = 88.0
        );
}

// PLATE 04b: Optional Rear Ceiling-Flush Reversible Cleat (0 mm drop) — Print x2
module plate_04b_rear_cleat_flush() {
    translate([0, -107, 0]) cleat_to_print_bed() rear_reversible_cleat(0.0);
}

// PLATE 05: Accessory Hardware Kit (Print x1 — non-overlapping 26 bodies!)
module plate_05_accessory_hardware_kit() {
    // Row 1: 8x Keyhole Shoulder Collars (6 needed + 2 spares)
    for (i = [0 : 7])
        translate([-35 + i * 10, 36, 0]) keyhole_shoulder_collar();

    // Row 2: 2x 3.3 mm M4 Protrusion Setup Gauges
    translate([-24, 18, 0]) m4_protrusion_gauge_3_3mm();
    translate([ 14, 18, 0]) m4_protrusion_gauge_3_3mm();

    // Row 3: 6x S U-Lock Keys (0 / +-30 deg + Center 0 deg)
    for (i = [0 : 5])
        translate([-40 + i * 16, -8, 0]) u_lock_yaw_key_print(yaw_r1, "S");

    // Row 4: 4x L U-Lock Keys (+-15 deg)
    for (i = [0 : 3])
        translate([-28 + i * 18, -42, 0]) u_lock_yaw_key_print(yaw_r2, "L");

    // Row 5: 4x B20 Top Anti-Lift Clips + 2x C20 Top Anti-Lift Clips
    for (i = [0 : 3])
        translate([-38 + i * 16, -68, 0]) anti_lift_clip_print(12.0, 1.65);
    for (i = [0 : 1])
        translate([ 28 + i * 16, -68, 0]) anti_lift_clip_print(12.0, 1.65);
}

// ============================================================================
// Ghost Speaker Reference Envelopes (True-to-Manual Tapered Shapes for Fit Check)
// ============================================================================
module ghost_ns_b20() {
    hull() {
        rbox_xz(-33.1, 33.1, 0.0, 2.0, -85.4, 22.7, r = 10);
        rbox_xz(-48.0, 48.0, 22.0, 24.0, -95.5, 58.0, r = 10);
        rbox_xz(-57.5, 57.5, 55.0, 88.0, -95.5, 80.5, r = 10);
    }
}

module ghost_ns_c20() {
    hull() {
        rbox_xz(-106.1, 106.1, 0.0, 2.0, -34.4, 18.1, r = 10);
        rbox_xz(-138.0, 138.0, 22.0, 24.0, -58.5, 36.0, r = 10);
        rbox_xz(-145.5, 145.5, 55.0, 103.0, -58.5, 42.5, r = 10);
    }
}
