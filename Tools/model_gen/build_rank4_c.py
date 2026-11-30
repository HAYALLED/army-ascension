"""Export + verify batch C of asset brief #11: 15 undead skeleton soldiers (one per unit line).

    python3 build_rank4_c.py <out_dir>

Writes  <out_dir>/Assets/Units/Undead/undead_<line>.glb (+ _palette.png)
        <out_dir>/ContactSheets/undead_vs_source.png, undead_64px.png
        <out_dir>/VALIDATION_REPORT_11C.txt
Every written .glb is re-opened with the independent parser in build_rank2.py; builders are not trusted.
The Common-rank source models are read from <repo>/Assets/Units to compare silhouette and Muzzle."""
import os
import shutil
import sys
import tempfile
import warnings

warnings.filterwarnings("ignore")
import numpy as np
from PIL import Image, ImageDraw

import build_rank2 as B
import preview4 as PV
import undead_rank4 as U

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))


def muzzle_of(path):
    js, _ = B.read_glb(path)
    names = [n["name"] for n in js["nodes"]]
    return np.array(js["nodes"][names.index("Muzzle")]["translation"]) if "Muzzle" in names else None


def main(out):
    und_dir, sheet_dir = f"{out}/Assets/Units/Undead", f"{out}/ContactSheets"
    for d in (und_dir, sheet_dir):
        os.makedirs(d, exist_ok=True)
    tmp = tempfile.mkdtemp()
    lines, ok = [], True
    lines.append("BATCH C - UNDEAD SKELETON SOLDIERS (height 1.30 +-0.01; tris <= 600; <= 2 materials; palette <= 256x256; Muzzle in front, "
                 "same place as the Common source model; glow only on the eyes; silhouette overlap with the source >= 0.80)")
    rows = []
    for line, (_, src_stem) in U.LINES.items():
        m = U.build(line)
        path = f"{und_dir}/{m.name}.glb"
        m.write_glb(path, as_unit=True)
        js, binc = B.read_glb(path)
        raw, _ = B.palette_image(js, binc)
        open(f"{und_dir}/{m.name}_palette.png", "wb").write(raw)
        probe = f"{tmp}/{m.name}_common.glb"  # validate() takes the tri limit from the rank suffix: Common = 600
        shutil.copy(path, probe)
        st, prob = B.validate(probe, "unit")
        src = f"{REPO}/Assets/Units/{src_stem}.glb"
        mz, sz = muzzle_of(path), muzzle_of(src)
        if sz is None or np.abs(mz - sz).max() > 0.03:
            prob.append(f"Muzzle {np.round(mz, 3).tolist()} differs from source {None if sz is None else np.round(sz, 3).tolist()}")
        a, b = B.sil_mask(path), B.sil_mask(src)
        iou = float((a & b).sum() / max(1, (a | b).sum()))
        if iou < 0.80:
            prob.append(f"silhouette overlap with source {iou:.2f}")
        Pt, C, G, N = B.load_tris(path)
        green = G & (C[:, 1] > 200) & (C[:, 0] < 160)
        if not green.any():
            prob.append("no green glowing eyes")
        if (G & ~green).any():
            prob.append("glow on something other than the eyes")
        ok &= not prob
        lines.append(f"  {m.name:24s} tris={st['tris']:3d}/600 size={st['size']} glow={st['glow%']:4.1f}% colors={st['colors']:3d} "
                     f"muzzle={st.get('muzzle')} src-overlap={iou:.2f} detail={m.level} {'OK' if not prob else 'PROBLEMS: ' + ', '.join(prob)}")
        rows.append((line, src, path))

    F, FS = B.font(15), B.font(12)
    W, COLS = 192, 3
    cell_w, cell_h = W * 4, W + 24
    nrows = (len(rows) + COLS - 1) // COLS
    sheet = Image.new("RGB", (cell_w * COLS, cell_h * nrows), (236, 238, 242))
    dr = ImageDraw.Draw(sheet)
    thumbs = Image.new("RGB", (10 + 5 * 116, 10 + 3 * 150), (236, 238, 242))
    for i, (line, src, path) in enumerate(rows):
        x0, y0 = (i % COLS) * cell_w, (i // COLS) * cell_h
        dr.text((x0 + 6, y0 + 4), f"undead_{line}   (source: {os.path.basename(src)})", fill=(20, 20, 30), font=FS)
        sheet.paste(PV.render_az(src, W, 180, 15), (x0, y0 + 24))               # source, front
        sheet.paste(PV.render_az(path, W, 180, 15), (x0 + W, y0 + 24))          # undead, front
        sheet.paste(PV.render_az(path, W, 40, 20), (x0 + 2 * W, y0 + 24))       # undead, 3/4
        sheet.paste(B.render(path, W), (x0 + 3 * W, y0 + 24))                   # undead, game camera
        tx, ty = 10 + (i % 5) * 116, 10 + (i // 5) * 150
        thumbs.paste(B.render(src, 64), (tx, ty))
        thumbs.paste(B.render(path, 64), (tx, ty + 70))
    sheet.save(f"{sheet_dir}/undead_vs_source.png")
    thumbs.save(f"{sheet_dir}/undead_64px.png")
    lines += ["", "ALL OK" if ok else "SOME PROBLEMS"]
    open(f"{out}/VALIDATION_REPORT_11C.txt", "w").write("\n".join(lines) + "\n")
    print("\n".join(lines))
    shutil.rmtree(tmp, ignore_errors=True)
    return ok


if __name__ == "__main__":
    main(sys.argv[1])
