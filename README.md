# Yamaha NS-P20 (5.1) Heavy-Duty 3D-Printed Wall Mounts (v2)

Custom parametric OpenSCAD mount system engineered specifically for the **Yamaha NS-P20 5.1 home cinema package** (`4× NS-B20` satellites + `1× NS-C20` horizontal center channel).

> **v2 Redesign Highlights:** Re-architected from the ground up into a **2-Piece Ground-Prep System** combining flat-printed wall cleats (`Z_bed = Y_w`) and side-printed **Open Warren Truss cradles** (`Z_bed = X_s`) with continuous unbroken XY perimeters, **`278.3 g` total PETG mass (`-61.9%` vs v1)**, **`0.00 mm²` structural overhangs (`>45.5°`)**, true sole-to-bezel support, **zero blind overhead keyholing**, anti-lift locks on all 5 channels, self-centering `60°` hex-V Nyloc pockets, unobstructed straight-on drilling, and **1:1 printable drilling templates**.

![Full Assembly Overview](renders/00_full_assembly_overview.png)

---

## Measured Yamaha Cabinet Geometry

Every contact pad, keyhole shoulder collar, sole catch lip, and cabinet collision test was derived directly from the official Yamaha `NS-P20` mechanical specifications:

| Model | Role | Dimensions (`W × H × D`) | Mass | Keyhole Slot / Entry / Drop | Flat Rear Boss | Flat Sole Pad Zone (`y_s`) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **NS-B20** | FL, FR, RL, RR | `115 × 176 × 88 mm` | `0.48 kg` | `5.02 mm` slot / `Ø9.91 mm` / `7.62 mm` | `66.2 × 108.1 mm` (`z_s ∈ [-85.4, +22.7]`) | `y_s ∈ [22.0, 88.0]`, `z_s = -95.5 mm` |
| **NS-C20** | Center | `291 × 101 × 103 mm` | `0.68 kg` | `150.0 mm` C-C / `5.05 mm` / `Ø9.46 mm` / `7.70 mm` | `212.3 × 52.6 mm` (`z_s ∈ [-34.4, +18.1]`) | `y_s ∈ [22.0, 103.0]`, `z_s = -58.5 mm` |

---

## Print Plates & Verified v2 Metrics

All meshes compiled via OpenSCAD `Manifold` backend and verified with [`verify_meshes.py`](verify_meshes.py) (`100%` watertight, exact body counts, `0.00 mm²` structural overhangs `> 45.5°` for `Z > 0.60 mm`, `0.000 mm³` interference across 20 collision/clearance/key booleans, positive sole contact across all 5 pitch angles).

Mass estimates assume real slicer parameters: **`4` walls, `35%` gyroid infill, PETG (`1.27 g/cm³`)**.

| Plate File (`.scad` / `.stl` / `.3mf`) | Print Qty | Role & Angles | Footprint (`X × Y × Z mm`) | Solid Vol | Est. PETG Mass | Bodies | Structural Overhangs (`>45.5°`) |
| :--- | :---: | :--- | :--- | :---: | :---: | :---: | :---: |
| [`01_ns_b20_front_x2`](scad/01_ns_b20_front_x2.scad) | **2×** | Front L/R Cleat + `+12°` Up Cradle (`0° / ±15°` yaw) | `239.7 × 146.3 × 35.9` | `34.5 cm³` | `43.4 g` ea (`86.8 g` pair) | `2` | **`0.00 mm²`** |
| [`02_ns_c20_center_x1`](scad/02_ns_c20_center_x1.scad) | **1×** | Center Open H-Rail Cleat (`150 mm`) + `2×` `+12°` Cradles | `212.4 × 249.9 × 31.4` | `58.7 cm³` | `72.3 g` | `3` | **`0.00 mm²`** |
| [`03_ns_b20_rear_x2`](scad/03_ns_b20_rear_x2.scad) | **2×** | Rear L/R Reversible Cleat (`-25 mm` drop) + `-20°` Arm (`0° / ±15° / ±30°`) | `188.4 × 221.2 × 35.9` | `41.5 cm³` | `52.7 g` ea (`105.4 g` pair) | `2` | **`0.00 mm²`** |
| [`05_accessory_hardware_kit_x1`](scad/05_accessory_hardware_kit_x1.scad) | **1×** | `8×` Collars (`OD 4.80`, `0.45 mm` L1 wall), `2×` `3.3 mm` Gauges (`5.0 mm` slot), `10×` U-Lock Keys (`6× S, 4× L`), `6×` Anti-Lift Clips | `97.8 × 110.8 × 14.9` | `10.9 cm³` | `13.8 g` | `26` | **`0.00 mm²`** |
| **Core 5.1 Set Total (`01×2 + 02×1 + 03×2 + 05×1`)** | **6 plates** | Complete 5.1 mount set (target `≤ 280 g`) | — | **`221.5 cm³`** | **`278.3 g`** (`-61.9%` vs v1) | `37` | **`0.00 mm²`** |

### Optional Rear / Front Variants (`qty = 0` in baseline)

| Optional Plate | Fits Cleat | Role | Footprint (`mm`) | Est. Mass | Overhangs (`>45.5°`) |
| :--- | :--- | :--- | :--- | :---: | :---: |
| [`01b_ns_b20_front_6deg_arm_x2`](scad/01b_ns_b20_front_6deg_arm_x2.scad) | Plate `01` Front Cleat | Shallower **`+6°` up** front cradle (replaces `01` arm when mounted closer to ear height) | `121.4 × 145.5 × 12.0` | `20.3 g` ea | **`0.00 mm²`** |
| [`04a_ns_b20_rear_30deg_arm_x2`](scad/04a_ns_b20_rear_30deg_arm_x2.scad) | Plate `03` or `04b` Rear Cleat | Steep **`-30°` down** rear cradle (for high walls / tight rooms) | `93.7 × 160.6 × 12.0` | `26.4 g` ea | **`0.00 mm²`** |
| [`04b_ns_b20_rear_cleat_flush_x2`](scad/04b_ns_b20_rear_cleat_flush_x2.scad) | Fits `-20°` or `-30°` Arm | **`0 mm` ceiling-flush** reversible rear cleat (`6 mm` mud-fillet bevel, top screw `-36 mm` below ceiling) | `96.7 × 221.2 × 35.9` | `24.8 g` ea | **`0.00 mm²`** |

<p align="center">
  <img src="renders/00_front_center_assembly_closeup.png" width="48%" alt="Front and Center Assembly"/>
  <img src="renders/00_rear_ceiling_fit_closeup.png" width="48%" alt="Rear Ceiling Fit Closeup"/>
</p>

---

## Hardware Bill of Materials (BOM)

Zero blind keyholing and zero `90°` countersunk splitting forces: every fastener sits flat against a printed bearing wall or self-centering `60°` hex-V Nyloc pocket (`M4` pocket V-vertex at `-4.10 mm`, `M5` at `-4.65 mm`).

| Usage | Qty | Exact Fastener Specification | Notes |
| :--- | :---: | :--- | :--- |
| **Speaker Keyhole Stud** | `6×` | **`M4 × 14 mm` or `M4 × 16 mm` DIN 7985** stainless pan-head screw | Paired with printed `Ø4.80 × 2.8 mm` (`ID 3.90 mm`) keyhole shoulder collar (`Plate 05`); set head underside gap to **`3.3 mm`** using the `5.0 mm` fork setup gauge |
| **Keyhole Lock Nut** | `6×` | **`M4` DIN 985 Nyloc** nylon-insert lock nut (`7.0 mm` AF) | Drops cleanly into side-open self-centering `60°` hex-V pocket (`3.2 mm` solid front wall, full nylon engagement) |
| **Cleat-to-Arm Joint Bolt** | `6×` | **`M5 × 20 mm` DIN 7985 / DIN 912** stainless pan-head or SHCS | Room/bottom-accessible cross-bolt locking bottom shelf (`4.5` cleat + `5.5` foot + `2.5` U-Lock key = `12.5 mm` grip -> `2.5 mm` thread past nut!) |
| **Cleat-to-Arm Lock Nut** | `6×` | **`M5` DIN 985 Nyloc** nylon-insert lock nut (`8.0 mm` AF) | Drops into bottom foot `60°` hex-V Nyloc pocket; locks pitch, lift, and yaw simultaneously |
| **Wall Mounting Screws** | `16–20×` | **`#8 × 1-1/2" (38 mm)` or `M5 × 40–50 mm` pan-head / washer-head wood screws** | **NEVER use `90°` countersunk screws** — cleats use `Ø11.2 × 1.0 mm` flat spotfaces (`3.5 mm` bearing thickness) |
| **Drywall / Masonry Anchors** | `8–16×` | **`Ø6 mm` Fischer DuoPower** (`M4/M5`) or **`3/16"` / `M5` SnapToggle** | Use `X = 0` centerline screws in wood studs; use wide `±38 mm` / `±55 mm` toggle ears in hollow drywall |
| **Damping Pads** | `10×` | **Included Yamaha `1.5 mm` foam/non-skid pads** (trimmed to `~12 × 12 mm`, `12 × 8.9 mm` on Center upper) | Seat into `1.2 mm` deep upper & sole pockets (`0.3 mm` proud of `-0.25 / -0.22 mm` clearance face -> **`0.05–0.08 mm`** net preload against cabinet eliminating buzz without warping bosses) |
| **Cable Strain Relief** | `10×` | Standard **`2.5–3.6 mm` nylon zip-ties** | Thread through cleat wire windows and lower arm strain-relief bridges (`>= 10.5 mm` cable exit clearance behind/below all terminals) |

---

## Slicer & Material Guidance

* **Materials:**
  * **PETG (Recommended baseline):** High toughness, smooth layer bonding, no brittle fracture on screw clamping, negligible creep for `0.48–0.68 kg` cabinets.
  * **ASA / ABS (Best thermal margin):** Use behind TVs, near sunlit windows, or under warm ceilings (`> 45 °C`). Print with enclosure / draft shield.
  * **PET-CF (Optional stiff upgrade):** Maximum truss stiffness on long `-20° / -30°` arms.
  * *Avoid standard PLA near TVs/sunny walls due to glass-transition softening above `45–50 °C`.*
* **Slicer Profile (`0.4 mm` nozzle):**
  * Layer height: **`0.20 mm`**
  * Perimeters / Walls: **`4`**
  * Top / Bottom layers: **`5`**
  * Infill: **`35% Gyroid`**
  * **Supports: OFF (`None`)** — every horizontal bore uses `35°–43°` teardrops, captive nut pockets open along `+Z_bed`, `keyhole_shoulder_collar()` prints flat (`OD 4.80 mm` / `0.45 mm` full single-wall ring on Layer 1), and `0.35 mm` bed-edge elephant-foot chamfers are built directly into cleats/arms.

---

## 1:1 Printable Drilling Templates & Clearances

Printable templates with `50.0 mm` and `100.0 mm` scale verification bars, stud centerlines (`16"` / `406.4 mm`), leveling slots (`±1.5 mm`), `25 mm` drop vs `0 mm` flush Rear toggle/stud markings, and exact TV/cornice clearance callouts:

* Multi-page home-printer PDF (`210 × 279 mm`, compatible with both **ISO A4** and **US Letter**): [`templates/drilling_template_1to1.pdf`](templates/drilling_template_1to1.pdf)
* Master 1:1 CAD SVG (`620 × 279 mm` true millimeters): [`templates/drilling_template_1to1.svg`](templates/drilling_template_1to1.svg)

> Always print the PDF at **`100% / Actual Size`** (never *Fit to Page*) and measure the bottom calibration scale bar (`50.0 mm` & `100.0 mm`) with a ruler before marking holes!

### Minimum Room & TV Clearances

1. **Center (`NS-C20`, `+12°` up):** Place keyhole datum `Z = 0` **`≥ 75 mm` below the TV bottom bezel** (at `+12°` tilt, the top front bezel rises to **`Z_max = +63.0 mm`**, giving `~12 mm` vertical gap at `75 mm` — use **`≥ 95 mm`** if you want `~32 mm` of hand room to drop the speaker in cleanly). Exposed **`28 mm`** solid top bubble-level shelf sits cleanly above the `(0, +2)` screw spotface (`Z_w = +8.2..+12.2 mm`).
2. **Front L/R (`NS-B20`, `+12°` / `+6°` up):** Keep Front `X = 0` centerline **`≥ 110 mm` outside the TV left/right bezel edges** (`NS-B20` at `+12°` pitch and `+15°` inward yaw sweeps to **`X = 84.9 mm`**, leaving `~25 mm` air gap to the TV bezel). Exposed **`17 mm`** bubble-level shelf (`Z_w = +12.0 mm`).
3. **Rear L/R (`NS-B20`, `-20°` / `-30°` down):**
   * **Ceiling / Cornice Drop:** Standard Plate `03` drops cleat top `25 mm` below ceiling (`6 mm` mud-fillet bevel, **`24 mm`** top bubble shelf). Plate `04b` provides `0 mm` flush option (top screw `-36 mm` keeps **`27.0 mm`** radial drill-chuck clearance for a `Ø50 mm` chuck).
   * **Rear Corner Side-Wall Clearance:** Keep Cleat `X = 0` centerline **`≥ 75 mm`** from side wall for `±15°` inward yaw, or **`≥ 95 mm`** from side wall for `±30°` inward yaw.

---

## Ground-Prep Installation Workflow

1. **Attach Cradle on the Ground (Zero Overhead Fumbling):**
   * Drop an `M4` Nyloc nut flat into each arm's captive `60°` hex-V pocket (self-centers on `x_s = 0`).
   * Slide a printed Keyhole Shoulder Collar (`Ø4.80 × 2.8 mm`) onto an `M4 × 14/16` pan-head screw (`Plate 05`), thread into the Nyloc nut, and adjust head underside protrusion to **`3.3 mm`** using the included `3.3 mm` setup fork gauge.
   * Stick `1.5 mm` Yamaha foam pads into the upper and sole `1.2 mm` pockets.
   * Hang the NS-B20/C20 cabinet onto the collared M4 stud (front bezel seats squarely onto the `4 mm` sole catch lip), then slide the **Top Anti-Lift Slide Clip** into the dovetail crown from the side until flush.
2. **Mount Wall Cleat Straight-On with Bubble Level:**
   * Tape the printed 1:1 template onto the wall, align stud line (`X = 0`) or drywall toggle ears, drill, and install with flat pan/washer-head screws (`≥ 26 mm` chuck clear everywhere; use the `+38 / +55 mm` vertical slot to dial in level with a torpedo level resting on the exposed top shelf).
3. **Drop, Index Yaw & Lock (`M5 × 20`):**
   * Hook the pre-assembled arm/speaker downward onto the wall cleat top drop-pin (`0° / ±15°` front, `0° / ±15° / ±30°` rear).
   * Insert the **`S` Key (`0° / ±30°`)** or **`L` Key (`±15°`)** (`11.6 mm` wide, `1.84 mm` solid top bridge) up from underneath the bottom lock foot into the aligned yaw bore, push an **`M5 × 20`** bolt through into the bottom foot's captive `60°` hex-V `M5` Nyloc nut, and tighten snug. Route speaker wire behind the `>= 10.5 mm` bottom/rear clearance channel and secure with zip-ties.

---

## AV Receiver (AVR) Calibration Note

In your AVR speaker settings, set all five `NS-B20` and `NS-C20` channels to **`SMALL`** with a **`120–150 Hz`** high-pass crossover to the subwoofer (`NS-SWP20 / SW20`). Their compact `70 mm` (`2-3/4"`) drivers are engineered as upper-bass/mid/high satellites — crossing at `120–150 Hz` dramatically improves dialogue clarity, headroom, and mechanical safety while eliminating wall-mount cabinet resonance.

---

## Rebuilding & Automated Verification

```bash
# Re-verify all STL watertightness, mass, overhangs, boolean collisions, wire clearance & chuck clearance:
python3 verify_meshes.py

# Regenerate 1:1 drilling PDF & SVG templates:
python3 generate_templates.py
```

<details>
<summary>Plate Renders (Isometric Bed Layouts)</summary>

| Front `01` (`x2`) | Center `02` (`x1`) | Rear `03` (`x2`) | Hardware Kit `05` (`x1`) |
| :---: | :---: | :---: | :---: |
| ![01](renders/01_ns_b20_front_x2_iso.png) | ![02](renders/02_ns_c20_center_x1_iso.png) | ![03](renders/03_ns_b20_rear_x2_iso.png) | ![05](renders/05_accessory_hardware_kit_x1_iso.png) |
| **Front +6° `01b`** | **Rear -30° `04a`** | **Rear 0mm Flush `04b`** | |
| ![01b](renders/01b_ns_b20_front_6deg_arm_x2_iso.png) | ![04a](renders/04a_ns_b20_rear_30deg_arm_x2_iso.png) | ![04b](renders/04b_ns_b20_rear_cleat_flush_x2_iso.png) | |

</details>
