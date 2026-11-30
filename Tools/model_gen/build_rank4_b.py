"""Export + verify batch B of asset brief #11: 32 summon models.

    python3 build_rank4_b.py <out_dir>

Writes  <out_dir>/Assets/Units/Summons/<kind>_<rank>.glb (+ _palette.png), ContactSheets/summon_<kind>.png,
        summons_silhouettes.png, summons_64px.png, VALIDATION_REPORT_11B.txt
Every written .glb is re-opened with the independent parser of build_rank2.py; builders are not trusted."""
import os
import sys
import warnings

warnings.filterwarnings("ignore")
import numpy as np
from PIL import Image, ImageDraw

import build_rank2 as B
import preview4 as PV
import summons_rank4 as SR

RANKS = B.RANKS
# kind: (height, max width, max depth, tri limits common/rare/super_rare/legend)
SPEC = {
    "turret": (0.95, 0.9, 1.2, (500, 650, 800, 950)),
    "tree_golem": (2.20, 1.6, 1.4, (650, 850, 1050, 1250)),
    "bush_golem": (0.90, 1.0, 1.0, (500, 650, 800, 950)),
    "flower_golem": (1.30, 0.8, 0.8, (500, 650, 800, 950)),
    "skeleton": (1.10, 0.8, 1.3, (500, 650, 800, 950)),
    "skeleton_ranger": (1.10, 0.8, 1.3, (500, 650, 800, 950)),
    "skeleton_armored": (1.10, 0.8, 1.3, (500, 650, 800, 950)),
    "skeleton_dual": (1.10, 0.8, 1.3, (500, 650, 800, 950)),
}


def check(path, kind, rank):
    H, W, D, lim = SPEC[kind]
    prob = []
    js, binc = B.read_glb(path)
    if len(js["meshes"]) != 1:
        prob.append("meshes != 1")
    if len(js["materials"]) > 2:
        prob.append("materials > 2")
    raw, img = B.palette_image(js, binc)
    if img.size[0] > 256 or img.size[1] > 256:
        prob.append("palette > 256")
    pos_all, tris = [], 0
    for prim in js["meshes"][0]["primitives"]:
        pos_all.append(B.accessor(js, binc, prim["attributes"]["POSITION"]))
        tris += js["accessors"][prim["indices"]]["count"] // 3
    P = np.vstack(pos_all)
    lo, hi = P.min(axis=0), P.max(axis=0)
    ext = hi - lo
    if abs(lo[1]) > 1e-4:
        prob.append(f"bottom y={lo[1]:.4f}")
    if abs(ext[1] - H) > 0.01:
        prob.append(f"height {ext[1]:.3f}")
    if ext[0] > W:
        prob.append(f"width {ext[0]:.2f}>{W}")
    if ext[2] > D:
        prob.append(f"depth {ext[2]:.2f}>{D}")
    L = lim[RANKS.index(rank)]
    if tris > L:
        prob.append(f"tris {tris}>{L}")
    names = [n["name"] for n in js["nodes"]]
    mz = None
    if "Muzzle" not in names:
        prob.append("no Muzzle")
    else:
        mz = js["nodes"][names.index("Muzzle")]["translation"]
    for n in js["nodes"]:
        if any(k in n for k in ("rotation", "scale", "matrix")) or "camera" in n:
            prob.append("non-applied transform / camera")
    Pt, C, G, N = B.load_tris(path)
    area = 0.5 * np.linalg.norm(np.cross(Pt[:, 1] - Pt[:, 0], Pt[:, 2] - Pt[:, 0]), axis=1)
    glow = 100 * float(area[G].sum() / area.sum())
    if glow > 25:
        prob.append(f"glow {glow:.1f}%>25")
    if np.einsum("ij,ij->i", Pt[:, 0], np.cross(Pt[:, 1], Pt[:, 2])).sum() < 0:
        prob.append("winding looks inverted")
    if kind.startswith("skeleton"):  # every skeleton has green eyes at every rank
        cols = set(map(tuple, np.round(C[G]).astype(int)))
        if (124, 255, 107) not in cols:
            prob.append("no green eye glow")
    st = dict(tris=tris, limit=L, size=tuple(round(float(x), 2) for x in ext), glow=round(glow, 1), muzzle=None if mz is None else tuple(round(x, 2) for x in mz))
    return st, prob


def main(out, only=None):
    unit_dir, sheet_dir = f"{out}/Assets/Units/Summons", f"{out}/ContactSheets"
    for d in (unit_dir, sheet_dir):
        os.makedirs(d, exist_ok=True)
    lines, ok = ["BATCH B - SUMMONS (height exact +-0.01, width/depth/tris per kind, <= 2 materials, palette <= 256, Muzzle, glow <= 25 %, skeleton eyes glow green)"], True
    F, FS = B.font(14), B.font(11)
    W = 220
    kinds = [k for k in SR.SUMMONS if (only is None or k in only)]
    sil_all = Image.new("RGB", (W * 4, (W + 18) * len(kinds)), (236, 238, 242))
    thumb = Image.new("RGB", (4 * 74 + 10, len(kinds) * 74 + 10), (236, 238, 242))
    lines_sil = []
    for ki, kind in enumerate(kinds):
        H = SPEC[kind][0]
        masks = []
        sheet = Image.new("RGB", (W * 4, 20 + W * 3 + 20), (236, 238, 242))
        dr = ImageDraw.Draw(sheet)
        for i, (rank, fn) in enumerate(zip(RANKS, SR.SUMMONS[kind])):
            m = fn()
            m.optimize = True
            path = f"{unit_dir}/{m.name}.glb"
            m.write_glb(path, as_unit=True)
            js, binc = B.read_glb(path)
            open(f"{unit_dir}/{m.name}_palette.png", "wb").write(B.palette_image(js, binc)[0])
            st, prob = check(path, kind, rank)
            ok &= not prob
            lines.append(f"  {m.name:28s} tris={st['tris']:4d}/{st['limit']:4d} size={st['size']} glow={st['glow']:4.1f}% muzzle={st['muzzle']} "
                         f"{'OK' if not prob else 'PROBLEMS: ' + ', '.join(prob)}")
            sc = W / (H * 1.5) if kind != "tree_golem" else W / (H * 1.2)
            cy = H * 0.5
            dr.text((i * W + 6, 3), f"{kind} / {rank}", fill=(20, 20, 30), font=F)
            sheet.paste(B.render(path, W, scale=sc, cy=cy), (i * W, 20))
            sheet.paste(PV.render_az(path, W, 180, 15, scale=sc, cy=cy), (i * W, 20 + W))
            sheet.paste(B.render(path, W, sil=True, scale=sc, cy=cy), (i * W, 20 + 2 * W))
            sil_all.paste(B.render(path, W, sil=True, scale=sc, cy=cy), (i * W, ki * (W + 18) + 18))
            ImageDraw.Draw(sil_all).text((i * W + 4, ki * (W + 18) + 2), f"{m.name}", fill=(20, 20, 30), font=FS)
            thumb.paste(B.render(path, 64, scale=64 / (H * 1.5) if kind != "tree_golem" else 64 / (H * 1.2), cy=cy), (10 + i * 74, 10 + ki * 74))
            masks.append(np.array(B.render(path, 128, sil=True, scale=128 / (H * 1.5) if kind != "tree_golem" else 128 / (H * 1.2), cy=cy).convert("L")) < 60)
        pairs = [(masks[i] & masks[j]).sum() / max(1, (masks[i] | masks[j]).sum()) for i in range(4) for j in range(i + 1, 4)]
        good = max(pairs) < 0.93
        ok &= good
        lines_sil.append(f"  {kind:18s} max overlap over all 6 rank pairs {max(pairs):.2f} {'OK' if good else 'TOO SIMILAR'}")
        sheet.save(f"{sheet_dir}/summon_{kind}.png")
    sil_all.save(f"{sheet_dir}/summons_silhouettes.png")
    thumb.save(f"{sheet_dir}/summons_64px.png")
    lines += ["", "SILHOUETTE TEST (flat-black masks from the game camera; < 0.93 = clearly different)"] + lines_sil
    lines += ["", "ALL OK" if ok else "SOME PROBLEMS"]
    open(f"{out}/VALIDATION_REPORT_11B.txt", "w").write("\n".join(lines) + "\n")
    print("\n".join(lines))
    return ok


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:] or None)
