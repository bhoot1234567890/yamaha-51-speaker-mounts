use <yamaha_mounts_lib.scad>

// Print Quantity: 2 (Front Left + Front Right)
// Print Orientation: Flat wall face down on Z = 0 build plate (0 supports needed)
to_print_bed()
    ns_b20_front_mount(pitch_deg = 12.0, y_offset = 22.0);
