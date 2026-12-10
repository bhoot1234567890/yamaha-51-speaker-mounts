import os
import numpy as np
import trimesh

BASE = "/Users/chaitanyamalhotra/.gemini/antigravity/scratch/yamaha-51-speaker-mounts"
STL_DIR = os.path.join(BASE, "stl")

parts = [
    "01_ns_b20_front_x2",
    "02_ns_c20_center_x1",
    "03_ns_b20_rear_left_x1",
    "04_ns_b20_rear_right_x1",
    "05_accessory_hardware_kit_x1",
]

print("=== MESH PRINTABILITY & MANIFOLD VERIFICATION ===")
all_ok = True
for name in parts:
    path = os.path.join(STL_DIR, f"{name}.stl")
    if not os.path.exists(path):
        print(f"MISSING: {path}")
        all_ok = False
        continue
    mesh = trimesh.load(path, force="mesh")
    bbox = mesh.bounds
    size = bbox[1] - bbox[0]
    min_z = bbox[0][2]
    max_z = bbox[1][2]
    vol_cm3 = abs(mesh.volume) / 1000.0
    # Typical PETG density ~1.27 g/cm3 at ~35% infill + 4 walls (effective ~0.58 g/cm3)
    est_grams = vol_cm3 * 0.58

    # Check overhangs > 50 deg (excluding flat bed faces near Z = 0)
    normals = mesh.face_normals
    areas = mesh.area_faces
    centers = mesh.triangles_center
    # Downward-facing faces above the build plate (Z > 0.2 mm)
    # Overhang angle from vertical = arcsin(-nz) for nz < 0
    down_mask = (normals[:, 2] < -np.sin(np.radians(48.0))) & (centers[:, 2] > 0.25)
    # Exclude tiny cylindrical hole ceilings (e.g., side-entry M4 nut slots / detent spheres, < 8 mm span)
    down_area = areas[down_mask].sum()
    worst_nz = normals[down_mask, 2].min() if np.any(down_mask) else 0.0
    worst_ovh_deg = np.degrees(np.arcsin(min(1.0, -worst_nz))) if worst_nz < 0 else 0.0

    # Check how much of Z <= 0.05 mm rests flat on bed
    bed_mask = (normals[:, 2] < -0.99) & (centers[:, 2] < 0.05)
    bed_area = areas[bed_mask].sum()

    bodies = len(mesh.split(only_watertight=False))
    print(f"\n[{name}]")
    print(f"  Watertight (manifold): {mesh.is_watertight} | Volume: {vol_cm3:.1f} cm^3 (~{est_grams:.0f} g PETG)")
    print(f"  Bounds X: [{bbox[0][0]:.2f}, {bbox[1][0]:.2f}] ({size[0]:.1f} mm)")
    print(f"  Bounds Y: [{bbox[0][1]:.2f}, {bbox[1][1]:.2f}] ({size[1]:.1f} mm)")
    print(f"  Bounds Z: [{min_z:.2f}, {max_z:.2f}] ({size[2]:.1f} mm) | Bed contact area: {bed_area:.0f} mm^2 | Bodies: {bodies}")
    print(f"  Faces >48 deg overhang (Z>0.25mm): {down_area:.1f} mm^2 (max angle from vert: {worst_ovh_deg:.1f} deg)")
    if not mesh.is_watertight:
        all_ok = False
    if abs(min_z) > 0.05:
        print(f"  WARNING: Part bottom min_z={min_z:.3f} mm not flat on Z=0!")
        all_ok = False

print("\nOVERALL VERIFICATION:", "PASS" if all_ok else "NEEDS INSPECTION")
