include <yamaha_mounts_lib.scad>

// Full 3D Fit-Check Assembly (Mounted Wall/Ceiling View, NOT for printing)
// Shows Front NS-B20, Center NS-C20, Rear Left & Right NS-B20 (with Safety Keeper Wedges seated),
// and translucent ghost speaker cabinets + reference wall/ceiling planes.

// --- 1. Front Left NS-B20 (+12 deg UP) at X = -240 ---
translate([-240, 0, -180]) {
    color("#2c3e50") ns_b20_front_mount(12.0, 22.0);
    %speaker_pose([0, 22.0, 0], 12.0, 0) ghost_ns_b20();
}

// --- 2. Center NS-C20 (+12 deg UP) at X = 0 ---
translate([0, 0, -180]) {
    color("#2c3e50") ns_c20_center_mount(12.0, 20.0);
    %speaker_pose([0, 20.0, 0], 12.0, 0) ghost_ns_c20();
}

// --- 3. Rear Left NS-B20 (-20 deg DOWN, +15 deg INWARD) at ceiling Z = 0, X = +180 ---
translate([180, 0, 0]) {
    color("#2c3e50") ns_b20_rear_ceiling_mount(15.0, "RL", -20.0);
    color("#e67e22")
        speaker_pose([0, 48.0, -76.0], -20.0, 15.0)
            rear_safety_keeper_wedge(0.0, "STD");
    %speaker_pose([0, 48.0, -76.0], -20.0, 15.0) ghost_ns_b20();
}

// --- 4. Rear Right NS-B20 (-20 deg DOWN, -15 deg INWARD) at ceiling Z = 0, X = +340 ---
translate([340, 0, 0]) {
    color("#2c3e50") ns_b20_rear_ceiling_mount(-15.0, "RR", -20.0);
    color("#e67e22")
        speaker_pose([0, 48.0, -76.0], -20.0, -15.0)
            rear_safety_keeper_wedge(0.0, "STD");
    %speaker_pose([0, 48.0, -76.0], -20.0, -15.0) ghost_ns_b20();
}

// --- Reference Wall (Y=0) & Ceiling (Z=0) planes (transparent) ---
%translate([-330, -3, -320]) cube([770, 3, 320]);
%translate([90, 0, 0]) cube([350, 160, 3]);
