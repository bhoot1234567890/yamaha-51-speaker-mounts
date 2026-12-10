// ============================================================================
// Yamaha NS-P20 (4x NS-B20 + 1x NS-C20) 5.1 Home Theatre 3D-Printed Wall Mounts
// Parametric OpenSCAD Master Library
//
// Official Yamaha Speaker Dimensions:
//   NS-B20 (FL, FR, RL, RR): 115 (W) x 176 (H) x 88 (D) mm, 0.48 kg
//     - Single centered vertical keyhole: lock slot 80.5 mm from top (95.5 mm from bottom)
//     - Flat rear mounting boss: ~66.2 (W) x 108.1 (H) mm (z_s in [-85.4, +22.7])
//     - Rear wire terminal pocket: ~32 mm wide centered at bottom (z_s in [-88, -10])
//   NS-C20 (Center):         291 (W) x 101 (H) x 103 (D) mm, 0.68 kg
//     - Dual rear keyholes: 150.0 mm center-to-center (+-75.0 mm), lock slot 42.5 mm from top
//     - Flat rear mounting face: ~212.3 (W) x 52.6 (H) mm (z_s in [-34.4, +18.1])
//     - Rear wire terminal cup: x_s in [+18.5, +49.2], z_s in [-21.3, +5.1]
//
// Coordinate Conventions:
//   World Wall Frame (X_w, Y_w, Z_w):
//     Y_w = 0 is the vertical room wall; +Y_w points out into the room.
//     +Z_w points straight UP toward the ceiling.
//     +X_w points RIGHT when facing the wall from inside the room.
//   Print Orientation Transform `to_print_bed()`:
//     Rotates +90 deg about X (`rotate([90, 0, 0])`) so the flat wall face (Y_w = 0)
//     lies flat on the Z_print = 0 build plate with ZERO supports required.
// ============================================================================

$fn = 64;

// --- Hardware & Tolerance Parameters (FDM Tuned for 0.4mm nozzle, PETG / PLA+) ---
wall_plate_t       = 5.5;   // Wall flange thickness (mm)
wall_screw_d       = 4.8;   // #8 / M4.5 wall anchor screw shaft clearance (mm)
wall_screw_cs_d    = 9.6;   // Wall screw countersink head diameter (mm)
wall_screw_cs_h    = 2.6;   // Countersink depth (mm)

m4_bolt_clear_d    = 4.35;  // M4 keyhole machine screw clearance bore (mm)
m4_friction_d      = 3.85;  // Rear Nyloc-style self-threading friction lock bore (mm)
m4_nut_af          = 7.30;  // M4 hex nut across-flats pocket width (7.0mm nut + 0.30mm tol)
m4_nut_t           = 3.80;  // M4 hex nut pocket thickness (3.2mm nut + 0.60mm tol)
m4_face_wall_t     = 8.8;   // Solid faceplate thickness in front of captive M4 nut (mm)
keyhole_protrusion = 6.0;   // Yamaha manual spec: 6 mm screw head protrusion

// ============================================================================
// Utility Geometry Helpers
// ============================================================================

// Right-handed transform placing Y_w = 0 flat on the Z = 0 build plate
module to_print_bed() {
    rotate([90, 0, 0]) children();
}

// Local speaker keyhole frame -> World Wall Frame
module speaker_pose(p0, pitch_deg, yaw_deg=0) {
    translate(p0)
        rotate([0, 0, yaw_deg])
            rotate([pitch_deg, 0, 0])
                children();
}

// Projects any convex 3D child in Y_w > 0 straight back along -Y_w onto the Y_w = 0 wall plane.
// Produces 100% vertical side walls in print orientation (0 deg overhang) and exact flush speaker face.
module project_to_wall() {
    intersection() {
        translate([-500, 0, -500]) cube([1000, 500, 1000]);
        hull() {
            children();
            scale([1, 0.0001, 1]) children();
        }
    }
}

// Rounded 3D box in local coords: X in [x0, x1], Y in [y0, y1], Z in [z0, z1], rounded in X-Z plane
module rbox_xz(x0, x1, y0, y1, z0, z1, r=4) {
    w = x1 - x0;
    h = z1 - z0;
    d = y1 - y0;
    rr = min(r, min(w/2 - 0.05, h/2 - 0.05));
    translate([(x0+x1)/2, y0, (z0+z1)/2])
        rotate([-90, 0, 0])
            linear_extrude(height = d)
                offset(r = rr)
                    square([w - 2*rr, h - 2*rr], center = true);
}

// Rounded 3D wall plate on Y_w in [0, t], X_w in [x0, x1], Z_w in [z0, z1]
module wall_plate_xz(x0, x1, z0, z1, t=wall_plate_t, r=6) {
    rbox_xz(x0, x1, 0, t, z0, z1, r=r);
}

// Countersunk wall screw cutout along +Y_w at (xw, zw), with optional vertical leveling slot `slot_dz`
module wall_screw_hole(xw, zw, plate_t=wall_plate_t, slot_dz=0) {
    translate([xw, 0, zw]) {
        // Through shaft hole
        hull() {
            for (dz = [-slot_dz, slot_dz])
                translate([0, -1, dz])
                    rotate([-90, 0, 0])
                        cylinder(d = wall_screw_d, h = plate_t + 20);
        }
        // 90-deg countersink + extended head/driver relief cylinder along +Y_w
        hull() {
            for (dz = [-slot_dz, slot_dz])
                translate([0, plate_t - wall_screw_cs_h, dz])
                    rotate([-90, 0, 0]) {
                        cylinder(d1 = wall_screw_d, d2 = wall_screw_cs_d, h = wall_screw_cs_h + 0.05);
                        translate([0, 0, wall_screw_cs_h])
                            cylinder(d = wall_screw_cs_d + 2.4, h = 120);
                    }
        }
    }
}

// Side-entry Captive M4 Hex Nut + M4 Keyhole Bolt Cutout in local speaker coordinates
// Uses a steep 32-deg peaked gable roof along the side insertion chute so the slot prints
// cleanly with minimal overhang, while keeping a flat bearing seat directly at (x_c, z_c).
module m4_keyhole_captive_nut_cutout(x_c=0, z_c=0, side_dir=1, slot_len=36) {
    nut_r = m4_nut_af / sqrt(3);
    y_nut_front = -m4_face_wall_t;
    y_nut_back  = -m4_face_wall_t - m4_nut_t;

    translate([x_c, 0, z_c]) {
        // 1. Front M4 bolt clearance hole
        translate([0, y_nut_back - 0.4, 0])
            rotate([-90, 0, 0])
                cylinder(d = m4_bolt_clear_d, h = m4_face_wall_t + m4_nut_t + 3.0);

        // 2. Rear Nyloc-style friction pilot bore (prevents vibration loosening)
        translate([0, y_nut_back - 4.2, 0])
            rotate([-90, 0, 0])
                cylinder(d = m4_friction_d, h = 4.6);

        // 3. Flat bearing hex pocket at x=0 (only ~8.4 mm span -> bridges cleanly)
        translate([0, y_nut_back, 0])
            rotate([-90, 0, 0])
                cylinder(r = nut_r, h = m4_nut_t, $fn = 6);

        // 4. Side insertion chute with steep self-supporting triangular gable roof (+y_s)
        //    From x = 0 to side_dir * slot_len; leaves >= 2.6 mm solid faceplate at y_s = 0
        hull() {
            translate([side_dir * 3.8, y_nut_back, 0])
                rotate([-90, 0, 0])
                    cylinder(r = nut_r, h = m4_nut_t, $fn = 6);
            translate([side_dir * slot_len, y_nut_back, 0])
                rotate([-90, 0, 0])
                    cylinder(r = nut_r, h = m4_nut_t, $fn = 6);
            // Steep ridge peak along +y_s (6.2 mm taller -> <=43 deg overhang even with +-15 yaw!)
            translate([side_dir * 3.8, y_nut_front + 6.2, 0])
                rotate([0, 90, 0])
                    cylinder(d = 0.8, h = 0.2, center = true, $fn = 12);
            translate([side_dir * slot_len, y_nut_front + 6.2, 0])
                rotate([0, 90, 0])
                    cylinder(d = 0.8, h = 0.2, center = true, $fn = 12);
        }
    }
}

// Shallow recessed back-face text engraving on Y_w = 0 (cuts Y_w = -0.2 .. +0.6, 0.6 mm deep)
// Oriented so text reads left-to-right, right-side-up when looking directly at the back plate!
module wall_back_label(txt, xw, zw, sz=5.0) {
    translate([xw, -0.2, zw])
        rotate([-90, 0, 0])
            mirror([0, 1, 0])
                linear_extrude(height = 0.8)
                    text(txt, size = sz, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

// Vertical 26-deg Dovetail Profile (2D in X-Y plane, extruded along +Z_s)
// Mouth at y_front (narrow width `w_front`), floor at y_back (wide width `w_back`)
// Note: 26 deg flare guarantees <= 40 deg overhang on BOTH sides even with +-15 deg yaw!
module dovetail_2d(w_front, w_back, y_back, y_front, taper=0) {
    polygon([
        [-w_back/2  - taper, y_back],
        [ w_back/2  + taper, y_back],
        [ w_front/2 + taper, y_front],
        [-w_front/2 - taper, y_front]
    ]);
}

// ============================================================================
// PART 1: NS-B20 Front Wall Mount (+12 deg Upward Tilt) — Print x2 (FL & FR)
// ============================================================================
module ns_b20_front_mount(pitch_deg = 12.0, y_offset = 22.0) {
    p0 = [0, y_offset, 0];

    difference() {
        union() {
            // 1. Wall Flange Baseplate (90 mm wide x 98 mm tall, hidden behind 115x176 speaker)
            wall_plate_xz(-45, 45, -84, 14, t = wall_plate_t, r = 7);

            // 2. Side Buttress Gussets connecting legs/pedestal to wall ears
            //    Kept strictly below Z_w = -12 so M4 nut entry at Z_w = 0 and screws at Z_w = -5/-50 are 100% open!
            for (sx = [-1, 1]) {
                hull() {
                    rbox_xz(sx*25, sx*28, 0, 14, -76, -60, r = 1.5);
                    rbox_xz(sx*25, sx*42, 0, wall_plate_t, -76, -62, r = 1.5);
                }
                hull() {
                    rbox_xz(sx*25, sx*28, 0, 14, -34, -14, r = 1.5);
                    rbox_xz(sx*25, sx*42, 0, wall_plate_t, -34, -22, r = 1.5);
                }
            }

            // 3. Inverted-U Angled Speaker Pedestal projected cleanly to Y_w = 0
            project_to_wall()
                speaker_pose(p0, pitch_deg, 0)
                    rbox_xz(-28, 28, -1.0, 0.0, -14, 20, r = 5);

            //    Left & Right vertical legs (36mm wide x 82mm tall central open terminal/wire bay)
            for (sx = [-1, 1]) {
                project_to_wall()
                    speaker_pose(p0, pitch_deg, 0)
                        rbox_xz(sx > 0 ? 18 : -28, sx > 0 ? 28 : -18, -1.0, 0.0, -102.0, -10, r = 3);
            }

            // 4. Dual Bottom Anti-Rotation Support Pads with 45-deg Self-Supporting Print Gusset (z_s = -96.5 mm)
            //    Protrudes 16 mm forward with 45-deg lower rib (<=35 deg print overhang -> 0 supports!)
            speaker_pose(p0, pitch_deg, 0) {
                for (sx = [-1, 1]) {
                    x_in  = sx > 0 ? 15 : -28;
                    x_out = sx > 0 ? 28 : -15;
                    hull() {
                        rbox_xz(x_in, x_out, -2, 16, -101.5, -96.5, r = 2.0);
                        rbox_xz(x_in, x_out, -4,  1, -116.5, -96.5, r = 2.0);
                    }
                }
            }
            //    Connect sole gusset cleanly back to wall plane
            project_to_wall()
                speaker_pose(p0, pitch_deg, 0)
                    for (sx = [-1, 1])
                        rbox_xz(sx > 0 ? 18 : -28, sx > 0 ? 28 : -18, -1.0, 0.0, -116.5, -96.5, r = 2.0);
        }

        // --- Cutouts ---
        // A. M4 Keyhole Bolt + Side-Entry Captive M4 Hex Nut
        speaker_pose(p0, pitch_deg, 0)
            m4_keyhole_captive_nut_cutout(0, 0, side_dir = 1, slot_len = 34);

        // B. 4x Countersunk Wall Screw Holes (X = +-36.5 mm, completely unobstructed!)
        wall_screw_hole(-36.5,  -5.0, wall_plate_t, slot_dz = 0.0);
        wall_screw_hole( 36.5,  -5.0, wall_plate_t, slot_dz = 1.2);
        wall_screw_hole(-36.5, -50.0, wall_plate_t, slot_dz = 0.0);
        wall_screw_hole( 36.5, -50.0, wall_plate_t, slot_dz = 0.8);

        // C. Clean flat back plane Y_w >= 0
        translate([-200, -100, -300]) cube([400, 100, 600]);

        // D. Flush Back Engraving
        wall_back_label("^ TOP", 0, 5.5, sz = 4.5);
        wall_back_label("NS-B20", 0, -3.5, sz = 4.5);
        wall_back_label("FRONT +12", 0, -10.5, sz = 3.8);
    }
}

// ============================================================================
// PART 2: NS-C20 Center Wall Mount (+12 deg Upward Tilt, 150mm Dual Keyhole)
// ============================================================================
module ns_c20_center_mount(pitch_deg = 12.0, y_offset = 20.0) {
    p0 = [0, y_offset, 0];

    difference() {
        union() {
            // 1. Sleek H-Bridge Wall Plate (182 mm wide x 64 mm tall — hidden behind 291x101 speaker)
            wall_plate_xz(-91, 91, -50, 14, t = wall_plate_t, r = 7);

            //    Upper & split-lower stiffening ribs (leaves middle open for terminals + bottom center cable pass!)
            rbox_xz(-64, 64, 0, 8.5, 6, 13.5, r = 2.5);
            rbox_xz(-64, -14, 0, 8.5, -49.5, -42, r = 2.5);
            rbox_xz( 14,  64, 0, 8.5, -49.5, -42, r = 2.5);

            // 2. Twin Keyhole Towers at X = -75.0 mm and +75.0 mm (28 mm wide each)
            for (sx = [-1, 1]) {
                xc = sx * 75.0;
                project_to_wall()
                    speaker_pose(p0, pitch_deg, 0)
                        rbox_xz(xc - 14, xc + 14, -1.0, 0.0, -64.5, 16.5, r = 4);

                // Bottom Support Pads under NS-C20 flat underside with 45-deg self-supporting print gusset
                speaker_pose(p0, pitch_deg, 0) {
                    hull() {
                        rbox_xz(xc - 14, xc + 14, -2, 16, -64.5, -59.5, r = 2.0);
                        rbox_xz(xc - 14, xc + 14, -4,  1, -78.5, -59.5, r = 2.0);
                    }
                }
                project_to_wall()
                    speaker_pose(p0, pitch_deg, 0)
                        rbox_xz(xc - 14, xc + 14, -1.0, 0.0, -78.5, -59.5, r = 3.0);
            }
        }

        // --- Cutouts ---
        // A. Dual M4 Keyhole Bolts + Outer-Side-Entry Captive M4 Hex Nuts at X = +-75.0 mm
        speaker_pose(p0, pitch_deg, 0) {
            m4_keyhole_captive_nut_cutout(-75.0, 0, side_dir = -1, slot_len = 20);
            m4_keyhole_captive_nut_cutout( 75.0, 0, side_dir =  1, slot_len = 20);
        }

        // B. 3x Central Unobstructed Countersunk Wall Screw Holes
        wall_screw_hole(-42.0, -18.0, wall_plate_t, slot_dz = 0.0);
        wall_screw_hole(  0.0, -26.0, wall_plate_t, slot_dz = 0.0);
        wall_screw_hole( 42.0, -18.0, wall_plate_t, slot_dz = 1.5);

        // C. Clean flat back plane Y_w >= 0
        translate([-300, -100, -300]) cube([600, 100, 600]);

        // D. Flush Back Engraving
        wall_back_label("^ TOP   |   NS-C20 CENTER +12 UP   |   150mm KEYHOLES", 0, -4.0, sz = 4.2);
    }
}

// ============================================================================
// PART 3 & 4: NS-B20 Rear Ceiling-Edge Wall Mount (-20 deg Down, +-15 deg Inward)
//   Top edge Z_w = 0 sits FLUSH against the wall-ceiling corner!
//   `side_label`: "RL" -> yaw_deg = +15, "RR" -> yaw_deg = -15
// ============================================================================
module ns_b20_rear_ceiling_mount(yaw_deg = 15.0, side_label = "RL", pitch_deg = -20.0) {
    p0 = [0, 48.0, -76.0];
    slot_dir = (yaw_deg >= 0) ? 1 : -1;

    difference() {
        union() {
            // 1. Ceiling-Flush Wall Plate (74 mm wide top flange flush at Z_w = 0; 96 mm lower ears)
            intersection() {
                translate([-200, 0, -300]) cube([400, 200, 300]);
                union() {
                    rbox_xz(-37, 37, 0, wall_plate_t, -164, -4, r = 6);
                    rbox_xz(-37, 37, 0, wall_plate_t, -14, 0, r = 0.8);
                    rbox_xz(-48, 48, 0, wall_plate_t, -110, -74, r = 6);
                }
            }

            // 2. Upper Vertical Gusset Fins (stopped at Z_w = -31 mm so top screws at Z_w = -18 are 100% open!)
            for (xw = [-16, 16]) {
                hull() {
                    rbox_xz(xw - 3, xw + 3, 0, wall_plate_t, -62, -31, r = 1.2);
                    rbox_xz(xw - 3, xw + 3, 0, 34, -68, -54, r = 1.2);
                }
            }

            // 3. Angled Speaker Pedestal projected cleanly along -Y_w to Y_w = 0:
            //    a) Main upper keyhole contact pad (z_s in [-14, +21.5], flush at y_s = 0)
            project_to_wall()
                speaker_pose(p0, pitch_deg, yaw_deg)
                    rbox_xz(-28, 28, -1.0, 0.0, -14, 21.5, r = 5);

            //    b) Recessed Top Dovetail Safety Keeper Housing (z_s in [19.0, 38.5], stepped back at y_s = -2.5 mm)
            project_to_wall()
                speaker_pose(p0, pitch_deg, yaw_deg)
                    rbox_xz(-19, 19, -13.5, -2.5, 19.0, 38.5, r = 3.0);

            //    c) Left & Right vertical legs (leaves 36 mm central open terminal/wire channel!)
            for (sx = [-1, 1]) {
                project_to_wall()
                    speaker_pose(p0, pitch_deg, yaw_deg)
                        rbox_xz(sx > 0 ? 18 : -28, sx > 0 ? 28 : -18, -1.0, 0.0, -102.0, -10, r = 3);
            }

            // 4. Dual Bottom Anti-Rotation Support Pads (z_s = -96.5 mm, protruding y_s = 0..26 mm)
            speaker_pose(p0, pitch_deg, yaw_deg) {
                for (sx = [-1, 1]) {
                    x_in  = sx > 0 ? 14 : -28;
                    x_out = sx > 0 ? 28 : -14;
                    hull() {
                        rbox_xz(x_in, x_out, -2, 20, -102.0, -96.5, r = 2.0);
                        rbox_xz(x_in + (sx>0?0:2), x_out - (sx>0?2:0), 20, 26, -101.0, -96.5, r = 2.0);
                    }
                }
            }
        }

        // --- Cutouts ---
        // A. Central Rear Terminal & Wire Channel Cleanup (16 mm deep recess behind terminals,
        //    clamped to y_s >= -16 so it never breaks out through the angled side leg!)
        intersection() {
            translate([-200, wall_plate_t + 6.0, -300]) cube([400, 200, 400]);
            speaker_pose(p0, pitch_deg, yaw_deg)
                rbox_xz(-16.5, 16.5, -16, 40, -120, -14.2, r = 3);
        }

        // B. M4 Keyhole Bolt + Side-Entry Captive M4 Hex Nut
        speaker_pose(p0, pitch_deg, yaw_deg)
            m4_keyhole_captive_nut_cutout(0, 0, side_dir = slot_dir, slot_len = 34);

        // C. Vertical Drop-In 26-deg Dovetail Pocket for Safety Keeper Wedge!
        //    Drops straight down from top (z_s = 38.5 -> 23.0); 26-deg dovetail mechanically prevents ANY forward (+y_s) pull-out!
        speaker_pose(p0, pitch_deg, yaw_deg) {
            // Tapered dovetail pocket (slightly wider at top z_s=39 than floor z_s=23 for smooth insertion)
            hull() {
                translate([0, 0, 23.0])
                    linear_extrude(height = 0.2)
                        dovetail_2d(12.5, 20.3, -10.5, -2.0, taper = 0.0);
                translate([0, 0, 39.5])
                    linear_extrude(height = 0.2)
                        dovetail_2d(12.5, 20.3, -10.5, -2.0, taper = 0.35);
            }
            // Snap-fit retention detent recesses on BOTH dovetail side flanks (y_s = -6.2, z_s = 28.5)
            for (sx = [-1, 1]) {
                translate([sx * 8.1, -6.2, 28.5])
                    sphere(r = 1.4, $fn = 24);
            }
        }

        // D. 4x Countersunk Wall Screw Holes
        wall_screw_hole(-25.0, -18.0, wall_plate_t, slot_dz = 0.0);
        wall_screw_hole( 25.0, -18.0, wall_plate_t, slot_dz = 1.2);
        wall_screw_hole(-41.5, -92.0, wall_plate_t, slot_dz = 0.0);
        wall_screw_hole( 41.5, -92.0, wall_plate_t, slot_dz = 0.8);

        // E. Clean flat back plane Y_w >= 0 and ceiling plane Z_w <= 0
        translate([-200, -100, -300]) cube([400, 100, 600]);
        translate([-200, -10, 0.001]) cube([400, 200, 100]);

        // F. Flush Back Engraving + Unambiguous Placement Guide
        pos_hint = (yaw_deg >= 0) ? "PLACE: RIGHT OF BACK WALL" : "PLACE: LEFT OF BACK WALL";
        wall_back_label("^^^ FLUSH TO CEILING ^^^", 0, -6.5, sz = 3.2);
        wall_back_label(str("NS-B20  ", side_label, "  -20 DN"), 0, -34.0, sz = 3.2);
        wall_back_label(pos_hint, 0, -41.5, sz = 2.7);
        wall_back_label("AIMS INWARD", 0, -48.0, sz = 2.9);
    }
}

// ============================================================================
// PART 5: Accessory Hardware Kit (Prints flat on bed, 0 supports!)
//   - 2x 6.0 mm M4 Keyhole Protrusion Setup Fork Gauges
//   - 2x Rear Drop-In Dovetail Safety Keeper Wedges (STD: +25.0 mm tongue height)
//   - 2x Rear Drop-In Dovetail Safety Keeper Wedges (SNUG: +23.8 mm tongue height)
// ============================================================================

module m4_protrusion_gauge_6mm() {
    difference() {
        hull() {
            cylinder(d = 15, h = keyhole_protrusion);
            translate([16, 0, 0]) cylinder(d = 12, h = keyhole_protrusion);
        }
        hull() {
            translate([0, 0, -1]) cylinder(d = 4.6, h = keyhole_protrusion + 2);
            translate([-10, 0, -1]) cylinder(d = 4.6, h = keyhole_protrusion + 2);
        }
        translate([16, 0, -1]) cylinder(d = 5.0, h = keyhole_protrusion + 2);
        translate([8.0, 0, keyhole_protrusion - 0.5])
            linear_extrude(height = 0.7)
                text("6mm", size = 3.2, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

// Drop-in Vertical 26-deg Dovetail Safety Keeper Wedge for Rear Ceiling Mounts
// Positioned in speaker local frame at (0, y_s, z_s) for assembly checks,
// AND includes `rear_safety_keeper_wedge_print()` rotated flat on its dovetail back (Z_bed = +y_s)
// so BOTH the 26-deg dovetail taper and the flat locking tongue print with ZERO overhangs!
module rear_safety_keeper_wedge(tongue_drop = 0.0, tag = "STD") {
    z_base = 23.0;
    h_dove = 15.5;  // z_s = 23.0 .. 38.5
    tongue_z0 = 24.5 - tongue_drop; // STD: 24.5 mm, SNUG: 23.3 mm (boss ends at 22.7 mm!)
    tongue_z1 = tongue_z0 + 5.0;

    difference() {
        union() {
            // 1. Tapered 26-deg Dovetail Body (y_s = -10.2 .. -2.2, z_s = 23.0 .. 38.5)
            hull() {
                translate([0, 0, z_base])
                    linear_extrude(height = 0.2)
                        dovetail_2d(11.8, 19.6, -10.2, -2.2, taper = -0.1);
                translate([0, 0, z_base + h_dove])
                    linear_extrude(height = 0.2)
                        dovetail_2d(11.8, 19.6, -10.2, -2.2, taper = 0.22);
            }

            // 2. Top Finger Pull Cap (y_s = -10.2 .. -2.0, z_s = 38.5 .. 42.5)
            rbox_xz(-9.5, 9.5, -10.2, -2.0, z_base + h_dove - 0.1, z_base + h_dove + 4.0, r = 1.8);

            // 3. Contoured Forward Locking Tongue:
            //    Underside sits at z_s = 24.5 mm (STD) / 23.3 mm (SNUG) at y_s = 0.0 mm,
            //    then sweeps upward at ~60 deg to y_s = +7.5 mm (z_s = 37.5) matching speaker bevel!
            //    Full-height web to z_s = 38.5 gives 0.0 mm^3 collision AND <10 deg print overhang!
            hull() {
                translate([-5.5, -2.5, tongue_z0]) cube([11.0, 2.5, 38.5 - tongue_z0]);
                translate([-5.5,  6.0, tongue_z0 + 13.0]) cube([11.0, 1.5, 39.2 - (tongue_z0 + 13.0)]);
            }

            // 4. Side click-detent bumps on dovetail flanks (y_s = -6.2, z_s = 28.5 — stays strictly above bed Z = 0!)
            for (sx = [-1, 1]) {
                intersection() {
                    translate([sx * 7.8, -6.2, 28.5]) sphere(r = 1.15, $fn = 24);
                    translate([sx > 0 ? 6.0 : -11.0, -9.5, 25.0]) cube([5.0, 6.5, 7.0]);
                }
            }
        }
        // Pull-tab finger hole + recessed bottom label on y_s = -10.2 (prints flat on bed!)
        translate([0, -6.1, z_base + h_dove + 2.2])
            rotate([90, 0, 0])
                cylinder(d = 3.2, h = 14, center = true);
        translate([0, -10.2 - 0.2, z_base + 5.0])
            rotate([-90, 0, 0])
                mirror([0, 1, 0])
                    linear_extrude(height = 0.8)
                        text(tag, size = 3.4, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

// Flat print orientation for keeper wedge: dovetail back (y_s = -10.2) sits flat on Z_bed = 0!
module rear_safety_keeper_wedge_print(tongue_drop = 0.0, tag = "STD") {
    rotate([90, 0, 0])
        translate([0, 10.2, -31.0])
            rear_safety_keeper_wedge(tongue_drop = tongue_drop, tag = tag);
}

module accessory_hardware_kit() {
    // 2x 6.0mm Setup Gauges
    translate([-26,  24, 0]) m4_protrusion_gauge_6mm();
    translate([ 14,  24, 0]) m4_protrusion_gauge_6mm();

    // 2x Standard Safety Keeper Wedges (RL + RR)
    translate([-22, -4, 0]) rear_safety_keeper_wedge_print(tongue_drop = 0.0, tag = "STD");
    translate([ 12, -4, 0]) rear_safety_keeper_wedge_print(tongue_drop = 0.0, tag = "STD");

    // 2x Snug Safety Keeper Wedges
    translate([-22, -32, 0]) rear_safety_keeper_wedge_print(tongue_drop = 1.2, tag = "SNUG");
    translate([ 12, -32, 0]) rear_safety_keeper_wedge_print(tongue_drop = 1.2, tag = "SNUG");
}

// ============================================================================
// Ghost Speaker Reference Models (True-to-Manual Tapered Envelopes for Fit Check)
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
