#!/usr/bin/env python3
"""
Generate 1:1 Printable Wall Drilling Templates (SVG + Multi-Page PDF)
for Yamaha NS-P20 v2 Speaker Mounts.

All coordinates strictly match scad/yamaha_mounts_lib.scad (millimeters).
PDF uses 210 x 279 mm pages (fits both ISO A4 & US Letter at 100% Actual Size).
"""
import os
import xml.etree.ElementTree as ET
from reportlab.lib.units import mm
from reportlab.lib import colors
from reportlab.pdfgen import canvas

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "templates")
os.makedirs(OUT_DIR, exist_ok=True)
PDF_PATH = os.path.join(OUT_DIR, "drilling_template_1to1.pdf")
SVG_PATH = os.path.join(OUT_DIR, "drilling_template_1to1.svg")

PAGE_W_MM = 210.0
PAGE_H_MM = 279.0

SPECS = [
    {
        "id": "FRONT",
        "title": "PAGE 1 / 3 : FRONT L / R (NS-B20, +12 deg / +6 deg Up)",
        "subtitle": "Print Qty: 2x Cleat (Plate 01) | Datum Z=0 is Keyhole Lock Center | +12.0 mm Cleat Top",
        "anchor_x_mm": 108.0,
        "anchor_y_mm": 192.0,
        "plate_outline": [
            (-48.2, -42.2), (48.2, -42.2), (48.2, -21.8), (8.2, -21.8),
            (8.2, 12.0), (-8.2, 12.0), (-8.2, -21.8), (-48.2, -21.8)
        ],
        "spine_box": (-8.2, -128.0, 16.4, 140.0),
        "pivot_top_z": -65.0,
        "pivot_bot_z": -114.0,
        "bubble_shelf": (-8.5, 8.6, 17.0, 3.4),
        "holes": [
            (  0.0,   2.0, 5.0, 0.0, "STUD TOP (0, +2)"),
            (  0.0, -32.0, 5.0, 0.0, "STUD BOT (0, -32)"),
            (-38.0, -32.0, 5.0, 0.0, "TOGGLE L (-38, -32)"),
            ( 38.0, -32.0, 5.0, 1.5, "SLOT R (+38, -32)"),
        ],
        "notes": [
            "1. TV-BEZEL CLEARANCE: Keep Front X=0 centerline >= 110 mm outside TV side bezel edge.",
            "   (At +12 deg tilt / +15 deg inward yaw, NS-B20 sweeps X = 84.9 mm -> ~25 mm air gap at 110 mm.)",
            "2. STUD SPACING: Standard 16 in (406.4 mm) stud spacing; align X=0 holes into stud,",
            "   OR use wide +-38 mm Toggle Ears (min >= 26.0 mm radial drill-chuck clearance on all holes).",
            "3. LEVELING: Use exposed flat top shelf (Z = +12.0 mm) with torpedo bubble level.",
            "   Drill (0, -32) & (-38, -32) first, level on wall, mark (+38, -32 +-1.5 mm) slot last.",
            "4. FASTENERS: #8 / M5 x 40-50 mm pan/washer-head screws (NEVER 90 deg countersunk screws!).",
        ],
    },
    {
        "id": "CENTER",
        "title": "PAGE 2 / 3 : CENTER CHANNEL (NS-C20 Open H-Rail, +12 deg Up)",
        "subtitle": "Print Qty: 1x Open H-Rail Cleat (Plate 02) | 150.0 mm Dual Hooks | 128 mm Open Wire Bay",
        "anchor_x_mm": 105.0,
        "anchor_y_mm": 170.0,
        "plate_outline": [
            (-88.0, 5.5), (-65.2, 5.5), (-65.2, 12.2), (-44.8, 12.2), (-44.8, 5.5),
            (-14.0, 5.5), (-14.0, 12.2), (14.0, 12.2), (14.0, 5.5),
            (44.8, 5.5), (44.8, 12.2), (65.2, 12.2), (65.2, 5.5), (88.0, 5.5),
            (88.0, -86.2), (66.8, -86.2), (66.8, -42.0), (-66.8, -42.0),
            (-66.8, -86.2), (-88.0, -86.2)
        ],
        "spine_box": (-6.0, -48.2, 12.0, 56.0),
        "pivot_top_z": -32.0,
        "pivot_bot_z": -74.0,
        "bubble_shelf": (-14.0, 8.2, 28.0, 4.0),
        "holes": [
            (  0.0,   2.0, 5.0, 0.0, "STUD TOP (0, +2)"),
            (  0.0, -38.0, 5.0, 0.0, "STUD BOT (0, -38)"),
            (-55.0,   2.0, 5.0, 0.0, "TOGGLE L (-55, +2)"),
            ( 55.0,   2.0, 5.0, 1.5, "SLOT R (+55, +2)"),
        ],
        "notes": [
            "1. TV-BEZEL CLEARANCE: Place Datum Z=0 >= 75 mm BELOW bottom edge of TV bezel (>= 95 mm for extra hand room).",
            "   (At +12 deg tilt, NS-C20 front top bezel sweeps to Z = +63.0 mm -> ~12 mm gap at 75 mm / ~32 mm at 95 mm.)",
            "2. STUD SPACING: X=0 centerline screws anchor directly into center wall stud (if centered);",
            "   otherwise +-55 mm wide drywall Toggle Ears span 110 mm (drill-chuck clear >= 32.4 mm!).",
            "3. TERMINAL BAY: 128 mm wide open bay between X=-64 and +64 clears rear spring terminals.",
            "4. LEVELING SHELF: Solid 28 mm exposed top shelf (Z = +8.2..+12.2 mm) sits cleanly above (0,+2) screw.",
        ],
    },
    {
        "id": "REAR",
        "title": "PAGE 3 / 3 : REAR SURROUND L / R (NS-B20 Reversible, -20 deg / -30 deg Down)",
        "subtitle": "Print Qty: 2x Cleat (Plate 03: -25 mm drop | Plate 04b: 0 mm flush) | Z_ceil = 0 Line at Top",
        "anchor_x_mm": 144.0,
        "anchor_y_mm": 258.0,
        "plate_outline": [
            (-48.2, -71.2), (48.2, -71.2), (48.2, -50.8), (12.0, -50.8),
            (12.0, -25.0), (-12.0, -25.0), (-12.0, -50.8), (-48.2, -50.8)
        ],
        "spine_box": (-8.2, -245.2, 16.4, 220.2),
        "pivot_top_z": -95.0,
        "pivot_bot_z": -233.0,
        "bubble_shelf": (-12.0, -33.5, 24.0, 8.5),
        "holes": [
            (  0.0,  -61.0, 5.0, 0.0, "DROP=25 STUD TOP (0, -61)"),
            (-38.0,  -61.0, 5.0, 0.0, "DROP L (-38, -61)"),
            ( 38.0,  -61.0, 5.0, 1.5, "DROP R (+38, -61)"),
            (  0.0, -185.0, 5.0, 0.0, "DROP=25 STUD BOT (0, -185)"),
            (  0.0,  -36.0, 5.0, 0.0, "FLUSH 0mm TOP (0, -36)"),
            (-38.0,  -36.0, 5.0, 0.0, "FLUSH L (-38, -36)"),
            ( 38.0,  -36.0, 5.0, 1.5, "FLUSH R (+38, -36)"),
            (  0.0, -160.0, 5.0, 0.0, "FLUSH 0mm BOT (0, -160)"),
        ],
        "notes": [
            "1. CEILING / CORNICE CLEARANCE: Align Z=0 top line flush with ceiling or 25 mm above crown molding.",
            "2. DRILL-CHUCK CLEAR: Top screws (-36 mm below top) & bottom (-160) leave >= 27.0 mm clear.",
            "3. REAR CORNER CLEARANCE: Keep X=0 centerline >= 75 mm from side wall (+-15 deg yaw),",
            "   OR >= 95 mm from side wall (+-30 deg yaw) to eliminate corner cabinet clash.",
            "4. MODES: SOLID RED = Plate 03 (25 mm drop, std) | DASHED BLUE = Plate 04b (0 mm flush).",
            "5. YAW INDEXING: Reversible cleat fits BOTH Left & Right corners (0 / +-15 / +-30 deg S/L keys).",
        ],
    },
]


def draw_pdf_crosshair(c, cx_mm, cy_mm, d_mm, slot_dz_mm=0.0, dashed=False, label="", page_id=""):
    cx = cx_mm * mm
    cy = cy_mm * mm
    r = (d_mm / 2.0) * mm
    spot_r = 5.6 * mm

    c.saveState()
    if dashed:
        c.setDash(2.5, 2.0)
        c.setStrokeColor(colors.HexColor("#1d4ed8"))
    else:
        c.setStrokeColor(colors.HexColor("#dc2626"))
    c.setLineWidth(0.75)

    ch = 6.5 * mm
    c.line(cx - ch, cy, cx + ch, cy)
    c.line(cx, cy - ch, cx, cy + ch)

    c.setLineWidth(0.45)
    c.circle(cx, cy, spot_r, stroke=1, fill=0)

    c.setLineWidth(1.0)
    if slot_dz_mm > 0.0:
        sd = slot_dz_mm * mm
        c.roundRect(cx - r, cy - r - sd, 2 * r, 2 * r + 2 * sd, r, stroke=1, fill=0)
    else:
        c.circle(cx, cy, r, stroke=1, fill=0)

    if label:
        c.setFont("Helvetica-Bold", 6.2)
        c.setFillColor(colors.HexColor("#1d4ed8") if dashed else colors.HexColor("#b91c1c"))
        if page_id == "FRONT" and ("-38" in label or "+38" in label):
            c.drawCentredString(cx, cy + 7.4 * mm, label)
        elif page_id == "CENTER" and ("STUD TOP" in label):
            c.drawCentredString(cx + 23.0 * mm, cy - 3.5 * mm, label)
        elif page_id == "CENTER" and ("-55" in label or "+55" in label):
            c.drawCentredString(cx, cy + 7.2 * mm, label)
        elif page_id == "REAR" and ("+38" in label):
            c.drawCentredString(cx, cy + 7.2 * mm, label)
        elif page_id == "REAR" and ("(0, -36)" in label):
            c.drawCentredString(cx + 28.0 * mm, cy - 8.2 * mm, label)
        elif page_id == "REAR" and ("(0, -61)" in label):
            c.drawCentredString(cx, cy - 8.8 * mm, label)
        elif page_id == "REAR" and ("DROP L (-38" in label):
            c.drawCentredString(cx, cy - 9.0 * mm, label)
        elif page_id == "REAR" and ("-38" in label):
            c.drawRightString(cx - 7.0 * mm, cy - 1.5 * mm, label)
        elif "(+38" in label:
            c.drawString(cx + 7.0 * mm, cy + 1.5 * mm, label)
        else:
            c.drawString(cx + 7.0 * mm, cy + 1.5 * mm, label)
    c.restoreState()


def draw_pdf_ruler(c, x_mm, y_mm, length_mm=100.0, two_line=False):
    c.saveState()
    c.setStrokeColor(colors.black)
    c.setFillColor(colors.black)
    c.setLineWidth(0.8)
    x0, y0 = x_mm * mm, y_mm * mm
    c.line(x0, y0, x0 + length_mm * mm, y0)
    for k in range(0, int(length_mm) + 1, 10):
        tx = x0 + k * mm
        tick_h = (4.5 if k % 50 == 0 else 2.5) * mm
        c.line(tx, y0, tx, y0 + tick_h)
        if k in (0, 50, 100):
            c.setFont("Helvetica-Bold", 7.5)
            c.drawCentredString(tx, y0 + 5.5 * mm, f"{k} mm")
    c.setFont("Helvetica", 6.5)
    if two_line:
        c.drawString(x0, y0 - 3.6 * mm, "VERIFY 50.0 mm & 100.0 mm EXACTLY")
        c.drawString(x0, y0 - 7.0 * mm, "(Print at 100% / Actual Size - NO Fit-to-Page)")
    else:
        c.drawString(x0, y0 - 4.0 * mm, "PRINT SCALE VERIFICATION BAR (MUST MEASURE EXACTLY 50.0 mm & 100.0 mm AFTER PRINTING AT 100% / ACTUAL SIZE)")
    c.restoreState()


def generate_pdf_clean():
    c = canvas.Canvas(PDF_PATH, pagesize=(PAGE_W_MM * mm, PAGE_H_MM * mm))
    c.setTitle("Yamaha NS-P20 v2 Wall Mounts - 1:1 Drilling Templates")

    for spec in SPECS:
        c.setFillColor(colors.HexColor("#0f172a"))
        c.setFont("Helvetica-Bold", 11.0)
        c.drawString(12 * mm, (PAGE_H_MM - 11) * mm, spec["title"])
        c.setFont("Helvetica", 7.6)
        c.setFillColor(colors.HexColor("#334155"))
        c.drawString(12 * mm, (PAGE_H_MM - 16) * mm, spec["subtitle"])

        c.setStrokeColor(colors.HexColor("#cbd5e1"))
        c.setLineWidth(0.4)
        c.rect(8 * mm, 8 * mm, (PAGE_W_MM - 16) * mm, (PAGE_H_MM - 16) * mm)

        is_rear = (spec["id"] == "REAR")
        ax = spec["anchor_x_mm"]
        ay = spec["anchor_y_mm"]

        c.saveState()
        c.setDash(4, 3)
        c.setStrokeColor(colors.HexColor("#64748b"))
        c.setLineWidth(0.5)
        c.line(ax * mm, (14 if is_rear else 60) * mm, ax * mm, (ay + 4 if is_rear else ay + 25) * mm)
        x_datum_0 = (ax - 95) if is_rear else 16.0
        x_datum_1 = (ax + 52) if is_rear else (PAGE_W_MM - 16.0)
        c.line(x_datum_0 * mm, ay * mm, x_datum_1 * mm, ay * mm)
        c.setFont("Helvetica-Bold", 6.8)
        c.setFillColor(colors.HexColor("#475569"))
        datum_lbl = "CEILING / CORNICE LINE (Z = 0.0 mm)" if is_rear else "SPEAKER KEYHOLE DATUM (Z = 0.0 mm)"
        c.drawString((x_datum_0 + 2) * mm, (ay + 2.0 if is_rear else ay - 4.5) * mm, datum_lbl)
        if is_rear:
            c.drawRightString((ax - 12) * mm, 12.0 * mm, "X = 0 STUD LINE")
        else:
            c.drawCentredString(ax * mm, 55.0 * mm, "X = 0 STUD CENTERLINE (16 in = 406.4 mm)")
        c.restoreState()

        # Cleat geometry
        c.saveState()
        c.setStrokeColor(colors.HexColor("#0f172a"))
        c.setFillColor(colors.HexColor("#f1f5f9"))
        c.setLineWidth(0.9)
        sbx, sby, sbw, sbh = spec["spine_box"]
        c.rect((ax + sbx) * mm, (ay + sby) * mm, sbw * mm, sbh * mm, stroke=1, fill=1)

        p = c.beginPath()
        for idx, (px, pz) in enumerate(spec["plate_outline"]):
            if idx == 0:
                p.moveTo((ax + px) * mm, (ay + pz) * mm)
            else:
                p.lineTo((ax + px) * mm, (ay + pz) * mm)
        p.close()
        c.drawPath(p, stroke=1, fill=1)

        bsx, bsy, bsw, bsh = spec["bubble_shelf"]
        c.setFillColor(colors.HexColor("#fef3c7"))
        c.setStrokeColor(colors.HexColor("#d97706"))
        c.rect((ax + bsx) * mm, (ay + bsy) * mm, bsw * mm, bsh * mm, stroke=1, fill=1)

        c.setStrokeColor(colors.HexColor("#0d9488"))
        c.setLineWidth(0.6)
        if spec["id"] == "CENTER":
            for sx in (-75.0, 75.0):
                c.circle((ax + sx) * mm, (ay + spec["pivot_top_z"]) * mm, 3.5 * mm)
                c.circle((ax + sx) * mm, (ay + spec["pivot_bot_z"]) * mm, 5.0 * mm)
        else:
            c.circle(ax * mm, (ay + spec["pivot_top_z"]) * mm, 3.5 * mm)
            c.circle(ax * mm, (ay + spec["pivot_bot_z"]) * mm, 5.0 * mm)
        c.restoreState()

        for hx, hz, hd, sdz, hlabel in spec["holes"]:
            draw_pdf_crosshair(
                c, ax + hx, ay + hz, hd, sdz,
                dashed=("FLUSH" in hlabel), label=hlabel, page_id=spec["id"]
            )

        if spec["id"] == "FRONT":
            c.saveState()
            c.setStrokeColor(colors.HexColor("#0284c7"))
            c.setLineWidth(0.8)
            c.line(16 * mm, (ay + 42) * mm, ax * mm, (ay + 42) * mm)
            c.setFont("Helvetica-Bold", 7.0)
            c.setFillColor(colors.HexColor("#0284c7"))
            c.drawString(16 * mm, (ay + 44.5) * mm, "TV BEZEL SIDE CLEARANCE: X=0 >= 110.0 mm PAST TV EDGE (~85 mm yaw sweep)")
            c.restoreState()
        elif spec["id"] == "CENTER":
            c.saveState()
            c.setStrokeColor(colors.HexColor("#0284c7"))
            c.setLineWidth(0.9)
            c.line(18 * mm, (ay + 75.0) * mm, (PAGE_W_MM - 18) * mm, (ay + 75.0) * mm)
            c.setFont("Helvetica-Bold", 7.0)
            c.setFillColor(colors.HexColor("#0284c7"))
            c.drawString(20 * mm, (ay + 77.2) * mm, "MIN TV BOTTOM BEZEL (+75.0 mm ABOVE Z=0 DATUM | Cabinet top = +63.0 mm -> >=12 mm gap)")
            c.restoreState()
        elif is_rear:
            c.saveState()
            c.setStrokeColor(colors.HexColor("#0284c7"))
            c.setLineWidth(0.8)
            c.line((ax - 75.0) * mm, 38 * mm, (ax - 75.0) * mm, 108 * mm)
            c.setDash(2, 2)
            c.line((ax - 95.0) * mm, 38 * mm, (ax - 95.0) * mm, 108 * mm)
            c.setFont("Helvetica-Bold", 6.5)
            c.setFillColor(colors.HexColor("#0284c7"))
            c.drawString((ax - 73.5) * mm, 52 * mm, "<- 75mm CORNER (+/-15 deg)")
            c.drawString((ax - 93.5) * mm, 60 * mm, "<- 95mm CORNER (+/-30 deg)")
            c.restoreState()

        c.saveState()
        c.setFillColor(colors.HexColor("#1e293b"))
        if not is_rear:
            c.setFont("Helvetica", 6.9)
            for idx, line in enumerate(spec["notes"]):
                c.drawString(12 * mm, (49.0 - idx * 3.8) * mm, line)
            draw_pdf_ruler(c, 15.0, 13.0, 100.0)
        else:
            c.setFont("Helvetica", 6.8)
            y_cursor = 176.0
            for line in spec["notes"]:
                words = line.split(" ")
                cur = ""
                for w in words:
                    if len(cur) + len(w) + 1 > 44:
                        c.drawString(12 * mm, y_cursor * mm, cur)
                        y_cursor -= 3.7
                        cur = "   " + w
                    else:
                        cur = (cur + " " + w) if cur else w
                if cur:
                    c.drawString(12 * mm, y_cursor * mm, cur)
                    y_cursor -= 4.3
            draw_pdf_ruler(c, 12.0, 22.0, 100.0, two_line=True)
        c.restoreState()

        c.showPage()

    c.save()


def generate_svg():
    W, H = 620.0, 279.0
    svg = ET.Element("svg", {
        "xmlns": "http://www.w3.org/2000/svg",
        "width": f"{W}mm",
        "height": f"{H}mm",
        "viewBox": f"0 0 {W} {H}",
    })
    ET.SubElement(svg, "rect", {"x": "0", "y": "0", "width": str(W), "height": str(H), "fill": "#ffffff"})

    def sy(y_up):
        return H - y_up

    panels = [
        (SPECS[0], 100.0, 192.0, "FRONT L/R (NS-B20)"),
        (SPECS[1], 305.0, 185.0, "CENTER (NS-C20 H-RAIL)"),
        (SPECS[2], 515.0, 258.0, "REAR L/R (NS-B20, Ceiling Z=0)"),
    ]

    ET.SubElement(svg, "text", {
        "x": "15", "y": "14", "font-family": "Helvetica, Arial, sans-serif",
        "font-size": "6.5", "font-weight": "bold", "fill": "#0f172a"
    }).text = "YAMAHA NS-P20 v2 — 1:1 MASTER DRILLING TEMPLATE (ALL DIMENSIONS TRUE MILLIMETERS)"

    for spec, ax, ay, ptitle in panels:
        ET.SubElement(svg, "text", {
            "x": str(ax), "y": "26", "text-anchor": "middle",
            "font-family": "Helvetica, Arial, sans-serif", "font-size": "5.2",
            "font-weight": "bold", "fill": "#1e293b"
        }).text = ptitle

        ET.SubElement(svg, "line", {
            "x1": str(ax), "y1": str(sy(ay + (4 if spec["id"] == "REAR" else 20))),
            "x2": str(ax), "y2": str(sy(ay - (245 if spec["id"] == "REAR" else 135))),
            "stroke": "#64748b", "stroke-width": "0.35", "stroke-dasharray": "3,2"
        })
        ET.SubElement(svg, "line", {
            "x1": str(ax - 95), "y1": str(sy(ay)),
            "x2": str(ax + 95), "y2": str(sy(ay)),
            "stroke": "#64748b", "stroke-width": "0.35", "stroke-dasharray": "3,2"
        })

        sbx, sby, sbw, sbh = spec["spine_box"]
        ET.SubElement(svg, "rect", {
            "x": str(ax + sbx), "y": str(sy(ay + sby + sbh)),
            "width": str(sbw), "height": str(sbh),
            "fill": "#f1f5f9", "stroke": "#0f172a", "stroke-width": "0.5"
        })
        pts = " ".join(f"{ax + px:.2f},{sy(ay + pz):.2f}" for px, pz in spec["plate_outline"])
        ET.SubElement(svg, "polygon", {
            "points": pts, "fill": "#f1f5f9", "stroke": "#0f172a", "stroke-width": "0.5"
        })
        bsx, bsy, bsw, bsh = spec["bubble_shelf"]
        ET.SubElement(svg, "rect", {
            "x": str(ax + bsx), "y": str(sy(ay + bsy + bsh)),
            "width": str(bsw), "height": str(bsh),
            "fill": "#fef3c7", "stroke": "#d97706", "stroke-width": "0.4"
        })

        for hx, hz, hd, sdz, hlabel in spec["holes"]:
            cx = ax + hx
            cy = sy(ay + hz)
            is_flush = ("FLUSH" in hlabel)
            col = "#1d4ed8" if is_flush else "#dc2626"
            dash = "2,1.5" if is_flush else ""
            attr_dash = {"stroke-dasharray": dash} if dash else {}
            ET.SubElement(svg, "line", {"x1": str(cx - 7), "y1": str(cy), "x2": str(cx + 7), "y2": str(cy), "stroke": col, "stroke-width": "0.4", **attr_dash})
            ET.SubElement(svg, "line", {"x1": str(cx), "y1": str(cy - 7), "x2": str(cx), "y2": str(cy + 7), "stroke": col, "stroke-width": "0.4", **attr_dash})
            ET.SubElement(svg, "circle", {"cx": str(cx), "cy": str(cy), "r": "5.6", "fill": "none", "stroke": col, "stroke-width": "0.25", **attr_dash})
            if sdz > 0:
                ET.SubElement(svg, "rect", {
                    "x": str(cx - hd / 2), "y": str(cy - hd / 2 - sdz),
                    "width": str(hd), "height": str(hd + 2 * sdz), "rx": str(hd / 2),
                    "fill": "none", "stroke": col, "stroke-width": "0.55", **attr_dash
                })
            else:
                ET.SubElement(svg, "circle", {"cx": str(cx), "cy": str(cy), "r": str(hd / 2), "fill": "none", "stroke": col, "stroke-width": "0.55", **attr_dash})

    rx, ry = 20.0, 260.0
    ET.SubElement(svg, "line", {"x1": str(rx), "y1": str(ry), "x2": str(rx + 100), "y2": str(ry), "stroke": "#000000", "stroke-width": "0.6"})
    for k in range(0, 101, 10):
        th = 4.5 if k % 50 == 0 else 2.5
        ET.SubElement(svg, "line", {"x1": str(rx + k), "y1": str(ry), "x2": str(rx + k), "y2": str(ry - th), "stroke": "#000000", "stroke-width": "0.5"})
        if k in (0, 50, 100):
            ET.SubElement(svg, "text", {"x": str(rx + k), "y": str(ry - 6), "text-anchor": "middle", "font-family": "Helvetica, Arial, sans-serif", "font-size": "3.5", "fill": "#000"}).text = f"{k} mm"
    ET.SubElement(svg, "text", {
        "x": "140", "y": "260", "font-family": "Helvetica, Arial, sans-serif", "font-size": "3.8", "fill": "#0284c7", "font-weight": "bold"
    }).text = "CLEARANCES: Center >= 75 mm below TV (95 mm ideal) | Front >= 110 mm past TV side | Rear >= 75 mm (+-15) / >= 95 mm (+-30) | Studs: 16 in (406.4 mm)"

    ET.ElementTree(svg).write(SVG_PATH, encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    generate_pdf_clean()
    generate_svg()
    print(f"Generated:\n  {PDF_PATH}\n  {SVG_PATH}")
