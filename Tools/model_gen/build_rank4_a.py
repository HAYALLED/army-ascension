"""Export + verify batch A of asset brief #11: 12 summoner unit models (Engineer, Druid, Necromancer x 4 ranks).

    python3 build_rank4_a.py <out_dir>

Writes  <out_dir>/Assets/Units/<line>_<rank>.glb (+ _palette.png)
        <out_dir>/ContactSheets/unit_<line>.png, summoners_silhouettes.png, summoners_64px.png
        <out_dir>/VALIDATION_REPORT_11A.txt
Every written .glb is re-opened with the independent parser in build_rank2.py; builders are not trusted."""
import os
import sys
import warnings

warnings.filterwarnings("ignore")
import numpy as np
from PIL import Image, ImageDraw

import build_rank2 as B
import preview4 as PV
import units_rank4 as UR

RANKS = B.RANKS
LINES = ("engineer", "druid", "necromancer")
LIMIT = {"common": 600, "rare": 750, "super_rare": 900, "legend": 1100}


def main(out):
    unit_dir, sheet_dir = f"{out}/Assets/Units", f"{out}/ContactSheets"
    for d in (unit_dir, sheet_dir):
        os.makedirs(d, exist_ok=True)
    lines, ok = [], True
    lines.append("BATCH A - SUMMONER UNITS (height 1.30 +-0.01; width <= 0.9; depth <= 1.5; tris common 600 / rare 750 / super_rare 900 / legend 1100; "
                 "<= 2 materials; palette <= 256x256; Muzzle in front; glow <= 25 %)")
    for fn in UR.RANK4_UNITS:
        m = fn()
        m.optimize = True
        path = f"{unit_dir}/{m.name}.glb"
        m.write_glb(path, as_unit=True)
        js, binc = B.read_glb(path)
        raw, _ = B.palette_image(js, binc)
        open(f"{unit_dir}/{m.name}_palette.png", "wb").write(raw)
        st, prob = B.validate(path, "unit")
        w, h, d = st["size"]
        if w > 0.9:
            prob.append(f"width {w}>0.9")
        if d > 1.5:
            prob.append(f"depth {d}>1.5")
        ok &= not prob
        lines.append(f"  {m.name:26s} tris={st['tris']:4d}/{LIMIT[B.rank_of(m.name)]:4d} size={st['size']} glow={st['glow%']:4.1f}% "
                     f"colors={st['colors']:3d} muzzle={st.get('muzzle')} {'OK' if not prob else 'PROBLEMS: ' + ', '.join(prob)}")

    F, FS = B.font(15), B.font(12)
    lines += ["", "SILHOUETTE TEST (overlap of flat-black masks from the game camera; < 0.93 = clearly different)"]
    W = 256
    sil_all = Image.new("RGB", (W * 4, (W + 24) * 3), (236, 238, 242))
    thumb_all = Image.new("RGB", (64 * 4 + 40, 64 * 3 + 40), (236, 238, 242))
    for li, line in enumerate(LINES):
        sheet = Image.new("RGB", (W * 4, 24 + W * 3 + 60), (236, 238, 242))
        dr = ImageDraw.Draw(sheet)
        masks = []
        for i, rank in enumerate(RANKS):
            p = f"{unit_dir}/{line}_{rank}.glb"
            dr.text((i * W + 8, 4), f"{line} / {rank}", fill=(20, 20, 30), font=F)
            sheet.paste(B.render(p, W), (i * W, 24))                               # game camera, colour
            sheet.paste(PV.render_az(p, W, 180, 15), (i * W, 24 + W))              # front view, colour
            sheet.paste(B.render(p, W, sil=True), (i * W, 24 + 2 * W))             # game camera, silhouette
            sheet.paste(B.render(p, 64), (i * W + 96, 24 + 3 * W - 2))             # 64 px thumb
            masks.append(B.sil_mask(p))
            sil_all.paste(B.render(p, W, sil=True), (i * W, li * (W + 24) + 24))
            ImageDraw.Draw(sil_all).text((i * W + 6, li * (W + 24) + 4), f"{line}_{rank}", fill=(20, 20, 30), font=FS)
            thumb_all.paste(B.render(p, 64), (10 + i * 74, 10 + li * 74))
        res = [(masks[i] & masks[i + 1]).sum() / max(1, (masks[i] | masks[i + 1]).sum()) for i in range(3)]
        allpairs = [(masks[i] & masks[j]).sum() / max(1, (masks[i] | masks[j]).sum()) for i in range(4) for j in range(i + 1, 4)]
        good = max(allpairs) < 0.93
        ok &= good
        dr.text((8, 24 + 3 * W + 2), "silhouette overlap: " + " | ".join(f"{RANKS[i]}->{RANKS[i + 1]} {r:.2f}" for i, r in enumerate(res)),
                fill=(20, 20, 30), font=FS)
        sheet.save(f"{sheet_dir}/unit_{line}.png")
        lines.append(f"  {line:12s} " + " | ".join(f"{RANKS[i]}->{RANKS[i + 1]} {r:.2f}" for i, r in enumerate(res)) +
                     f"  max over all 6 pairs {max(allpairs):.2f} {'OK' if good else 'TOO SIMILAR'}")
    sil_all.save(f"{sheet_dir}/summoners_silhouettes.png")
    thumb_all.save(f"{sheet_dir}/summoners_64px.png")
    lines += ["", "ALL OK" if ok else "SOME PROBLEMS"]
    open(f"{out}/VALIDATION_REPORT_11A.txt", "w").write("\n".join(lines) + "\n")
    print("\n".join(lines))
    return ok


if __name__ == "__main__":
    main(sys.argv[1])
