# Engineering Workflow & Structural 3D-Printing + FEA Guidelines

Complete record of how **`yamaha-51-speaker-mounts` (`v2.2`)** progressed from raw speaker dimensions to support-free FDM prints and orthotropic CalculiX FEA validation, plus reusable rules for future structural 3D-printed hardware.

---

## Part 1: Step-by-Step Case Study (`Initial -> 3D Printable -> FEA`)

### Stage 1 — Initial CAD Architecture & Physical Constraints (`v1 -> v2`)

1. **Ground Every Datum in Physical Measurements (`NS-P20` Manual):**
   * Defined exact speaker envelopes in [`scad/yamaha_mounts_lib.scad`](scad/yamaha_mounts_lib.scad) (`ghost_ns_b20()`, `ghost_ns_c20()`):
     * **NS-B20 (`FL, FR, RL, RR`):** `115 × 176 × 88 mm`, `0.48 kg`, single keyhole (`5.02 mm` slot / `Ø9.91 mm` entry / `7.62 mm` drop), flat rear boss (`66.2 × 108.1 mm`), terminal pocket (`31.9 mm` wide, `z_s ∈ [-88.1, -25.5]`), underside sole zone (`y_s ∈ [22.0, 88.0]`, `z_s = -95.5 mm`).
     * **NS-C20 (`Center`):** `291 × 101 × 103 mm`, `0.68 kg`, dual keyholes `150.0 mm` C-C (`5.05 mm` slot / `Ø9.46 mm` entry / `7.70 mm` drop), flat rear face (`212.3 × 52.6 mm`), wire terminals (`x_s ∈ [+18.5, +49.2]`), sole zone (`y_s ∈ [22.0, 103.0]`, `z_s = -58.5 mm`).
2. **2-Piece Ground-Prep System (Zero Overhead Keyholing):**
   * Split every mount into a **Wall Cleat** + detachable **Cradle Arm**.
   * You install the `M4` screw, printed shoulder collar (`OD 4.80 / ID 3.90 / 2.8 mm`), `3.3 mm` protrusion gauge, foam pads, and top anti-lift slide clip onto the speaker **on a workbench**, drill and level the cleat **straight-on with `≥ 25 mm` chuck radius (`26.0–32.4 mm`)**, then drop the speaker arm onto the cleat's top hook pin (`Ø5.0 mm`) and lock yaw/lift from below using an indexed **U-Lock Yaw Key** (`S`: `0°/±30°`, `L`: `±15°`) and **`M5 × 20` + Nyloc**.
3. **Room Clearances, Wire Channels & Vibration Control:**
   * Parameterized tilt options (`+12°` / `+6°` Front, `+12°` Center, `-20°` / `-30°` Rear; `-25 mm` drop vs `0 mm` flush Rear cleats), kept **`≥ 12.5 mm`** clear cable exit paths + zip-tie bridges, recessed `1.2 mm` foam pad pockets (`0.3 mm` proud preload against Yamaha's `1.5 mm` pads), and generated 1:1 printable drilling templates via [`generate_templates.py`](generate_templates.py).

---

### Stage 2 — 3D Printability, DFM & Automated Pre-Print Verification

1. **Align Print Layer Orientation (`Z_bed`) with Primary Stress:**
   * **Wall Cleats (`cleat_to_print_bed()`, `Z_bed = Y_w`):** Printed flat against the wall face for broad bed adhesion (`3,076–8,274 mm²`) and flat panning (`Ø11.2 × 1.0 mm` spotfaces for pan/washer-head screws — **never `90°` countersinks**, which wedge open layer lines).
   * **Cradle Arms (`arm_to_print_bed()`, `Z_bed = X_s`):** Printed **on their side** as open 2D Warren trusses (`12.0 mm` Z-height) so `4` continuous XY perimeters run uninterrupted lengthwise along every truss chord.
   * Packed all `7` plates (`01..05`) well inside **`256 × 256 × 256 mm`** build volume (max plate `212.4 × 249.3 × 31.4 mm`).
2. **Eliminate Supports, Floating Bridges & Boolean Slivers:**
   * Modeled all horizontal bores with **`35°–43°` teardrops** and `42.9°` top-hook reliefs (`0.00 mm²` structural overhangs `> 45.5°`).
   * Used **`60°` hex-V captive Nyloc pockets** opening toward `+Z_bed` so nuts drop in and self-center with zero unsupported bridges.
   * Added **`0.35 × 0.55 mm` (`bed_chamfer`)** first-layer elephant-foot bevels and merged adjacent 2D socket/relief profiles in 2D `union()`s before extruding via **OpenSCAD `--backend=Manifold`**.
3. **Automate Every Geometry Check Before Slicing ([`verify_meshes.py`](verify_meshes.py)):**
   * Verified: STL watertightness, exact body counts (`2, 1, 3, 2, 1, 1, 26`), plate bounding boxes, `0.00 mm²` structural overhangs (`>45.5°`), slicer mass (`4` walls / `35%` gyroid), **25 OpenSCAD Boolean collision/wire/U-lock/sole-contact tests**, **3 drill-chuck checks**, and visually inspected multi-angle renders (`renders/*.png`).

---

### Stage 3 — Orthotropic FEA Simulation (`Gmsh` + `CalculiX` `C3D10`) & Iteration

1. **Model Real Orthotropic FDM Material & Equilibrium Physics ([`fea/fea_pipeline.py`](fea/fea_pipeline.py)):**
   * Converted STL solids (with bed chamfer & text disabled cleanly) into quadratic **`C3D10`** tetrahedral meshes via **Gmsh** using `.12f` double-precision nodal formatting and positive-determinant element checking.
   * Assigned **orthotropic engineering constants (`*ELASTIC, TYPE=ENGINEERING CONSTANTS` + `*ORIENTATION`)** modeling `4` walls + `35%` gyroid:
     * **ABS:** `E_xy = 1800 MPa`, `E_z = 1200 MPa`, `yield_xy = 35 MPa`, `yield_z = 18 MPa` (`1.04 g/cm³`).
     * **PETG:** `E_xy = 1650 MPa`, `E_z = 1000 MPa`, `yield_xy = 42 MPa`, `yield_z = 16 MPa` (`1.27 g/cm³`).
   * Applied exact 2D static equilibrium forces across the M4 keyhole bearing wall (`yl ∈ [-3.8, -0.1]`), sole bearing pad, and catch lip under **`1×` static gravity** and **`5×` overload + bump** (`23.54 N` down + `10 N` forward NS-B20; `16.68 N + 7 N` per NS-C20 arm).
2. **Simulate -> Inspect Contours -> Reinforce -> Verify Convergence:**
   * **`v2` Baseline FEA:** Exposed **`~189–190 mm` `5×` sag** in the unbraced `1.68 mm` sole cantilever (`Rear Cleat` passed at `10.12 MPa, SF = 1.78`).
   * **`v2.1` Iteration:** Added under-sole Warren truss -> cut deflection ~16× (`11.26 mm` on Rear `-30°`), while contour plots revealed hinge flexing at the sole root (`40.8 MPa`), an unbraced `33 mm` wire-channel span on Front `+12°` (`25.2 mm` sag, `52.7 MPa`), a `0.6 mm` thin M5 Nyloc cap (`53.6–123.8 MPa`), and a long upper keyhole diagonal (`48.5 MPa`).
   * **`v2.2` Reinforced Final:** Deepened under-sole truss (`sole_tip_z = -7.8`), added foot-to-sole triangulation (`foot_toe_node` / `w_under_elbow`), thickened the M5 Nyloc cap (`0.6 -> 2.4 mm`) & M4 rear wall (`2.0 -> 2.4 mm`), and added a rear keyhole V-brace (`p_boss_rear`).
   * Verified **`0.00%` reaction-force error**, **`+1.06%` h-refinement mesh convergence** (`3,297 -> 10,268` `C3D10` tets on Rear `-30°`: `9.07 -> 9.17 MPa`), **`2.4×` lower Z-layer peel (`S33`)** in Side-Printed vs Flat-Printed orientation, and **`SF = 2.26–4.07`** across all arms even at **`5×` overload** (`SF = 14.7–26.7` static, `0.10–0.56 mm` static sag).

See [README.md](README.md#calculix-fea-verification-orthotropic-3d-c3d10) for the full comparative FEA table and BOM.

---

## Part 2: Reusable Guidelines for Structural 3D Prints

### 1. Structural & Printability Rules
1. **Orient Continuous Fibers Along Stress:** Never place cantilever bending across Z-layers. Split brackets so flat plates print on the bed (`Z_bed` normal to plate) and truss arms print **on their side** (`Z_bed` out-of-plane).
2. **Ban `90°` Countersunk Screws:** Always use **pan-head, socket-head, or washer-head fasteners** on flat spotfaces (`Ø11+ mm`) with a captive hex/Nyloc pocket on the opposite side.
3. **Favor Outer Shells & Truss Depth Over Solid Fill:** Bending stiffness scales with beam depth cubed ($I \propto d^3$); **4–5 perimeters + `35%` gyroid** with an open triangulated Warren truss beats a thin `100%` infill beam on both stiffness and weight.
4. **Bake Supports Out of the CAD:**
   * Horizontal holes: **`35°–43°` teardrops** (roof peak pointed toward `+Z_bed`).
   * Captive hex pockets: **`60°` V-floor** opening upward along `+Z_bed`.
   * First-layer edges: **`0.3–0.4 mm` (`~35°–40°`) bed chamfers** built in.
5. **Automate Fit & Clearance Audits in Code:** Before slicing, script checks for watertightness, overhangs `> 45°`, wire bends, tool/drill-chuck clearances (`≥ 25 mm` radius for a `Ø50 mm` chuck), and Boolean collisions at extreme travel/yaw limits.

### 2. Orthotropic FEA Rules
6. **Use Orthotropic FDM Properties & Track `S33` Z-Peel:** Model `E_xy` separately from `E_z` (typically `0.6–0.7 × E_xy`), and always compare local build-direction tensile stress (`S33`) against inter-layer yield (`~16–18 MPa` for ABS/PETG), not just XY tensile strength.
7. **Model Realistic Fastener Bearing Zones:** Apply tension/shear only on the actual loaded washer/bore bearing wall, never across unloaded back-side nut retainer caps.
8. **Validate Solver Trust Before Reading Peak Stress:**
   * Check global reaction-force (`RF`) sum against applied loads (`< 1%` error).
   * Visually inspect stress contour plots to catch local point-load spikes vs real structural bending.
   * Run at least one `2–3×` finer mesh check (`< 5%` stress/displacement drift) to verify no sharp-corner singularity.
9. **Design to Two Load Cases (`1×` Service + `5×` Shock):** Target **`< 1.0 mm` deflection at `1×`** (prevents visible sag/creep) and **`SF ≥ 1.5–2.0` at `5×` overload + bump** (covers cable tugs, cleaning bumps, and aging creep).
