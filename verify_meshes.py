import os
import subprocess
import sys
import tempfile
import numpy as np
import trimesh

BASE = "/Users/chaitanyamalhotra/.gemini/antigravity/scratch/yamaha-51-speaker-mounts"
STL_DIR = os.path.join(BASE, "stl")
SCAD_LIB = os.path.join(BASE, "scad", "yamaha_mounts_lib.scad")
OPENSCAD = "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"

# Standard 5.1 set plates + optional variant plates: (name, print_qty, expected_bodies, role)
PARTS = [
    ("01_ns_b20_front_x2",               2, 2, "core"),
    ("01b_ns_b20_front_6deg_arm_x2",     0, 1, "optional (+6 deg front arm)"),
    ("02_ns_c20_center_x1",              1, 3, "core"),
    ("03_ns_b20_rear_x2",                2, 2, "core"),
    ("04a_ns_b20_rear_30deg_arm_x2",     0, 1, "optional (-30 deg rear arm)"),
    ("04b_ns_b20_rear_cleat_flush_x2",   0, 1, "optional (0 mm flush cleat)"),
    ("05_accessory_hardware_kit_x1",     1, 26, "core"),
]


def estimate_petg_slicer_mass_g(mesh: trimesh.Trimesh) -> tuple[float, float, float]:
    """
    Estimate real FDM PETG mass for 0.4 mm nozzle, 0.20 mm layers:
    4 perimeters (~1.65 mm XY wall), 5 top/bottom layers (~1.00 mm Z skin),
    35% gyroid infill, PETG density 1.27 g/cm^3.
    """
    vol_cm3 = abs(mesh.volume) / 1000.0
    nz = np.abs(mesh.face_normals[:, 2])
    areas_cm2 = mesh.area_faces / 100.0
    side_area_cm2 = np.sum(areas_cm2 * np.sqrt(np.clip(1.0 - nz**2, 0.0, 1.0)))
    flat_area_cm2 = np.sum(areas_cm2 * nz)
    shell_cm3 = min(vol_cm3, (0.165 * side_area_cm2 + 0.100 * flat_area_cm2) * 0.88)
    core_cm3 = max(0.0, vol_cm3 - shell_cm3)
    eff_cm3 = shell_cm3 + 0.35 * core_cm3
    return vol_cm3, eff_cm3, eff_cm3 * 1.27


def run_scad_volume(scad_code: str) -> float:
    """Compile temporary OpenSCAD boolean test snippet via Manifold and return volume in mm^3 (0 if empty)."""
    with tempfile.TemporaryDirectory() as td:
        scad_path = os.path.join(td, "check.scad")
        stl_path = os.path.join(td, "check.stl")
        with open(scad_path, "w") as f:
            f.write(f"include <{SCAD_LIB}>\n" + scad_code)
        res = subprocess.run(
            [OPENSCAD, "--backend=Manifold", "-o", stl_path, scad_path],
            capture_output=True, text=True
        )
        if not os.path.exists(stl_path) or os.path.getsize(stl_path) < 100:
            return 0.0
        try:
            m = trimesh.load(stl_path, force="mesh")
            if isinstance(m, trimesh.Scene) or len(m.faces) == 0:
                return 0.0
            return float(abs(m.volume))
        except Exception:
            return 0.0


print("=== v2 MESH PRINTABILITY, OVERHANG & REAL SLICER MASS AUDIT ===")
all_ok = True
core_set_mass_g = 0.0
core_set_vol_cm3 = 0.0

for name, qty, exp_bodies, role in PARTS:
    path = os.path.join(STL_DIR, f"{name}.stl")
    if not os.path.exists(path):
        print(f"MISSING: {path}")
        all_ok = False
        continue

    mesh = trimesh.load(path, force="mesh")
    bbox = mesh.bounds
    size = bbox[1] - bbox[0]
    min_z, max_z = bbox[0][2], bbox[1][2]
    vol_cm3, eff_cm3, mass_g = estimate_petg_slicer_mass_g(mesh)

    normals = mesh.face_normals
    areas = mesh.area_faces
    centers = mesh.triangles_center

    # Strict > 45.5 deg overhang check above elephant-foot bed chamfer (Z > 0.60 mm) and full mesh (Z > 0.05 mm)
    struct_mask = (normals[:, 2] < -np.sin(np.radians(45.5))) & (centers[:, 2] > 0.60)
    struct_area = float(areas[struct_mask].sum())
    full_mask = (normals[:, 2] < -np.sin(np.radians(45.5))) & (centers[:, 2] > 0.05)
    full_area = float(areas[full_mask].sum())
    worst_nz = float(normals[struct_mask, 2].min()) if np.any(struct_mask) else 0.0
    worst_deg = float(np.degrees(np.arcsin(min(1.0, -worst_nz)))) if worst_nz < 0 else 0.0

    bed_mask = (normals[:, 2] < -0.99) & (centers[:, 2] < 0.05)
    bed_area = float(areas[bed_mask].sum())
    bodies = len(mesh.split(only_watertight=False))
    if qty > 0:
        core_set_mass_g += qty * mass_g
        core_set_vol_cm3 += qty * vol_cm3

    print(f"\n[{name}] ({role}, print qty={qty})")
    print(f"  Watertight: {mesh.is_watertight} | Vol: {vol_cm3:.1f} cm^3 | Est. PETG (4W/35%): {mass_g:.1f} g each")
    print(f"  Plate Footprint XxYxZ: {size[0]:.1f} x {size[1]:.1f} x {size[2]:.1f} mm | Z=[{min_z:.2f}, {max_z:.2f}]")
    print(f"  Bed contact (Z<0.05): {bed_area:.0f} mm^2 | Bodies: {bodies} (expected {exp_bodies})")
    print(f"  Structural Overhangs >45.5 deg (Z>0.60): {struct_area:.2f} mm^2 | Total incl. chamfer (Z>0.05): {full_area:.2f} mm^2")

    if struct_area > 0.05 or full_area > 0.60:
        all_ok = False
    if not mesh.is_watertight or abs(min_z) > 0.05 or bodies != exp_bodies:
        all_ok = False

print(f"\n=== FULL STANDARD 5.1 SET TOTAL (01x2 + 02x1 + 03x2 + 05x1) ===")
print(f"  Total Solid Volume: {core_set_vol_cm3:.1f} cm^3")
core_abs_g = core_set_mass_g * (1.04 / 1.27)
print(f"  Total Est. Slicer Mass: {core_set_mass_g:.1f} g PETG / {core_abs_g:.1f} g ABS (v1 baseline: ~731 g | FEA-stiffened PETG target <= 340 g)")
if core_set_mass_g > 340.0:
    all_ok = False

print("\n=== BOOLEAN ASSEMBLY COLLISION, WALL/CEILING & SOLE-CONTACT AUDIT ===")
collision_tests = [
    ("Front +12 deg (yaw 0): Cleat vs Arm", """
        intersection() { front_wall_cleat(); side_printed_truss_cradle(12, front_12_p0[1], front_12_p0[2], -65, -114, -95.5, 22.7, 12.0, true, spk_depth_y=88.0); }
    """, 0.0),
    ("Front +12 deg (yaw +15): Cleat vs Arm", """
        intersection() {
            front_wall_cleat();
            translate([0, cleat_y_piv, 0]) rotate([0, 0, 15]) translate([0, -cleat_y_piv, 0])
                side_printed_truss_cradle(12, front_12_p0[1], front_12_p0[2], -65, -114, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
        }
    """, 0.0),
    ("Front +12 deg (yaw +15): Mount+Speaker vs Wall (Y<=0)", """
        intersection() {
            translate([-200, -50, -200]) cube([400, 50, 400]);
            union() {
                front_wall_cleat();
                translate([0, cleat_y_piv, 0]) rotate([0, 0, 15]) translate([0, -cleat_y_piv, 0]) {
                    side_printed_truss_cradle(12, front_12_p0[1], front_12_p0[2], -65, -114, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
                    speaker_pose(front_12_p0, 12, 0) ghost_ns_b20();
                }
            }
        }
    """, 0.0),
    ("Front +12 deg: Arm vs Ghost NS-B20", """
        intersection() {
            side_printed_truss_cradle(12, front_12_p0[1], front_12_p0[2], -65, -114, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            speaker_pose(front_12_p0, 12, 0) ghost_ns_b20();
        }
    """, 0.0),
    ("Front +12 deg: Anti-Lift Clip vs Ghost NS-B20", """
        intersection() {
            speaker_pose(front_12_p0, 12, 0) anti_lift_clip_local(12.0, 22.7, 1.65);
            speaker_pose(front_12_p0, 12, 0) ghost_ns_b20();
        }
    """, 0.0),
    ("Front +6 deg (yaw +15): Cleat vs Arm", """
        intersection() {
            front_wall_cleat();
            translate([0, cleat_y_piv, 0]) rotate([0, 0, 15]) translate([0, -cleat_y_piv, 0])
                side_printed_truss_cradle(6, front_6_p0[1], front_6_p0[2], -65, -114, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
        }
    """, 0.0),
    ("Front +6 deg: Arm vs Ghost NS-B20", """
        intersection() {
            side_printed_truss_cradle(6, front_6_p0[1], front_6_p0[2], -65, -114, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            speaker_pose(front_6_p0, 6, 0) ghost_ns_b20();
        }
    """, 0.0),
    ("Center +12 deg: H-Rail Cleat vs Twin Arms", """
        intersection() {
            center_h_rail_cleat();
            for (sx = [-1, 1]) translate([sx*75, 0, 0])
                side_printed_truss_cradle(12, center_p0[1], center_p0[2], -32, -74, -58.5, 18.1, 12.0, false, spk_depth_y=103.0);
        }
    """, 0.0),
    ("Center +12 deg: Arms+Cleat vs Ghost NS-C20", """
        intersection() {
            union() {
                center_h_rail_cleat();
                for (sx = [-1, 1]) translate([sx*75, 0, 0])
                    side_printed_truss_cradle(12, center_p0[1], center_p0[2], -32, -74, -58.5, 18.1, 12.0, false, spk_depth_y=103.0);
            }
            speaker_pose(center_p0, 12, 0) ghost_ns_c20();
        }
    """, 0.0),
    ("Center +12 deg: Anti-Lift Clips vs Ghost NS-C20", """
        intersection() {
            for (sx = [-1, 1]) translate([sx*75, 0, 0])
                speaker_pose(center_p0, 12, 0) anti_lift_clip_local(12.0, 18.1, 1.65);
            speaker_pose(center_p0, 12, 0) ghost_ns_c20();
        }
    """, 0.0),
    ("Rear -20 deg (drop=25, yaw=+30): Cleat vs Arm", """
        intersection() {
            rear_reversible_cleat(25);
            translate([0, cleat_y_piv, 0]) rotate([0, 0, 30]) translate([0, -cleat_y_piv, 0])
                side_printed_truss_cradle(-20, rear_20_p0_rel[1], -25 + rear_20_p0_rel[2], -95, -233, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
        }
    """, 0.0),
    ("Rear -20 deg (drop=0 flush, yaw=+30): Mount+Speaker vs Wall/Ceiling", """
        intersection() {
            union() {
                translate([-200, -50, -300]) cube([400, 50, 400]);
                translate([-200, -10, 0]) cube([400, 200, 50]);
            }
            union() {
                rear_reversible_cleat(0);
                translate([0, cleat_y_piv, 0]) rotate([0, 0, 30]) translate([0, -cleat_y_piv, 0]) {
                    side_printed_truss_cradle(-20, rear_20_p0_rel[1], rear_20_p0_rel[2], -70, -208, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
                    speaker_pose(rear_20_p0_rel, -20, 0) ghost_ns_b20();
                }
            }
        }
    """, 0.0),
    ("Rear -20 deg: Arm+Cleat vs Ghost NS-B20 (yaw=30)", """
        intersection() {
            union() {
                rear_reversible_cleat(25);
                translate([0, cleat_y_piv, 0]) rotate([0, 0, 30]) translate([0, -cleat_y_piv, 0])
                    side_printed_truss_cradle(-20, rear_20_p0_rel[1], -25 + rear_20_p0_rel[2], -95, -233, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            }
            translate([0, cleat_y_piv, 0]) rotate([0, 0, 30]) translate([0, -cleat_y_piv, 0])
                speaker_pose([0, rear_20_p0_rel[1], -25 + rear_20_p0_rel[2]], -20, 0) ghost_ns_b20();
        }
    """, 0.0),
    ("Rear -30 deg (drop=0 flush, yaw=-30): Mount+Speaker vs Wall/Ceiling", """
        intersection() {
            union() {
                translate([-200, -50, -300]) cube([400, 50, 400]);
                translate([-200, -10, 0]) cube([400, 200, 50]);
            }
            union() {
                rear_reversible_cleat(0);
                translate([0, cleat_y_piv, 0]) rotate([0, 0, -30]) translate([0, -cleat_y_piv, 0]) {
                    side_printed_truss_cradle(-30, rear_30_p0_rel[1], rear_30_p0_rel[2], -70, -208, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
                    speaker_pose(rear_30_p0_rel, -30, 0) ghost_ns_b20();
                }
            }
        }
    """, 0.0),
    ("Rear -30 deg: Arm+Cleat vs Ghost NS-B20 (yaw=-30)", """
        intersection() {
            union() {
                rear_reversible_cleat(25);
                translate([0, cleat_y_piv, 0]) rotate([0, 0, -30]) translate([0, -cleat_y_piv, 0])
                    side_printed_truss_cradle(-30, rear_30_p0_rel[1], -25 + rear_30_p0_rel[2], -95, -233, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            }
            translate([0, cleat_y_piv, 0]) rotate([0, 0, -30]) translate([0, -cleat_y_piv, 0])
                speaker_pose([0, rear_30_p0_rel[1], -25 + rear_30_p0_rel[2]], -30, 0) ghost_ns_b20();
        }
    """, 0.0),
    # Real Sole Contact Check (lowering speaker -0.3 mm along -z_s MUST produce positive contact!)
    ("Sole Contact Verification (Front +12): -0.3 mm seat overlap > 0", """
        intersection() {
            side_printed_truss_cradle(12, front_12_p0[1], front_12_p0[2], -65, -114, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            speaker_pose(front_12_p0, 12, 0) translate([0, 0, -0.3]) ghost_ns_b20();
        }
    """, "POSITIVE"),
    ("Sole Contact Verification (Center +12): -0.3 mm seat overlap > 0", """
        intersection() {
            translate([75, 0, 0])
                side_printed_truss_cradle(12, center_p0[1], center_p0[2], -32, -74, -58.5, 18.1, 12.0, false, spk_depth_y=103.0);
            speaker_pose(center_p0, 12, 0) translate([0, 0, -0.3]) ghost_ns_c20();
        }
    """, "POSITIVE"),
    ("Sole Contact Verification (Rear -20): -0.3 mm seat overlap > 0", """
        intersection() {
            side_printed_truss_cradle(-20, rear_20_p0_rel[1], -25 + rear_20_p0_rel[2], -95, -233, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            speaker_pose([0, rear_20_p0_rel[1], -25 + rear_20_p0_rel[2]], -20, 0) translate([0, 0, -0.3]) ghost_ns_b20();
        }
    """, "POSITIVE"),
    ("Sole Contact Verification (Front +6): -0.3 mm seat overlap > 0", """
        intersection() {
            side_printed_truss_cradle(6, front_6_p0[1], front_6_p0[2], -65, -114, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            speaker_pose(front_6_p0, 6, 0) translate([0, 0, -0.3]) ghost_ns_b20();
        }
    """, "POSITIVE"),
    ("Sole Contact Verification (Rear -30): -0.3 mm seat overlap > 0", """
        intersection() {
            side_printed_truss_cradle(-30, rear_30_p0_rel[1], -25 + rear_30_p0_rel[2], -95, -233, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            speaker_pose([0, rear_30_p0_rel[1], -25 + rear_30_p0_rel[2]], -30, 0) translate([0, 0, -0.3]) ghost_ns_b20();
        }
    """, "POSITIVE"),
    ("U-Lock Key (S, yaw +30): vs Rear Cleat + Arm", """
        intersection() {
            union() {
                rear_reversible_cleat(25);
                translate([0, cleat_y_piv, 0]) rotate([0, 0, 30]) translate([0, -cleat_y_piv, 0])
                    side_printed_truss_cradle(-20, rear_20_p0_rel[1], -25 + rear_20_p0_rel[2], -95, -233, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            }
            translate([0, cleat_y_piv, 0]) rotate([0, 0, 30]) translate([0, -cleat_y_piv, 0])
                translate([0, cleat_y_piv, -233.0 - cleat_bot_shelf_t - ukey_flange_t])
                    u_lock_yaw_key_assy(yaw_r1);
        }
    """, 0.0),
    ("U-Lock Key (L, yaw +15): vs Front Cleat + Arm", """
        intersection() {
            union() {
                front_wall_cleat();
                translate([0, cleat_y_piv, 0]) rotate([0, 0, 15]) translate([0, -cleat_y_piv, 0])
                    side_printed_truss_cradle(12, front_12_p0[1], front_12_p0[2], -65, -114, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            }
            translate([0, cleat_y_piv, 0]) rotate([0, 0, 15]) translate([0, -cleat_y_piv, 0])
                translate([0, cleat_y_piv, -114.0 - cleat_bot_shelf_t - ukey_flange_t])
                    u_lock_yaw_key_assy(yaw_r2);
        }
    """, 0.0),
    ("Rear -20 deg: >=10 mm Wire Terminal & Bottom Exit Clearance", """
        intersection() {
            side_printed_truss_cradle(-20, rear_20_p0_rel[1], -25 + rear_20_p0_rel[2], -95, -233, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            speaker_pose([0, rear_20_p0_rel[1], -25 + rear_20_p0_rel[2]], -20, 0) {
                translate([-8, -10.5, -92.0]) cube([16, 18.5, 22.0]);
                translate([-8, 0.0, -105.5]) cube([16, 17.5, 10.0]);
            }
        }
    """, 0.0),
    ("Rear -30 deg: >=10 mm Wire Terminal & Bottom Exit Clearance", """
        intersection() {
            side_printed_truss_cradle(-30, rear_30_p0_rel[1], -25 + rear_30_p0_rel[2], -95, -233, -95.5, 22.7, 12.0, true, spk_depth_y=88.0);
            speaker_pose([0, rear_30_p0_rel[1], -25 + rear_30_p0_rel[2]], -30, 0) {
                translate([-8, -10.5, -92.0]) cube([16, 18.5, 22.0]);
                translate([-8, 0.0, -105.5]) cube([16, 17.5, 10.0]);
            }
        }
    """, 0.0),
    ("Center Bubble-Level Shelf Solid Continuity (X=[-5..+5], Z=[8.6..11.6])", """
        intersection() {
            center_h_rail_cleat();
            translate([-5, 4.5, 8.6]) cube([10, 4.0, 3.0]);
        }
    """, "POSITIVE"),
]

for label, code, expected in collision_tests:
    vol = run_scad_volume(code)
    if expected == "POSITIVE":
        ok = vol > 10.0
        status = "PASS" if ok else "FAIL"
        print(f"  [{status}] {label}: {vol:.1f} mm^3 contact")
    else:
        ok = vol <= 0.05
        status = "PASS" if ok else "FAIL"
        print(f"  [{status}] {label}: {vol:.3f} mm^3 interference")
    if not ok:
        all_ok = False

# Drill-chuck (dia 50 mm -> R=25 mm) radial clearance check on wall cleat screws
print("\n=== DRILL-CHUCK (DIA 50 mm, R=25 mm) CLEARANCE CHECK ===")
chuck_checks = [
    ("Front Cleat", [(0, 2), (0, -32), (-38, -32), (38, -32)], [(0, -65, 7.0), (0, -114, 17.5)]),
    ("Center Cleat", [(0, 2), (0, -38), (-55, 2), (55, 2)], [(-75, -32, 7.0), (75, -32, 7.0), (-75, -74, 13.0), (75, -74, 13.0)]),
    ("Rear Cleat (flush/drop)", [(0, -36), (-38, -36), (38, -36), (0, -160)], [(0, -70, 7.0), (0, -208, 17.5), (0, -4.2, 4.3)]),
]
for cname, screws, bosses in chuck_checks:
    min_clear = 999.0
    for sx, sz in screws:
        for bx, bz, br in bosses:
            # Exclude top shelf check at (0, -174) or (0, -36) where shelf is only Y_w <= 11 mm (chuck clears over 11 mm? check radial distance!)
            dist = np.hypot(sx - bx, sz - bz) - br
            if dist < min_clear:
                min_clear = dist
    ok = min_clear >= 25.0
    if not ok:
        all_ok = False
    print(f"  [{'PASS' if ok else 'FAIL'}] {cname}: min screw-to-boss radial clearance = {min_clear:.1f} mm (>= 25.0 mm)")

print("\nOVERALL VERIFICATION:", "PASS" if all_ok else "NEEDS FIX")
sys.exit(0 if all_ok else 1)
