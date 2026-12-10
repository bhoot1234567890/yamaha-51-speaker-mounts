use <yamaha_mounts_lib.scad>

// Print Quantity: 1 (Rear Right ceiling-edge corner, -20 deg down, -15 deg inward toe-in)
// Print Orientation: Flat wall face down on Z = 0 build plate (0 supports needed)
to_print_bed()
    ns_b20_rear_ceiling_mount(yaw_deg = -15.0, side_label = "RR", pitch_deg = -20.0);
