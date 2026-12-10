# Yamaha NS-B20 & NS-C20 (NS-P20 5.1) Custom 3D-Printed Wall Mounts

Custom parametric 3D-printed mounts engineered from the official **Yamaha NS-P20** owner's manual dimensions for:
- **4× NS-B20** (`115 × 176 × 88 mm`, `0.48 kg`, single centered rear keyhole)
- **1× NS-C20** (`291 × 101 × 103 mm`, `0.68 kg`, dual rear keyholes at `150.0 mm` spacing)

![Full 5.1 Assembly Fit Check](renders/00_full_assembly_overview.png)
![Rear Ceiling-Edge Mount & Dovetail Safety Wedge Closeup](renders/00_rear_ceiling_fit_closeup.png)

---

## 1. Files & Print Quantities

All `.stl` and `.3mf` files are pre-oriented **flat on the build plate (`Z = 0`)** and require **ZERO supports**.

| File | Qty | Role & Angles | Footprint (X × Y × Z) | Est. Filament (PETG) |
| :--- | :---: | :--- | :--- | :---: |
| `stl/01_ns_b20_front_x2.stl` | **2** | **Front Left & Front Right** (NS-B20, **+12° up**) | `90 × 134 × 59 mm` | ~104 g each |
| `stl/02_ns_c20_center_x1.stl` | **1** | **Center** under TV (NS-C20, **+12° up**, 150 mm dual keyhole) | `182 × 94 × 49 mm` | ~113 g |
| `stl/03_ns_b20_rear_left_x1.stl` | **1** | **Rear Left** ceiling edge (**-20° down**, **+15° inward**, mounts on **RIGHT** side of back wall) | `96 × 180 × 63 mm` | ~130 g |
| `stl/04_ns_b20_rear_right_x1.stl` | **1** | **Rear Right** ceiling edge (**-20° down**, **-15° inward**, mounts on **LEFT** side of back wall) | `96 × 180 × 63 mm` | ~130 g |
| `stl/05_accessory_hardware_kit_x1.stl` | **1** | **2× 6 mm Setup Gauges** + **2× STD** & **2× SNUG** Ceiling Safety Keeper Wedges | `69 × 75 × 18 mm` | ~10 g |

- **Total filament:** ~`591 g` (~0.6 kg spool).
- **Source CAD:** `scad/yamaha_mounts_lib.scad` (OpenSCAD parametric — pitch, yaw, and clearances can all be customized).

---

## 2. Recommended Print Settings

- **Material:** **PETG** (recommended for zero long-term creep under ceiling/warm room loads), **ASA/ABS**, or **PLA+** (do not use standard brittle/low-temp PLA near sun-heated ceilings).
- **Layer Height:** `0.20 mm` (`0.4 mm` nozzle)
- **Perimeters / Walls:** **4 walls** (critical for screw & M4 bolt boss strength)
- **Top / Bottom Layers:** **5 top / 5 bottom**
- **Infill:** **35% Gyroid** (or Cubic)
- **Supports:** **NONE (Disabled)** — all overhangs are `≤ 45°` except the tiny `1.5 mm` hex-pocket lip.
- **Orientation:** Already pre-oriented in `.stl` / `.3mf` with the flat wall flange on the print bed.

---

## 3. Bill of Hardware (Off-the-Shelf Fasteners)

1. **Keyhole Locking Screws (Speaker-to-Mount) — ×6 sets:**
   - **6× `M4 × 16 mm` (or `M4 × 18 mm`) Pan/Button-Head Machine Screws** (head diameter `~7.5–8.0 mm`, fits the NS-B20/NS-C20 keyhole entry and narrow slot cleanly).
   - **6× `M4` Standard Hex Nuts** (`7.0 mm` across flats).
2. **Wall Mounting Screws — ×19 screws:**
   - **19× `4 mm (#8) × 35–45 mm` Countersunk Wood/Drywall Screws** + appropriate **wall anchors / Fisher plugs** for masonry, brick, or hollow drywall (`4×` per NS-B20 mount = `16×`, plus `3×` for the NS-C20 center mount).
3. **Optional Anti-Vibration Pads:**
   - Reuse the **foam non-skid pads** included in the Yamaha NS-P20 box on the 2 bottom sole pads of each mount (`1 mm` clearance is already built in!).

---

## 4. Assembly & Wall Installation Guide

### Step 1 — Pre-Assemble Keyhole Bolts onto Brackets
1. Slide an **M4 hex nut** into the side-entry captive nut slot on each bracket (`1` per NS-B20 bracket; `2` on the Center bracket).
2. Thread an **M4 × 16 mm pan-head bolt** through the front faceplate into the captive nut (and slightly into the rear friction lock bore behind the nut so vibration cannot back it out).
3. Slip the **3D-printed `6mm` U-fork Setup Gauge** behind the M4 screw head and tighten until the screw head rests snug against the `6mm` gauge, then pull the gauge out. This guarantees the exact **6 mm protrusion** specified by Yamaha.

### Step 2 — Mount Front & Center Brackets Below TV
- Place the **Center (`02`)** mount centered beneath the TV using the **3 countersunk wall holes** (right hole has a `±1.5 mm` leveling slot). Ensure enough vertical margin below your TV bezel (`speaker top sits ~43 mm above the top of the bracket's keyhole screws, tilted +12° up`).
- Place **Front Left & Front Right (`01`)** symmetrically on either side of the TV (`+12°` upward tilt).
- Hang each speaker onto its protruding M4 screw(s) and push down firmly ~8 mm so the screw shaft locks in the narrow top slot of the keyhole and the speaker rests on the dual bottom support pads.

### Step 3 — Mount Rear Ceiling-Edge Brackets (`03` & `04`)
- Verify the **back-plate engraving** before drilling:
  - **`RL` (`03_ns_b20_rear_left_x1`)** mounts on the **RIGHT side of the rear wall** (when standing inside the room facing the rear wall — i.e., behind the listener's left shoulder when facing the TV) and aims inward + `-20°` down.
  - **`RR` (`04_ns_b20_rear_right_x1`)** mounts on the **LEFT side of the rear wall** (when facing the rear wall) and aims inward + `-20°` down.
- Press the bracket's flat top edge **flush against the wall-ceiling corner** (`^^^ FLUSH TO CEILING ^^^`). Notice there is built-in `~68 mm` ceiling clearance even while lifting the speaker upward to hook onto the keyhole!
- Fasten the **2 top tension screws** first (one has a leveling slot), then the **2 lower side stabilizer screws**.
- Run the speaker wire up through the central open wire channel, clip into the NS-B20 spring terminals, and hang the speaker down onto the M4 keyhole bolt.
- **Lock the Rear Safety Keeper Wedge:** Slide the **`STD`** (or **`SNUG`** for tighter fit) **Dovetail Safety Keeper Wedge** straight down from the top into the vertical dovetail slot on top of the bracket until the side detent clicks. Its contoured forward tongue sits right above the speaker's rear boss shoulder so the `-20°` downward-tilted speaker **cannot unhook upward**, while pulling the wedge straight up lets you remove the speaker anytime.
