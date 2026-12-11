"""Reproducible CalculiX C3D10 FEA deck generator + optional ccx runner for all v2.2 mount arms."""
import argparse
import os
import subprocess
import numpy as np
import fea_pipeline as fp

ARM_SPECS = [
    ("rear_30_v22", 'side_printed_truss_cradle(pitch_deg=-30.0, p0_y=rear_30_p0_rel[1], p0_z=-25.0+rear_30_p0_rel[2], z_piv_top=-95.0, z_piv_bot=-233.0, z_bot_speaker=-95.5, z_top_boss=22.7, arm_w=12.0, has_yaw_slot=true, label_txt="", spk_depth_y=88.0);', -30.0, 71.0, -117.0, -95.0, -233.0, -95.5, 88.0, 46.0, -8.0, 23.54, 10.0, ()),
    ("rear_20_v22", 'side_printed_truss_cradle(pitch_deg=-20.0, p0_y=rear_20_p0_rel[1], p0_z=-25.0+rear_20_p0_rel[2], z_piv_top=-95.0, z_piv_bot=-233.0, z_bot_speaker=-95.5, z_top_boss=22.7, arm_w=12.0, has_yaw_slot=true, label_txt="", spk_depth_y=88.0);', -20.0, 56.0, -107.0, -95.0, -233.0, -95.5, 88.0, 46.0, -8.0, 23.54, 10.0, ()),
    ("front_12_v22", 'side_printed_truss_cradle(pitch_deg=12.0, p0_y=front_12_p0[1], p0_z=front_12_p0[2], z_piv_top=-65.0, z_piv_bot=-114.0, z_bot_speaker=-95.5, z_top_boss=22.7, arm_w=12.0, has_yaw_slot=true, label_txt="", spk_depth_y=88.0);', 12.0, 28.0, 0.0, -65.0, -114.0, -95.5, 88.0, 46.0, -8.0, 23.54, 10.0, ()),
    ("center_12_v22", 'side_printed_truss_cradle(pitch_deg=12.0, p0_y=center_p0[1], p0_z=center_p0[2], z_piv_top=-32.0, z_piv_bot=-74.0, z_bot_speaker=-58.5, z_top_boss=18.1, arm_w=12.0, has_yaw_slot=false, label_txt="", spk_depth_y=103.0);', 12.0, 26.0, 0.0, -32.0, -74.0, -58.5, 103.0, 52.0, -8.0, 16.68, 7.0, ("-D", "$fn=24;")),
]


def summarize_results(study_name, mat_key):
    frd = os.path.join(fp.WORK_DIR, f"{study_name}.frd")
    dat = os.path.join(fp.WORK_DIR, f"{study_name}.dat")
    max_vm, max_s33, max_disp = 0.0, 0.0, 0.0
    mode = None
    with open(frd) as f:
        for line in f:
            if line.startswith(" -4  DISP"):
                mode = "d"; continue
            if line.startswith(" -4  STRESS"):
                mode = "s"; continue
            if line.startswith(" -3"):
                mode = None; continue
            if mode == "d" and line.startswith(" -1"):
                u = [float(line[13+12*i:25+12*i]) for i in range(3)]
                max_disp = max(max_disp, float(np.linalg.norm(u)))
            elif mode == "s" and line.startswith(" -1"):
                v = [float(line[13+12*i:25+12*i]) for i in range(6)]
                vm = float(np.sqrt(0.5 * ((v[0]-v[1])**2 + (v[1]-v[2])**2 + (v[2]-v[0])**2 + 6*(v[3]**2 + v[4]**2 + v[5]**2))))
                max_vm = max(max_vm, vm)
                max_s33 = max(max_s33, v[2])
    rf_tot = np.zeros(3)
    with open(dat) as f:
        for line in f:
            parts = line.strip().split()
            if len(parts) == 4:
                try:
                    int(parts[0])
                    rf_tot += [float(parts[1]), float(parts[2]), float(parts[3])]
                except ValueError:
                    pass
    mat = fp.MATERIALS[mat_key]
    lim = mat["yield_z"] if "FLAT" in mat_key else mat["yield_xy"]
    print(f"  [{study_name}] max_vm={max_vm:.2f} MPa (SF={lim/max_vm:.2f}) | max_S33={max_s33:.2f} MPa | max_disp={max_disp:.2f} mm | RF=({rf_tot[0]:.2f}, {rf_tot[1]:.2f}, {rf_tot[2]:.2f}) N")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--solve", action="store_true", help="Also execute ccx on generated .inp decks")
    args = parser.parse_args()

    for name, scad_call, pitch, p0y, p0z, zpt, zpb, zbs, depth, ycg, zcg, fz, fy, defs in ARM_SPECS:
        is_c = "center" in name
        stl_path = fp.export_world_stl(name, scad_call, extra_defs=defs, fmt="asciistl" if is_c else "binstl")
        raw_inp = fp.gmsh_mesh_to_c3d10(
            name, stl_path,
            lc_min=1.6 if is_c else 1.8,
            lc_max=3.5 if is_c else 4.2,
            second_order_linear=is_c,
        )
        nodes, elems = fp.parse_gmsh_inp(raw_inp)
        mats = ["ABS_SIDE", "PETG_SIDE", "ABS_FLAT", "PETG_FLAT"] if name == "rear_30_v22" else ["ABS_SIDE", "PETG_SIDE"]
        studies = []
        for mkey in mats:
            sname = f"{name}_{mkey.lower()}_5x"
            fp.write_arm_inp(sname, nodes, elems, pitch, p0y, p0z, zpt, zpb, zbs, depth, ycg, zcg, fz, fy, mkey)
            studies.append((sname, mkey))
        if name in ("rear_30_v22", "front_12_v22", "center_12_v22"):
            f1_z = 3.34 if "center" in name else 4.71
            sname = f"{name}_abs_side_1x"
            fp.write_arm_inp(sname, nodes, elems, pitch, p0y, p0z, zpt, zpb, zbs, depth, ycg, zcg, f1_z, 0.0, "ABS_SIDE")
            studies.append((sname, "ABS_SIDE"))
        if args.solve:
            for sname, mkey in studies:
                subprocess.run(["ccx", os.path.join(fp.WORK_DIR, sname)], check=True, stdout=subprocess.DEVNULL)
                summarize_results(sname, mkey)


if __name__ == "__main__":
    main()
