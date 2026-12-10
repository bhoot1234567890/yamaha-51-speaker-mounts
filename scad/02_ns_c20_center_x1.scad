use <yamaha_mounts_lib.scad>

// Print Quantity: 1 (Center Channel under TV)
// Print Orientation: Flat wall face down on Z = 0 build plate (0 supports needed)
to_print_bed()
    ns_c20_center_mount(pitch_deg = 12.0, y_offset = 20.0);
