"""Batch-4 preview helper: render a glb from any azimuth (0 = game camera, behind; 180 = front)."""
import math
import numpy as np
from PIL import Image, ImageDraw
import build_rank2 as B


def render_az(path, size=256, az=0, el=25, sil=False, bg=(214, 219, 226), cy=0.65, scale=None):
    P, C, G, N = B.load_tris(path)
    a = math.radians(az)
    R = np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]])
    P, N = P @ R.T, N @ R.T
    e = math.radians(el)
    f = np.array([0.0, -math.sin(e), math.cos(e)])
    r = np.cross(f, [0, 1, 0]); r /= np.linalg.norm(r)
    u = np.cross(r, f)
    S = 2
    scale = scale or size / 1.75
    X, Y, D = P @ r, P @ u, P @ f
    ctr_y = np.array([0, cy, 0]) @ u
    img = Image.new("RGB", (size * S, size * S), bg)
    dr = ImageDraw.Draw(img)
    L = np.array([-0.4, 0.8, -0.5]); L /= np.linalg.norm(L)
    if az == 180:
        L = np.array([0.4, 0.8, 0.5]); L /= np.linalg.norm(L)
    vis = (N @ f) < 0.02
    for i in np.argsort(-D.mean(axis=1)):
        if not vis[i]:
            continue
        pts = [((size / 2 + X[i, k] * scale) * S, (size * 0.5 - (Y[i, k] - ctr_y) * scale) * S) for k in range(3)]
        if sil:
            col = (15, 15, 20)
        else:
            k = 1.0 if G[i] else 0.5 + 0.5 * max(0.0, float(N[i] @ L))
            c = np.clip(C[i] * k + (40 if G[i] else 0), 0, 255)
            col = tuple(int(x) for x in c)
        dr.polygon(pts, fill=col)
    return img.resize((size, size), Image.LANCZOS)


def line_sheet(paths, out, size=256, views=((180, 15), (90, 15), (0, 30))):
    sh = Image.new("RGB", (size * len(paths), size * len(views)), (236, 238, 242))
    for i, p in enumerate(paths):
        for j, (az, el) in enumerate(views):
            sh.paste(render_az(p, size, az, el), (i * size, j * size))
    sh.save(out)
