import os
import subprocess
import numpy as np

SCAD_BIN = "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
HERE = os.path.dirname(os.path.abspath(__file__))
BASE_DIR = os.path.dirname(HERE)
LIB_SCAD = os.path.join(BASE_DIR, "scad", "yamaha_mounts_lib.scad")
WORK_DIR = os.path.join(HERE, "work")
os.makedirs(WORK_DIR, exist_ok=True)


def export_world_stl(name, scad_call, extra_defs=(), fmt="binstl"):
    """Export arm geometry to watertight STL with bed chamfer disabled for clean FEA meshing."""
    scad_path = os.path.join(WORK_DIR, f"{name}.scad")
    raw_stl = os.path.join(WORK_DIR, f"{name}.stl")
    with open(scad_path, "w") as f:
        f.write(
            f'include <{LIB_SCAD}>\n'
            f'module extrude_with_bed_chamfer(total_h, chamf = 0, chamf_h = 0) {{ linear_extrude(height = total_h) children(); }}\n'
            f'{scad_call}\n'
        )
    cmd = [
        SCAD_BIN, "--backend=Manifold",
        "-D", "bed_chamfer=0;", "-D", "bed_chamfer_h=0.05;",
        *extra_defs,
        f"--export-format={fmt}", "-o", raw_stl, scad_path,
    ]
    subprocess.run(cmd, check=True, capture_output=True)
    return raw_stl


def gmsh_mesh_to_c3d10(name, stl_path, lc_min=1.8, lc_max=4.2, second_order_linear=False):
    """Mesh watertight STL directly into quadratic C3D10 tetrahedra via Gmsh HXT."""
    geo_path = os.path.join(WORK_DIR, f"{name}.geo")
    inp_raw = os.path.join(WORK_DIR, f"{name}_raw.inp")
    lin_flag = 1 if second_order_linear else 0
    for alg in (10, 1):
        geo = f'''
Merge "{stl_path}";
Surface Loop(1) = {{1}};
Volume(1) = {{1}};
Mesh.CharacteristicLengthMin = {lc_min};
Mesh.CharacteristicLengthMax = {lc_max};
Mesh.Algorithm3D = {alg};
Mesh.ElementOrder = 2;
Mesh.SecondOrderIncomplete = 0;
Mesh.SecondOrderLinear = {lin_flag};
Mesh.Optimize = 1;
Mesh 3;
Save "{inp_raw}";
'''
        with open(geo_path, "w") as f:
            f.write(geo)
        res = subprocess.run(["gmsh", geo_path, "-", "-v", "2"], capture_output=True, text=True)
        if res.returncode == 0 and os.path.exists(inp_raw):
            _, elems = parse_gmsh_inp(inp_raw)
            if len(elems) > 100:
                return inp_raw
    raise RuntimeError(f"Gmsh failed on {name}")


def parse_gmsh_inp(inp_path):
    """Parse nodes and C3D10/C3D4 volume elements from an Abaqus/CalculiX .inp file."""
    nodes = {}
    elems = []
    mode = None
    in_vol = False
    with open(inp_path) as f:
        for line in f:
            s = line.strip()
            if not s or s.startswith("**"):
                continue
            if s.startswith("*"):
                up = s.upper()
                if up == "*NODE" or up.startswith("*NODE,"):
                    mode = "node"
                    in_vol = False
                elif up.startswith("*ELEMENT"):
                    mode = "elem"
                    in_vol = ("C3D10" in up) or ("C3D4" in up)
                else:
                    mode = None
                    in_vol = False
                continue
            if mode == "node":
                parts = [p.strip() for p in s.split(",")]
                nodes[int(parts[0])] = np.array([float(parts[1]), float(parts[2]), float(parts[3])])
            elif mode == "elem" and in_vol:
                elems.append([int(p.strip()) for p in s.split(",") if p.strip()])
    return nodes, elems


def rot_x(deg):
    r = np.radians(deg)
    c, s = np.cos(r), np.sin(r)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def solve_arm_equilibrium(p0_y, p0_z, pitch_deg, z_bot_speaker, y_cg_loc, z_cg_loc, F_down_z, F_fwd_y):
    """
    Compute exact 2D (Y_w, Z_w) static force split between:
      - Keyhole Stud Bore / Front Bearing Wall (r_k = [p0_y, p0_z])
      - Sole Foot Centroid (r_s at y_s=54, z_s=z_bot_speaker)
    """
    R2 = rot_x(pitch_deg)[1:, 1:]
    r_k = np.array([p0_y, p0_z])
    r_s = r_k + R2 @ np.array([54.0, z_bot_speaker])
    r_cg = r_k + R2 @ np.array([y_cg_loc, z_cg_loc])

    F_ext = np.array([F_fwd_y, -F_down_z])
    d_cg = r_cg - r_k
    M_ext = d_cg[0] * F_ext[1] - d_cg[1] * F_ext[0]

    n_sole = R2 @ np.array([0.0, -1.0])
    t_sole = R2 @ np.array([1.0, 0.0])
    F_t_mag = max(0.0, float(np.dot(F_ext, t_sole))) * 0.70
    d_s = r_s - r_k
    cross_n = d_s[0] * n_sole[1] - d_s[1] * n_sole[0]
    cross_t = d_s[0] * t_sole[1] - d_s[1] * t_sole[0]
    F_n_mag = max(0.0, (M_ext - F_t_mag * cross_t) / cross_n)
    F_sole = F_n_mag * n_sole + F_t_mag * t_sole
    F_keyhole = F_ext - F_sole
    return r_k, r_s, r_cg, F_keyhole, F_sole


# Effective orthotropic FDM properties (0.4 mm nozzle, 4 walls, 35% gyroid infill)
# Local 1 & 2 = print-bed XY plane; Local 3 = Z_bed inter-layer build axis.
MATERIALS = {
    "ABS_SIDE": {
        "E1": 1800.0, "E2": 1800.0, "E3": 1200.0,
        "nu12": 0.35, "nu13": 0.35, "nu23": 0.25,
        "G12": 670.0, "G13": 450.0, "G23": 450.0,
        "rho": 1.04e-9,
        "a": (0.0, 1.0, 0.0), "b": (0.0, 0.0, 1.0),
        "yield_xy": 35.0, "yield_z": 18.0,
    },
    "PETG_SIDE": {
        "E1": 1650.0, "E2": 1650.0, "E3": 1000.0,
        "nu12": 0.36, "nu13": 0.36, "nu23": 0.24,
        "G12": 605.0, "G13": 390.0, "G23": 390.0,
        "rho": 1.27e-9,
        "a": (0.0, 1.0, 0.0), "b": (0.0, 0.0, 1.0),
        "yield_xy": 42.0, "yield_z": 16.0,
    },
    "ABS_FLAT": {
        "E1": 1800.0, "E2": 1800.0, "E3": 1200.0,
        "nu12": 0.35, "nu13": 0.35, "nu23": 0.25,
        "G12": 670.0, "G13": 450.0, "G23": 450.0,
        "rho": 1.04e-9,
        "a": (1.0, 0.0, 0.0), "b": (0.0, 0.0, 1.0),
        "yield_xy": 35.0, "yield_z": 18.0,
    },
    "PETG_FLAT": {
        "E1": 1650.0, "E2": 1650.0, "E3": 1000.0,
        "nu12": 0.36, "nu13": 0.36, "nu23": 0.24,
        "G12": 605.0, "G13": 390.0, "G23": 390.0,
        "rho": 1.27e-9,
        "a": (1.0, 0.0, 0.0), "b": (0.0, 0.0, 1.0),
        "yield_xy": 42.0, "yield_z": 16.0,
    },
}


def write_arm_inp(study_name, nodes, elems, pitch_deg, p0_y, p0_z, z_piv_top, z_piv_bot,
                  z_bot_speaker, spk_depth_y, y_cg_loc, z_cg_loc, F_down_z, F_fwd_y, mat_key):
    """Write complete orthotropic CalculiX static .inp deck with physical bearing BCs & loads."""
    mat = MATERIALS[mat_key]
    R2 = rot_x(pitch_deg)[1:, 1:]
    R_inv = rot_x(-pitch_deg)
    p0_vec = np.array([0.0, p0_y, p0_z])

    r_k, r_s, r_cg, F_keyhole, F_sole = solve_arm_equilibrium(
        p0_y, p0_z, pitch_deg, z_bot_speaker, y_cg_loc, z_cg_loc, F_down_z, F_fwd_y
    )

    nids_bot_xyz, nids_shelf_z, nids_top_pin, nids_keyhole, nids_sole, nids_lip = [], [], [], [], [], []
    for nid, p in nodes.items():
        x, y, z = p[0], p[1], p[2]
        r_piv = np.hypot(x, y - 18.5)
        # M5 washer/shank clamps X,Y,Z; circular cleat shelf supports Z bearing cleanly without a y=26 Poisson step
        if (z_piv_bot - 0.1 <= z <= z_piv_bot + 1.0 and r_piv <= 5.5) or \
           (z_piv_bot - 0.1 <= z <= z_piv_bot + 5.6 and r_piv <= 3.1):
            nids_bot_xyz.append(nid)
        elif z_piv_bot - 0.1 <= z <= z_piv_bot + 1.0 and 12.0 <= y <= 31.5:
            nids_shelf_z.append(nid)
        if z_piv_top - 0.5 <= z <= z_piv_top + 7.5 and r_piv <= 3.3:
            nids_top_pin.append(nid)

        pl = R_inv @ (p - p0_vec)
        xl, yl, zl = pl[0], pl[1], pl[2]

        # Keyhole M4 front bearing wall + Nyloc seat (-3.45 <= yl <= -0.25 mm)
        if -3.8 <= yl <= -0.1 and np.hypot(xl, zl) <= 4.5:
            nids_keyhole.append(nid)
        if 22.0 <= yl <= spk_depth_y + 2.0 and z_bot_speaker - 1.2 <= zl <= z_bot_speaker + 0.4:
            nids_sole.append(nid)
        if spk_depth_y - 0.5 <= yl <= spk_depth_y + 3.5 and z_bot_speaker - 0.5 <= zl <= z_bot_speaker + 4.2:
            nids_lip.append(nid)

    assert len(nids_bot_xyz) >= 6, f"Few bot fix nodes: {len(nids_bot_xyz)}"
    assert len(nids_shelf_z) >= 6, f"Few shelf z nodes: {len(nids_shelf_z)}"
    assert len(nids_top_pin) >= 4, f"Few top pin nodes: {len(nids_top_pin)}"
    assert len(nids_keyhole) >= 4, f"Few keyhole nodes: {len(nids_keyhole)}"
    assert len(nids_sole) >= 6, f"Few sole nodes: {len(nids_sole)}"

    n_sole_vec = R2 @ np.array([0.0, -1.0])
    t_sole_vec = R2 @ np.array([1.0, 0.0])
    F_sole_normal = np.dot(F_sole, n_sole_vec) * n_sole_vec
    F_sole_tang = np.dot(F_sole, t_sole_vec) * t_sole_vec

    inp_path = os.path.join(WORK_DIR, f"{study_name}.inp")
    ax, ay, az = mat["a"]
    bx, by, bz = mat["b"]

    lines = ["*HEADING", f"{study_name} ({mat_key})", "*NODE"]
    for nid in sorted(nodes):
        x, y, z = nodes[nid]
        lines.append(f"{nid}, {x:.12f}, {y:.12f}, {z:.12f}")

    lines.append("*ELEMENT, TYPE=C3D10, ELSET=EALL")
    for el in elems:
        el = list(el)
        p0, p1, p2, p3 = nodes[el[1]], nodes[el[2]], nodes[el[3]], nodes[el[4]]
        if np.linalg.det(np.column_stack([p1 - p0, p2 - p0, p3 - p0])) < 0:
            el[2], el[3] = el[3], el[2]
            if len(el) >= 11:
                el[5], el[7] = el[7], el[5]
                el[9], el[10] = el[10], el[9]
        lines.append(", ".join(str(v) for v in el))

    lines.extend([
        "*ORIENTATION, NAME=OR1",
        f"{ax:.6f}, {ay:.6f}, {az:.6f}, {bx:.6f}, {by:.6f}, {bz:.6f}",
        f"*MATERIAL, NAME={mat_key}",
        "*ELASTIC, TYPE=ENGINEERING CONSTANTS",
        f"{mat['E1']:.1f}, {mat['E2']:.1f}, {mat['E3']:.1f}, {mat['nu12']:.3f}, {mat['nu13']:.3f}, {mat['nu23']:.3f}, {mat['G12']:.1f}, {mat['G13']:.1f},",
        f"{mat['G23']:.1f}",
        "*DENSITY",
        f"{mat['rho']:.4e}",
        f"*SOLID SECTION, ELSET=EALL, MATERIAL={mat_key}, ORIENTATION=OR1",
        "*NSET, NSET=NFIX_BOT",
    ])
    for i in range(0, len(nids_bot_xyz), 10):
        lines.append(", ".join(str(n) for n in nids_bot_xyz[i:i+10]))
    lines.append("*NSET, NSET=NSHELF_Z")
    for i in range(0, len(nids_shelf_z), 10):
        lines.append(", ".join(str(n) for n in nids_shelf_z[i:i+10]))
    lines.append("*NSET, NSET=NFIX_TOP")
    for i in range(0, len(nids_top_pin), 10):
        lines.append(", ".join(str(n) for n in nids_top_pin[i:i+10]))

    lines.extend([
        "*STEP", "*STATIC", "*BOUNDARY",
        "NFIX_BOT, 1, 3",
        "NSHELF_Z, 3, 3",
        "NFIX_TOP, 1, 2",
        "*CLOAD",
    ])

    fk_y, fk_z = F_keyhole[0] / len(nids_keyhole), F_keyhole[1] / len(nids_keyhole)
    for nid in nids_keyhole:
        lines.append(f"{nid}, 2, {fk_y:.6f}")
        lines.append(f"{nid}, 3, {fk_z:.6f}")

    fs_y, fs_z = F_sole_normal[0] / len(nids_sole), F_sole_normal[1] / len(nids_sole)
    for nid in nids_sole:
        lines.append(f"{nid}, 2, {fs_y:.6f}")
        lines.append(f"{nid}, 3, {fs_z:.6f}")

    lip_targets = nids_lip if len(nids_lip) >= 3 else nids_sole
    fl_y, fl_z = F_sole_tang[0] / len(lip_targets), F_sole_tang[1] / len(lip_targets)
    for nid in lip_targets:
        lines.append(f"{nid}, 2, {fl_y:.6f}")
        lines.append(f"{nid}, 3, {fl_z:.6f}")

    lines.extend([
        "*NODE FILE", "U",
        "*EL FILE, GLOBAL=NO", "S, E",
        "*NODE PRINT, NSET=NFIX_BOT", "RF",
        "*NODE PRINT, NSET=NSHELF_Z", "RF",
        "*NODE PRINT, NSET=NFIX_TOP", "RF",
        "*END STEP",
    ])
    with open(inp_path, "w") as f:
        f.write("\n".join(lines) + "\n")

    return inp_path, {
        "n_nodes": len(nodes),
        "n_elems": len(elems),
        "r_k": r_k.tolist(),
        "r_s": r_s.tolist(),
        "r_cg": r_cg.tolist(),
        "F_keyhole": F_keyhole.tolist(),
        "F_sole": F_sole.tolist(),
        "counts": (len(nids_bot_xyz), len(nids_shelf_z), len(nids_top_pin), len(nids_keyhole), len(nids_sole), len(nids_lip)),
    }
