include <yamaha_mounts_lib.scad>

// Full 3D Fit-Check Assembly (Mounted Wall/Ceiling View, NOT for printing)
// Demonstrates v2 2-piece Wall Cleats + Side-Printed Open Warren Truss Cradles +
// U-Lock Yaw Keys + Side-Entry Top Anti-Lift Clips + Ghost Speaker Cabinets.

module pivot_yaw(yaw_deg) {
    translate([0, cleat_y_piv, 0])
        rotate([0, 0, yaw_deg])
            translate([0, -cleat_y_piv, 0])
                children();
}

// --- 1. Front Left NS-B20 (+12 deg UP, +15 deg INWARD yaw) at X = -250, Z = -200 ---
translate([-250, 0, -200]) {
    color("#2c3e50") front_wall_cleat();
    pivot_yaw(15.0) {
        color("#16a085")
            side_printed_truss_cradle(
                pitch_deg = 12.0, p0_y = front_12_p0[1], p0_z = front_12_p0[2],
                z_piv_top = -65.0, z_piv_bot = -114.0, z_bot_speaker = -95.5,
                z_top_boss = 22.7, arm_w = 12.0, has_yaw_slot = true, label_txt = "B20 +12", spk_depth_y = 88.0
            );
        color("#e67e22")
            translate([0, cleat_y_piv, -114.0 - cleat_bot_shelf_t - ukey_flange_t])
                u_lock_yaw_key_assy(yaw_r2);
        color("#e67e22")
            speaker_pose(front_12_p0, 12.0, 0)
                anti_lift_clip_local(12.0, 22.7, 1.65);
        %speaker_pose(front_12_p0, 12.0, 0) ghost_ns_b20();
    }
}

// --- 2. Center NS-C20 (+12 deg UP, 150 mm Dual Keyhole) at X = 0, Z = -200 ---
translate([0, 0, -200]) {
    color("#2c3e50") center_h_rail_cleat();
    for (sx = [-1, 1]) {
        translate([sx * 75.0, 0, 0]) {
            color("#16a085")
                side_printed_truss_cradle(
                    pitch_deg = 12.0, p0_y = center_p0[1], p0_z = center_p0[2],
                    z_piv_top = -32.0, z_piv_bot = -74.0, z_bot_speaker = -58.5,
                    z_top_boss = 18.1, arm_w = 12.0, has_yaw_slot = false, label_txt = "C20 +12", spk_depth_y = 103.0
                );
            color("#e67e22")
                translate([0, cleat_y_piv, -74.0 - cleat_bot_shelf_t - ukey_flange_t])
                    u_lock_yaw_key_assy(yaw_r1);
            color("#e67e22")
                speaker_pose(center_p0, 12.0, 0)
                    anti_lift_clip_local(12.0, 18.1, 1.65);
        }
    }
    %speaker_pose(center_p0, 12.0, 0) ghost_ns_c20();
}

// --- 3. Rear Left NS-B20 (-20 deg DOWN, +15 deg INWARD yaw, 25 mm drop) at X = +230, Z = 0 ---
translate([230, 0, 0]) {
    color("#2c3e50") rear_reversible_cleat(25.0);
    pivot_yaw(15.0) {
        p0_rl = [0, rear_20_p0_rel[1], -25.0 + rear_20_p0_rel[2]];
        color("#16a085")
            side_printed_truss_cradle(
                pitch_deg = -20.0, p0_y = p0_rl[1], p0_z = p0_rl[2],
                z_piv_top = -95.0, z_piv_bot = -233.0, z_bot_speaker = -95.5,
                z_top_boss = 22.7, arm_w = 12.0, has_yaw_slot = true, label_txt = "B20 -20", spk_depth_y = 88.0
            );
        color("#e67e22")
            translate([0, cleat_y_piv, -233.0 - cleat_bot_shelf_t - ukey_flange_t])
                u_lock_yaw_key_assy(yaw_r2);
        color("#e67e22")
            speaker_pose(p0_rl, -20.0, 0)
                anti_lift_clip_local(12.0, 22.7, 1.65);
        %speaker_pose(p0_rl, -20.0, 0) ghost_ns_b20();
    }
}

// --- 4. Rear Right NS-B20 (-30 deg STEEP, -30 deg INWARD yaw, 25 mm drop) at X = +430, Z = 0 ---
translate([430, 0, 0]) {
    color("#2c3e50") rear_reversible_cleat(25.0);
    pivot_yaw(-30.0) {
        p0_rr = [0, rear_30_p0_rel[1], -25.0 + rear_30_p0_rel[2]];
        color("#16a085")
            side_printed_truss_cradle(
                pitch_deg = -30.0, p0_y = p0_rr[1], p0_z = p0_rr[2],
                z_piv_top = -95.0, z_piv_bot = -233.0, z_bot_speaker = -95.5,
                z_top_boss = 22.7, arm_w = 12.0, has_yaw_slot = true, label_txt = "B20 -30", spk_depth_y = 88.0
            );
        color("#e67e22")
            translate([0, cleat_y_piv, -233.0 - cleat_bot_shelf_t - ukey_flange_t])
                u_lock_yaw_key_assy(yaw_r1);
        color("#e67e22")
            speaker_pose(p0_rr, -30.0, 0)
                anti_lift_clip_local(12.0, 22.7, 1.65);
        %speaker_pose(p0_rr, -30.0, 0) ghost_ns_b20();
    }
}

// --- Reference Wall (Y=0) & Ceiling (Z=0) planes (transparent) ---
%translate([-350, -3, -340]) cube([880, 3, 340]);
%translate([120, 0, 0]) cube([420, 170, 3]);
