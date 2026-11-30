"""Rank ladder #4, batch B: 32 summon models (Turret, Tree / Bush / Flower Golem, 4 skeleton kinds) x 4 ranks.
Front = +Z, right hand = -X, feet / base at y=0. Colors "G:#RRGGBB" = rank glow (emissive primitive).
New file only: nothing in the older generators is touched."""
import math
from glbkit import Model, shade
from units import DARK, EYE
from units_rank import PUR, GPUR, BLU, GBLU, GOLD
from units_rank2 import IVORY, GWARM
from units_rank4 import (TEAL, BRASS, DSTEEL, BARK, LEAF, WOOD_L, MOSS, BONE, VOID, STEEL, STEEL_D, WOOD, GOLD_D, SOCK,
                         cog, leaf, skull, twig)

AMBER, BARK_D, LEAF_D, POD = "#E8B923", "#4E3520", "#3E7A2A", "#B8D43A"
ORANGE, CENTER = "#F28A3A", "#6B4A2B"
JOINT, GEYE = "#3A3A44", "G:#7CFF6B"
RUST, CLOTH, CLOTH_D = "#7C8794", "#4A4D58", "#33353E"
HOOD_G, FLAME = "#3E5A3A", "#E8832A"
LENS = "#F6E7C8"


# ================================================================================== TURRET
def turret_base(m, leg_r=0.32, leg_w=0.07, head_w=0.3, barrel_len=0.6, barrel_w=0.065, body=TEAL, leg_col=DSTEEL,
                barrel=DSTEEL, head_h=0.2, head_z=0.0):
    """Tripod + body block + rotating head with ONE long barrel. Returns (barrel tip z, head centre y)."""
    for k in range(3):  # three-legged tripod
        a = math.radians(90 + 120 * k)
        x, z = math.cos(a) * leg_r, math.sin(a) * leg_r
        m.limb((x, 0.0, z), (x * 0.18, 0.34, z * 0.18), leg_w, leg_col)
        m.box((x, 0.015, z), (leg_w * 1.5, 0.03, leg_w * 1.5), shade(leg_col, 0.8))  # foot pad
    m.box((0, 0.4, 0), (0.3, 0.14, 0.3), shade(body, 0.8), bevel=0.02)  # base block
    m.box((0, 0.58, 0), (head_w, 0.22, 0.3), body, bevel=0.025)  # body
    hy = 0.78
    m.box((0, hy, head_z), (head_w + 0.02, head_h, 0.36), body, bevel=0.025)  # rotating head
    zb = 0.18 + head_z
    m.box((0, hy, zb + barrel_len / 2), (barrel_w, barrel_w, barrel_len), barrel)  # ONE long barrel
    m.box((0.0, hy, zb + barrel_len + 0.02), (barrel_w * 1.4, barrel_w * 1.4, 0.05), shade(barrel, 0.7))
    return zb + barrel_len + 0.05, hy


def turret_common():
    m = Model("turret_common")
    zt, hy = turret_base(m, barrel_w=0.05)
    m.box((0.0, 0.58, 0.155), (0.3, 0.025, 0.012), "#8A6A3C")  # patched seam
    m.box((0.1, 0.8, 0.18), (0.08, 0.2, 0.012), "#8A6A3C")
    m.box((0, hy, 0.19), (0.12, 0.09, 0.03), LENS)  # one flat lens
    m.box((0.19, 0.55, -0.02), (0.1, 0.13, 0.17), BRASS, bevel=0.01)  # ammo box
    m.set_muzzle((0, hy, zt))
    m.fit(height=0.95)
    return m


def turret_rare():
    m = Model("turret_rare")
    zt, hy = turret_base(m, leg_r=0.34, leg_w=0.08, head_w=0.32, barrel_len=0.66, barrel_w=0.085, body=TEAL)
    m.box((0, hy + 0.115, 0.0), (0.38, 0.05, 0.4), STEEL)  # armor plates around head
    m.box((0, hy + 0.14, 0.0), (0.38, 0.015, 0.4), PUR)
    for sx in (-1, 1):
        m.box((sx * 0.19, hy, 0.0), (0.04, 0.2, 0.38), STEEL)
        m.box((sx * 0.215, hy, 0.0), (0.012, 0.2, 0.38), PUR)
    m.box((0, 0.58, 0.16), (0.32, 0.16, 0.03), STEEL)
    m.box((0, 0.665, 0.165), (0.32, 0.02, 0.036), PUR)
    zr = 0.18 + 0.66 - 0.02
    m.box((0, hy, zr), (0.13, 0.13, 0.03), "G:#B66BFF")  # muzzle ring glow
    m.box((0, hy, 0.2), (0.14, 0.1, 0.03), LENS)
    m.box((0.22, 0.55, -0.02), (0.12, 0.16, 0.22), BRASS, bevel=0.01)  # side ammo belt box
    m.box((0.22, 0.55, -0.02), (0.125, 0.025, 0.225), PUR)
    for sx in (-1, 1):  # two small glow lights
        m.box((sx * 0.1, hy + 0.17, -0.1), (0.05, 0.05, 0.05), "G:#B66BFF")
    m.set_muzzle((0, hy, zt))
    m.fit(height=0.95)
    return m


def turret_super_rare():
    m = Model("turret_super_rare")
    zt, hy = turret_base(m, leg_r=0.4, leg_w=0.09, head_w=0.34, barrel_len=0.72, barrel_w=0.09, body=DSTEEL, leg_col=STEEL_D,
                         barrel=STEEL_D)
    for sx in (-1, 1):  # reinforced tripod braces
        m.limb((sx * 0.3, 0.1, -0.1), (sx * 0.1, 0.38, 0.0), 0.04, STEEL_D)
    m.box((0, 0.4, 0), (0.34, 0.16, 0.32), TEAL, bevel=0.02)
    m.box((0, 0.485, 0), (0.36, 0.02, 0.34), BLU)
    m.box((0, 0.58, 0.16), (0.34, 0.2, 0.03), BLU)  # blue trim on body
    m.box((0, hy, 0.215), (0.36, 0.24, 0.05), DSTEEL, bevel=0.02)  # front shield plate on the head
    m.box((0, hy + 0.13, 0.215), (0.37, 0.02, 0.055), BLU)
    m.cyl((0, hy + 0.19, 0.04), 0.05, 0.3, DSTEEL, sides=8, rot=(90, 0, 0))  # scope on top
    m.box((0, hy + 0.19, 0.2), (0.075, 0.075, 0.03), "G:#56A0FF")  # glowing blue lens
    m.limb((0.14, hy + 0.1, -0.12), (0.16, hy + 0.3, -0.14), 0.025, STEEL)  # antenna dish
    m.cyl((0.16, hy + 0.32, -0.13), 0.07, 0.02, STEEL, sides=8, rot=(80, 0, 0))
    m.box((0.16, hy + 0.32, -0.115), (0.03, 0.03, 0.03), "G:#56A0FF")
    m.box((0, hy, 0.21), (0.12, 0.09, 0.02), LENS)
    m.box((0.23, 0.55, -0.02), (0.12, 0.17, 0.22), BRASS, bevel=0.01)
    m.set_muzzle((0, hy, zt))
    m.fit(height=0.95)
    return m


def turret_legend():
    m = Model("turret_legend")
    zt, hy = turret_base(m, leg_r=0.42, leg_w=0.1, head_w=0.36, barrel_len=0.7, barrel_w=0.09, body=IVORY, leg_col=BRASS,
                         barrel=GOLD)
    for k in range(3):  # gold-edged tripod feet
        a = math.radians(90 + 120 * k)
        m.box((math.cos(a) * 0.42, 0.04, math.sin(a) * 0.42), (0.12, 0.02, 0.12), GOLD)
    for sx in (-1, 1):
        m.limb((sx * 0.3, 0.1, -0.1), (sx * 0.1, 0.38, 0.0), 0.045, GOLD)
    m.box((0, 0.4, 0), (0.34, 0.16, 0.32), BRASS, bevel=0.02)
    m.box((0, 0.485, 0), (0.36, 0.02, 0.34), GOLD)
    m.box((0, 0.58, 0.16), (0.36, 0.2, 0.03), BRASS)
    m.box((0, 0.69, 0.162), (0.38, 0.025, 0.036), GOLD)
    m.box((0, hy, 0.0), (0.42, 0.06, 0.42), GOLD)  # gold ring around the head
    for k, z in enumerate((0.3, 0.46, 0.62)):  # gold-banded barrel
        m.box((0, hy, 0.18 + z), (0.115, 0.115, 0.03), BRASS)
    m.box((0, hy, zt + 0.02), (0.15, 0.1, 0.06), GOLD_D)  # muzzle brake
    m.box((0, hy, zt + 0.02), (0.16, 0.02, 0.07), BRASS)
    m.box((0, hy, 0.215), (0.14, 0.11, 0.03), "G:#FFF3DC")  # glowing core eye
    m.cyl((0, hy + 0.19, 0.04), 0.055, 0.3, BRASS, sides=8, rot=(90, 0, 0))
    m.box((0, hy + 0.19, 0.2), (0.085, 0.085, 0.03), "G:#FFF3DC")  # warm scope lens
    m.box((0.24, 0.55, -0.02), (0.12, 0.17, 0.22), GOLD, bevel=0.01)
    m.set_muzzle((0, hy, zt + 0.06))
    m.fit(height=0.95)
    return m


# =============================================================================== TREE GOLEM
def tree_base(m, w=1.0, fist=0.3, eye="#E8B923", arm_w=0.3, arm_x=0.5):
    """Huge wide log giant. Returns right-fist centre."""
    for sx in (-1, 1):
        m.box((sx * 0.3 * w, 0.12, 0.06), (0.42 * w, 0.24, 0.54), shade(BARK, 0.8), bevel=0.03)  # root feet
        m.box((sx * 0.3 * w, 0.5, 0.0), (0.36 * w, 0.5, 0.38), BARK, bevel=0.03)
    m.box((0, 1.15, 0), (0.95 * w, 0.85, 0.62), BARK, bevel=0.05)
    m.box((0, 1.25, 0.31), (0.6 * w, 0.4, 0.04), MOSS)  # mossy bark chest
    for sx in (-1, 1):
        m.box((sx * 0.4 * w, 1.0, 0.31), (0.14, 0.2, 0.03), MOSS)
    m.box((0, 1.82, 0.04), (0.62 * w, 0.52, 0.52), BARK, bevel=0.05)  # big square head
    ez = 0.04 + 0.26 + 0.005
    for sx in (-1, 1):
        m.box((sx * 0.14, 1.86, ez), (0.12, 0.08, 0.02), eye)  # flat amber eyes
        m.box((sx * 0.14, 1.94, ez), (0.17, 0.045, 0.025), BARK_D, rot=(0, 0, -sx * 14))  # stern brow
    m.box((0, 1.7, ez), (0.2, 0.04, 0.02), BARK_D)
    for sx in (-1, 1):  # thick log arms ending in root-knot fists
        m.limb((sx * arm_x * w, 1.45, 0), (sx * (arm_x + 0.07) * w, 0.78, 0.3), arm_w, BARK, d=arm_w)
        m.box((sx * (arm_x + 0.07) * w, 0.72, 0.32), (fist, fist, fist), BARK_D, bevel=0.04)
        m.box((sx * (arm_x + 0.07) * w, 0.72, 0.32 + fist / 2 + 0.01), (fist * 0.5, fist * 0.5, 0.03), BARK)
    return (-(arm_x + 0.07) * w, 0.72, 0.32 + fist / 2 + 0.06)


def tree_golem_common():
    m = Model("tree_golem_common")
    mz = tree_base(m, w=0.86, fist=0.28, arm_w=0.28)
    for x, y, z in ((-0.3, 1.5, 0.28), (0.25, 1.55, 0.3), (0.0, 0.9, 0.31)):  # a few moss tufts
        m.box((x, y, z), (0.16, 0.1, 0.05), MOSS)
    for k in range(3):  # three small leaf blocks on the head
        leaf(m, (-0.14 + k * 0.14, 2.14, 0.04), 0.14, LEAF, rot=(0, 0, (k - 1) * 28))
    m.set_muzzle(mz)
    m.fit(height=2.2)
    return m


def tree_golem_rare():
    m = Model("tree_golem_rare")
    mz = tree_base(m, w=0.97, fist=0.3, arm_w=0.3)
    for sx in (-1, 1):  # bark plates on the shoulders + purple trim
        m.box((sx * 0.55, 1.6, 0.0), (0.34, 0.12, 0.46), shade(BARK, 0.7), bevel=0.02)
        m.box((sx * 0.55, 1.67, 0.0), (0.34, 0.025, 0.46), PUR)
        m.box((sx * 0.57, 1.69, 0.08), (0.04, 0.09, 0.04), IVORY)  # mushrooms
        m.box((sx * 0.57, 1.76, 0.08), (0.12, 0.05, 0.12), "#C8453B")
        m.box((sx * 0.47, 1.69, -0.1), (0.04, 0.07, 0.04), IVORY)
        m.box((sx * 0.47, 1.745, -0.1), (0.1, 0.045, 0.1), "#C8453B")
    m.box((0, 1.05, 0.33), (0.64, 0.4, 0.05), shade(BARK, 0.7), bevel=0.02)  # chest plate
    m.box((0, 1.26, 0.335), (0.64, 0.03, 0.06), PUR)
    m.box((0, 0.84, 0.335), (0.64, 0.03, 0.06), PUR)
    m.box((0, 1.05, 0.37), (0.14, 0.14, 0.04), "G:#B66BFF", rot=(0, 0, 45))  # glowing knot
    for x in (-0.3, 0.0, 0.3):  # hanging vines
        m.box((x, 1.25, 0.35), (0.045, 0.45, 0.03), MOSS)
    for k in range(3):
        leaf(m, (-0.14 + k * 0.14, 2.14, 0.04), 0.14, LEAF, rot=(0, 0, (k - 1) * 28))
    m.set_muzzle(mz)
    m.fit(height=2.2)
    return m


def tree_golem_super_rare():
    m = Model("tree_golem_super_rare")
    mz = tree_base(m, w=1.2, fist=0.36, arm_w=0.36, arm_x=0.5)
    for sx in (-1, 1):
        m.ball((sx * 0.55, 1.62, 0.0), 0.22, MOSS, seg=8, rings=3, scale=(1.0, 0.65, 1.0))  # mossy shoulder mounds
        m.box((sx * 0.55, 1.5, 0.0), (0.4, 0.05, 0.5), BLU)  # blue trim on plates
        twig(m, (sx * 0.16, 2.07, 0.0), (sx * 0.28, 2.34, 0.0), BARK, w=0.07)  # branch antlers
        twig(m, (sx * 0.27, 2.25, 0.0), (sx * 0.46, 2.34, 0.0), BARK, w=0.05)
        twig(m, (sx * 0.28, 2.34, 0.0), (sx * 0.22, 2.5, 0.0), BARK, w=0.05)
        leaf(m, (sx * 0.47, 2.4, 0.0), 0.16, LEAF, rot=(0, 0, sx * 30))
        leaf(m, (sx * 0.22, 2.58, 0.0), 0.16, LEAF, rot=(0, 0, -sx * 20))
    m.box((0, 1.1, 0.33), (0.7, 0.5, 0.05), shade(BARK, 0.75), bevel=0.02)
    m.box((0, 1.36, 0.335), (0.7, 0.03, 0.06), BLU)
    for sx in (-1, 0, 1):  # three glowing blue sap veins
        m.box((sx * 0.22, 1.1, 0.37), (0.05, 0.4, 0.03), "G:#56A0FF")
    for sx in (-1, 1):
        m.box((sx * 0.55, 1.1, 0.2), (0.04, 0.34, 0.03), "G:#56A0FF")
    m.set_muzzle(mz)
    m.fit(height=2.2)
    return m


def tree_golem_legend():
    m = Model("tree_golem_legend")
    mz = tree_base(m, w=1.44, fist=0.4, arm_w=0.4, arm_x=0.5)
    for sx in (-1, 1):  # gold bark-armor bands on the arms
        m.box((sx * 0.55, 1.2, 0.07), (0.4, 0.06, 0.4), GOLD)
        m.box((sx * 0.58, 0.95, 0.15), (0.38, 0.05, 0.38), GOLD)
        m.ball((sx * 0.55, 1.62, 0.0), 0.2, GOLD, seg=8, rings=3, scale=(1.0, 0.6, 1.0))
    m.box((0, 1.05, 0.33), (0.74, 0.5, 0.05), GOLD, bevel=0.02)  # gold chest armor
    m.box((0, 1.05, 0.355), (0.62, 0.4, 0.03), BARK)
    m.ball((0, 1.08, 0.4), 0.17, "G:#FFF3DC", seg=8, rings=3)  # big glowing heart
    m.box((0, 1.08, 0.38), (0.4, 0.07, 0.04), GOLD)  # ring around the heart
    m.box((0, 1.08, 0.38), (0.07, 0.4, 0.04), GOLD)
    m.box((0, 1.4, 0.34), (0.74, 0.05, 0.06), GOLD)
    for k, x in enumerate((-0.28, -0.14, 0.0, 0.14, 0.28)):  # tall crown of golden-leaf branches
        top = 2.55 + (0.2 if k == 2 else 0.1 if k in (1, 3) else 0.0)
        twig(m, (x * 0.8, 2.07, 0.0), (x * 1.5, top, 0.0), BARK, w=0.07)
        leaf(m, (x * 1.5, top + 0.08, 0.0), 0.2, GOLD, rot=(0, 0, -x * 70))
    m.box((0, 2.12, 0.04), (0.64, 0.06, 0.54), GOLD)
    for k in range(5):  # cape of golden leaf blocks
        leaf(m, (-0.4 + k * 0.2, 1.3 - 0.1 * (k % 2), -0.36), 0.36, GOLD if k % 2 else LEAF, rot=(0, 0, 0))
    m.box((0, 1.2, -0.33), (0.9, 0.7, 0.04), shade(BARK, 0.8))
    m.set_muzzle(mz)
    m.fit(height=2.2)
    return m


# =============================================================================== BUSH GOLEM
def bush_base(m, r=0.34, pods=3, pod_glow=0, pod_col=POD, glow_col="#B8D43A", sc=1.0):
    """Round bushy ball of stacked leaf cubes on two tiny root legs, angry little eyes + grin."""
    for sx in (-1, 1):
        m.box((sx * 0.13, 0.07, 0.02), (0.14, 0.14, 0.2), BARK)
    m.ball((0, 0.45, 0), r, LEAF, seg=8, rings=3, scale=(1.0, 0.9, 1.0))
    for k, (x, y, z) in enumerate(((0.22, 0.36, 0.0), (-0.22, 0.36, 0.0), (0.0, 0.7, -0.05), (0.15, 0.6, 0.15), (-0.15, 0.6, 0.15),
                                   (0.0, 0.3, -0.22), (0.12, 0.5, -0.2), (-0.12, 0.5, -0.2))):
        m.box((x * sc, y, z * sc), (0.26 * sc, 0.26 * sc, 0.26 * sc), LEAF_D if k % 2 else LEAF, rot=(20 * k, 15 * k, 10 * k), bevel=0.02)
    ez = r * 0.88
    for sx in (-1, 1):  # angry eyes + grin
        m.box((sx * 0.1, 0.52, ez), (0.09, 0.075, 0.03), "#F4F4F4")
        m.box((sx * 0.1, 0.52, ez + 0.012), (0.045, 0.06, 0.02), EYE)
        m.box((sx * 0.105, 0.6, ez + 0.01), (0.13, 0.035, 0.025), LEAF_D, rot=(0, 0, -sx * 24))
    m.box((0, 0.4, ez + 0.005), (0.2, 0.04, 0.025), "#4A1F1F")
    return ez


def pod_ring(m, spots, col, glow, r=0.055):
    for i, (x, y, z) in enumerate(spots):
        m.ball((x, y, z), r, glow[i] if i < len(glow) and glow[i] else col, seg=6, rings=2)


def bush_golem_common():
    m = Model("bush_golem_common")
    ez = bush_base(m)
    pod_ring(m, ((0.3, 0.55, 0.1), (-0.28, 0.3, 0.12), (0.05, 0.78, 0.0)), POD, ())
    m.set_muzzle((0, 0.45, ez + 0.1))
    m.fit(height=0.9)
    return m


def bush_golem_rare():
    m = Model("bush_golem_rare")
    ez = bush_base(m, r=0.36)
    for k in range(7):  # row of chunky thorn spikes with purple trim
        a = math.radians(-90 + 30 * k)
        x, y = math.cos(a + math.pi / 2) * 0.0, 0.0
        px, py = math.sin(math.radians(-90 + 30 * k)) * 0.33, 0.45 + math.cos(math.radians(-90 + 30 * k)) * 0.33
        m.pyramid((px, py, -0.05), (0.1, 0.1), 0.17, shade(LEAF_D, 0.9), rot=(0, 0, -(-90 + 30 * k)))
        m.box((px * 0.96, py - 0.02 * math.cos(math.radians(-90 + 30 * k)) + 0.0, -0.05), (0.11, 0.025, 0.11), PUR,
              rot=(0, 0, -(-90 + 30 * k)))
    pod_ring(m, ((0.32, 0.55, 0.12), (-0.3, 0.3, 0.14), (0.05, 0.8, 0.02), (0.3, 0.28, 0.12), (-0.3, 0.58, 0.1)), POD,
             (None, "G:#B66BFF", None, None, "G:#B66BFF"))
    m.set_muzzle((0, 0.45, ez + 0.1))
    m.fit(height=0.9)
    return m


def bush_golem_super_rare():
    m = Model("bush_golem_super_rare")
    ez = bush_base(m, r=0.42, sc=1.12)
    m.box((0, 0.3, -0.36), (0.14, 0.1, 0.22), LEAF, rot=(25, 0, 0))  # small leafy tail
    leaf(m, (0, 0.28, -0.5), 0.16, LEAF_D, rot=(70, 0, 0))
    for k in range(10):  # thorn spikes all around
        a = 360 / 10 * k
        px, pz = math.cos(math.radians(a)) * 0.36, math.sin(math.radians(a)) * 0.36
        if pz > 0.25:
            continue
        m.pyramid((px, 0.45 + (0.12 if k % 2 else -0.05), pz), (0.1, 0.1), 0.14, LEAF_D, rot=(0, 0, 90 * (-1 if px > 0 else 1)))
        m.box((px * 0.93, 0.45 + (0.12 if k % 2 else -0.05), pz * 0.93), (0.05, 0.05, 0.05), BLU)
    m.box((0, 0.84, 0.0), (0.4, 0.03, 0.3), BLU)  # blue trim ring on top
    for k in range(3):  # leafy crest standing on top
        leaf(m, (-0.12 + k * 0.12, 0.93 + (0.04 if k == 1 else 0.0), -0.02), 0.16, LEAF if k == 1 else LEAF_D, rot=(0, 0, (k - 1) * 22))
    pod_ring(m, ((0.3, 0.6, 0.14), (-0.3, 0.32, 0.15), (0.1, 0.84, 0.05), (-0.22, 0.72, 0.15)), POD,
             ("G:#56A0FF",) * 4, r=0.06)
    m.set_muzzle((0, 0.45, ez + 0.12))
    m.fit(height=0.9)
    return m


def bush_golem_legend():
    m = Model("bush_golem_legend")
    ez = bush_base(m, r=0.38, sc=1.08)
    m.box((0, 0.33, -0.4), (0.16, 0.12, 0.24), LEAF, rot=(25, 0, 0))
    for k in range(12):  # gold-tipped thorns
        a = 360 / 12 * k
        px, pz = math.cos(math.radians(a)) * 0.42, math.sin(math.radians(a)) * 0.42
        if pz > 0.3:
            continue
        y = 0.45 + (0.14 if k % 2 else -0.06)
        m.pyramid((px, y, pz), (0.1, 0.1), 0.16, LEAF_D, rot=(0, 0, 90 * (-1 if px > 0 else 1)))
        m.pyramid((px * 1.16, y, pz * 1.16), (0.06, 0.06), 0.08, GOLD, rot=(0, 0, 90 * (-1 if px > 0 else 1)))
    m.box((0, 0.88, 0.0), (0.5, 0.05, 0.36), GOLD)  # gold leaf crown
    for k in range(5):
        leaf(m, (-0.2 + k * 0.1, 0.99 + (0.05 if k == 2 else 0.0), 0.0), 0.16, GOLD, rot=(0, 0, (k - 2) * 20))
    pod_ring(m, ((0.34, 0.62, 0.15), (-0.34, 0.34, 0.17), (0.15, 0.86, 0.08), (-0.28, 0.76, 0.18), (0.36, 0.3, 0.12), (-0.05, 0.22, 0.36)),
             POD, ("G:#FFF3DC",) * 6, r=0.06)
    for x, y, z in ((0.28, 0.2, 0.36), (-0.3, 0.55, 0.38)):  # gold-ringed berries
        m.ball((x, y, z), 0.045, "#C8453B", seg=6, rings=2)
        m.box((x, y, z), (0.12, 0.025, 0.12), GOLD)
    m.set_muzzle((0, 0.45, ez + 0.14))
    m.fit(height=0.9)
    return m


# ============================================================================== FLOWER GOLEM
def flower_base(m, petals=6, r_out=0.32, petal=ORANGE, center_r=0.17, y=0.9, arm_w=0.07, ring2=None, base_col=None):
    """Stalk + leaf arms + flower head (wedge petals) with a friendly face on the brown centre. Head faces +Z."""
    if base_col:
        m.box((0, 0.1, 0), (0.38, 0.2, 0.38), base_col, bevel=0.03)
    for sx in (-1, 1):
        m.box((sx * 0.07, 0.04, 0.03), (0.1, 0.08, 0.14), BARK)  # tiny root feet
    m.box((0, 0.36, 0), (0.1, 0.6, 0.1), MOSS)  # stalk
    for sx in (-1, 1):  # small leaf arms
        m.limb((sx * 0.05, 0.42, 0), (sx * 0.2, 0.36, 0.12), arm_w, MOSS)
        leaf(m, (sx * 0.24, 0.36, 0.14), 0.14, LEAF, rot=(0, 0, sx * 65))
    if ring2:  # second ring, behind the first, offset
        for k in range(ring2["n"]):
            a = 360 / ring2["n"] * (k + 0.5)
            ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
            m.box((ca * ring2["r"], y + sa * ring2["r"], -0.03), (0.15, 0.2, 0.07), ring2["col"], rot=(0, 0, a - 90))
    for k in range(petals):
        a = 360 / petals * k
        ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
        m.box((ca * (r_out - 0.1), y + sa * (r_out - 0.1), 0.0), (0.16, 0.22, 0.08), petal, rot=(0, 0, a - 90))
    m.cyl((0, y, 0.01), center_r, 0.12, CENTER, sides=8, rot=(90, 0, 0))  # brown centre
    ez = 0.075
    for sx in (-1, 1):
        m.box((sx * 0.06, y + 0.03, ez), (0.045, 0.06, 0.02), EYE)
    m.box((0, y - 0.05, ez), (0.09, 0.025, 0.02), "#4A1F1F")
    return y, ez


def flower_golem_common():
    m = Model("flower_golem_common")
    y, ez = flower_base(m, petals=6, r_out=0.29, y=0.9)
    m.set_muzzle((0, y, ez + 0.06))
    m.fit(height=1.3)
    return m


def flower_golem_rare():
    m = Model("flower_golem_rare")
    y, ez = flower_base(m, petals=6, r_out=0.29, y=0.9, ring2={"n": 6, "r": 0.31, "col": shade(ORANGE, 0.85)})
    m.box((0, 0.6, 0.0), (0.32, 0.05, 0.28), MOSS)  # leaf collar + purple trim
    m.box((0, 0.6, 0.0), (0.34, 0.015, 0.3), PUR)
    leaf(m, (-0.14, 0.61, 0.12), 0.16, LEAF, rot=(70, 0, 25))
    leaf(m, (0.14, 0.61, 0.12), 0.16, LEAF, rot=(70, 0, -25))
    for sx in (-1, 1):  # two small glowing pollen dots on posts
        m.limb((sx * 0.28, 0.78, 0.04), (sx * 0.31, 1.0, 0.1), 0.025, MOSS)
        m.box((sx * 0.31, 1.03, 0.1), (0.06, 0.06, 0.06), "G:#B66BFF")
    m.set_muzzle((0, y, ez + 0.06))
    m.fit(height=1.3)
    return m


def flower_golem_super_rare():
    m = Model("flower_golem_super_rare")
    y, ez = flower_base(m, petals=8, r_out=0.29, y=0.88, center_r=0.19,
                        ring2={"n": 8, "r": 0.27, "col": shade(ORANGE, 0.85)})
    m.box((0, 0.58, 0.0), (0.36, 0.05, 0.32), MOSS)  # wide leaf collar
    m.box((0, 0.58, 0.0), (0.38, 0.016, 0.34), BLU)
    for sx in (-1, 1):
        leaf(m, (sx * 0.2, 0.6, 0.1), 0.18, LEAF, rot=(70, 0, sx * 25))
        m.limb((sx * 0.06, 0.5, 0.0), (sx * 0.22, 0.66, -0.06), 0.04, MOSS)  # two side buds
        m.ball((sx * 0.24, 0.68, -0.06), 0.06, ORANGE, seg=6, rings=2)
    m.box((0, y, 0.075), (0.22, 0.22, 0.03), "G:#56A0FF", rot=(0, 0, 45))  # glowing blue centre (behind the face)
    for sx in (-1, 1):
        m.box((sx * 0.06, y + 0.03, 0.095), (0.045, 0.06, 0.02), EYE)
    m.box((0, y - 0.05, 0.095), (0.09, 0.025, 0.02), "#4A1F1F")
    m.set_muzzle((0, y, 0.14))
    m.fit(height=1.3)
    return m


def flower_golem_legend():
    m = Model("flower_golem_legend")
    y, ez = flower_base(m, petals=8, r_out=0.28, y=0.84, center_r=0.2, base_col=GOLD,
                        ring2={"n": 8, "r": 0.26, "col": GOLD})
    m.box((0, 0.2, 0.0), (0.4, 0.04, 0.4), GOLD_D)  # gold-ringed pot-like base
    m.box((0, 0.015, 0.0), (0.4, 0.03, 0.4), GOLD)
    m.box((0, 0.58, 0.0), (0.42, 0.05, 0.36), MOSS)
    m.box((0, 0.58, 0.0), (0.44, 0.016, 0.38), GOLD)
    for k in range(8):  # gold edge on the inner petal ring
        a = 360 / 8 * k
        m.box((math.cos(math.radians(a)) * 0.3, y + math.sin(math.radians(a)) * 0.3, 0.045), (0.07, 0.07, 0.03), GOLD, rot=(0, 0, a))
    m.box((0, y, 0.075), (0.26, 0.26, 0.03), "G:#FFF3DC", rot=(0, 0, 45))  # glowing warm centre
    for sx in (-1, 1):
        m.box((sx * 0.06, y + 0.03, 0.095), (0.045, 0.06, 0.02), EYE)
    m.box((0, y - 0.05, 0.095), (0.09, 0.025, 0.02), "#4A1F1F")
    for sx, py in ((-1, 0.68), (1, 0.8)):  # pollen blocks on posts
        m.limb((sx * 0.12, 0.55, 0.05), (sx * 0.26, py, 0.12), 0.03, MOSS)
        m.box((sx * 0.26, py + 0.03, 0.12), (0.07, 0.07, 0.07), GOLD)
    m.limb((0.0, 0.6, 0.12), (0.0, 0.52, 0.28), 0.03, MOSS)
    m.box((0.0, 0.5, 0.3), (0.07, 0.07, 0.07), GOLD)
    m.set_muzzle((0, y, 0.15))
    m.fit(height=1.3)
    return m


# ================================================================================== SKELETONS
def sk_body(m, w=1.0, thin=1.0, bone=BONE, ribs=3, rib_col=None):
    """Cheap cute toy skeleton: skull (40 % of height), few chunky ribs, stubby limbs. Height ~1.1."""
    rib_col = rib_col or bone
    for sx in (-1, 1):
        m.limb((sx * 0.09 * w, 0.36, 0), (sx * 0.095 * w, 0.2, 0.01), 0.075 * thin, bone)  # thigh
        m.box((sx * 0.095 * w, 0.19, 0.01), (0.085 * thin, 0.06, 0.085), JOINT)  # knee joint
        m.limb((sx * 0.095 * w, 0.17, 0.01), (sx * 0.1 * w, 0.07, 0.02), 0.07 * thin, bone)  # shin
        m.box((sx * 0.1 * w, 0.03, 0.05), (0.11 * thin, 0.06, 0.17), bone)  # foot
    m.box((0, 0.37, 0), (0.28 * w, 0.09, 0.17), shade(bone, 0.93))  # pelvis
    m.box((0, 0.52, -0.05), (0.06, 0.32, 0.06), bone)  # spine
    for k in range(ribs):
        m.box((0, 0.46 + 0.09 * k, 0.0), (0.3 * w * (1.0 - 0.06 * k), 0.045, 0.19), rib_col)
    m.box((0, 0.7, 0.0), (0.07, 0.06, 0.07), JOINT)  # neck joint
    skull(m, (0, 0.88, 0.01), 0.46, bone, SOCK, GEYE, jaw=True)


def sk_arm(m, side, hand, sh_y=0.66, sx_off=0.19, w=1.0, thick=0.055, bone=BONE):
    s = (side * sx_off * w, sh_y, 0.0)
    mid = tuple((s[i] + hand[i]) / 2 + (0.0 if i != 2 else -0.02) for i in range(3))
    m.limb(s, mid, thick, bone)
    m.box(mid, (thick * 1.5, thick * 1.5, thick * 1.5), JOINT)
    m.limb(mid, hand, thick, bone)
    m.box(hand, (0.075, 0.075, 0.075), bone)


def femur(m, a, b, col=BONE, knob=0.11):
    m.limb(a, b, 0.075, col)
    m.box(a, (knob, knob, knob), col)
    m.box(b, (knob, knob, knob), col)


def hold(a, b, z=0.2):
    t = (z - a[2]) / (b[2] - a[2])
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def sk_throw_arm(m, bone_a, bone_b, w=1.0, thick=0.055):
    hand = hold(bone_a, bone_b, 0.2)
    sk_arm(m, -1, hand, w=w, thick=thick)
    sk_arm(m, 1, (0.26 * w, 0.46, 0.04), w=w, thick=thick)
    return hand


# ---- common skeleton (Bone Thrower line)
def skeleton_common():
    m = Model("skeleton_common")
    sk_body(m)
    a, b = (-0.22, 0.52, 0.0), (-0.22, 0.74, 0.46)
    femur(m, a, b)
    sk_throw_arm(m, a, b)
    m.set_muzzle((-0.22, 0.76, 0.52))
    m.fit(height=1.1)
    return m


def skeleton_rare():
    m = Model("skeleton_rare")
    sk_body(m, w=1.14)
    m.box((0, 0.5, 0.115), (0.28, 0.2, 0.04), RUST, bevel=0.01)  # small rusty chest plate with purple trim
    m.box((0, 0.605, 0.12), (0.28, 0.02, 0.046), PUR)
    m.box((0, 0.4, 0.0), (0.34, 0.05, 0.22), CLOTH_D)  # belt cloth
    m.box((0.24, 0.66, 0.0), (0.2, 0.05, 0.24), CLOTH)  # torn cloth strip on the shoulder
    m.box((0.31, 0.55, 0.0), (0.06, 0.2, 0.22), CLOTH)
    a, b = (-0.22, 0.52, 0.0), (-0.22, 0.76, 0.48)
    femur(m, a, b)
    for z in (0.3, 0.42):
        m.box((-0.22, 0.6 + (z - 0.3) * 0.5, z), (0.05, 0.05, 0.03), "G:#B66BFF")  # glowing purple rune dots (on the bone)
    sk_throw_arm(m, a, b, w=1.14)
    m.set_muzzle((-0.22, 0.78, 0.54))
    m.fit(height=1.1)
    return m


def skeleton_super_rare():
    m = Model("skeleton_super_rare")
    sk_body(m, w=1.18)
    for sx in (-1, 1):  # rusty plate pauldrons
        m.box((sx * 0.27, 0.7, 0), (0.2, 0.08, 0.24), RUST, bevel=0.01)
        m.box((sx * 0.27, 0.745, 0), (0.2, 0.015, 0.24), BLU)
        m.pyramid((sx * 0.31, 0.74, 0), (0.07, 0.07), 0.08, RUST, rot=(0, 0, -sx * 70))
    m.box((0, 1.1, 0.0), (0.5, 0.1, 0.46), RUST, bevel=0.01)  # helmet piece over the skull top
    m.box((0, 1.15, 0.0), (0.08, 0.02, 0.46), BLU)
    m.box((0, 0.76, 0.12), (0.26, 0.07, 0.12), CLOTH)  # tattered scarf
    m.box((0.1, 0.62, 0.115), (0.1, 0.2, 0.04), CLOTH)
    m.box((-0.02, 0.5, -0.08), (0.3, 0.1, 0.04), CLOTH_D)
    a, b = (-0.22, 0.5, 0.0), (-0.22, 0.78, 0.5)
    femur(m, a, b, knob=0.12)
    m.box((-0.22, 0.65, 0.3), (0.1, 0.1, 0.1), "G:#56A0FF", rot=(25, 0, 0))  # big glowing blue rune
    sk_throw_arm(m, a, b, w=1.18)
    m.set_muzzle((-0.22, 0.8, 0.56))
    m.fit(height=1.1)
    return m


def skeleton_legend():
    m = Model("skeleton_legend")
    sk_body(m, w=1.4)
    m.box((0, 0.55, 0.115), (0.34, 0.3, 0.04), BONE)  # gold-edged ribcage armor
    for sx in (-1, 1):
        m.box((sx * 0.17, 0.55, 0.12), (0.025, 0.3, 0.046), GOLD)
    m.box((0, 0.71, 0.12), (0.34, 0.025, 0.05), GOLD)
    m.box((0, 0.4, 0.12), (0.34, 0.025, 0.05), GOLD)
    m.box((0, 1.1, 0.0), (0.5, 0.08, 0.46), GOLD)  # small gold crown helmet
    for k, x in enumerate((-0.18, -0.06, 0.06, 0.18)):
        m.pyramid((x, 1.15, 0.0), (0.09, 0.09), 0.16 + (0.06 if k in (1, 2) else 0.0), GOLD)
    m.box((0, 0.58, -0.17), (0.7, 0.62, 0.04), CLOTH_D, bevel=0.01)  # tattered gold-bordered cape
    m.box((0, 0.27, -0.172), (0.72, 0.04, 0.044), GOLD)
    for sx in (-1, 1):
        m.box((sx * 0.36, 0.58, -0.172), (0.04, 0.64, 0.044), GOLD)
    for k in range(4):
        m.pyramid((-0.24 + k * 0.16, 0.27, -0.17), (0.1, 0.05), 0.1, CLOTH_D, rot=(180, 0, 0))
    a, b = (-0.22, 0.5, 0.0), (-0.22, 0.8, 0.52)
    femur(m, a, b, knob=0.13)
    for z in (0.22, 0.42):  # gold bands
        m.box((-0.22, 0.5 + z * 0.58, z), (0.1, 0.1, 0.035), GOLD)
    m.box((-0.22, 0.66, 0.32), (0.09, 0.09, 0.09), "G:#FFF3DC", rot=(30, 0, 0))  # warm rune
    sk_throw_arm(m, a, b, w=1.4)
    m.set_muzzle((-0.22, 0.82, 0.58))
    m.fit(height=1.1)
    return m


# ---- ranger skeleton (Bone Archer line)
def ranger_body(m, w=0.9, hood=HOOD_G, hs=1.0):
    sk_body(m, w=w, thin=0.85, ribs=3)
    m.box((0, 1.02, -0.02), (0.5 * hs, 0.17, 0.46 * hs), hood, bevel=0.03)  # ragged dark-green hood
    for sx in (-1, 1):
        m.box((sx * 0.26 * hs, 0.85, -0.04), (0.06, 0.3, 0.4 * hs), shade(hood, 0.8))
    m.box((0, 0.87, -0.26 * hs), (0.5 * hs, 0.32, 0.06), shade(hood, 0.8))
    m.pyramid((0, 1.1, -0.15), (0.2, 0.2), 0.12 + 0.1 * (hs - 1.0) * 4, hood, rot=(-35, 0, 0))


def bow(m, x=-0.26, y=0.62, z=0.3, h=0.34, col=WOOD, trim=None, glow=None, w=0.05):
    """Vertical bow, grip at (x,y,z), tips curve back toward the archer."""
    for s in (-1, 1):
        m.limb((x, y + s * 0.02, z), (x, y + s * h * 0.55, z - 0.02), w, col)
        m.limb((x, y + s * h * 0.55, z - 0.02), (x, y + s * h, z - 0.12), w * 0.8, col)
    m.box((x, y, z), (w * 1.7, 0.1, 0.09), shade(col, 0.7))  # grip
    m.limb((x, y + h, z - 0.12), (x, y - h, z - 0.12), 0.012, "#E8E2CC") if glow is None else m.limb(
        (x, y + h, z - 0.12), (x, y - h, z - 0.12), 0.02, glow)
    if trim:
        for s in (-1, 1):
            m.box((x, y + s * h * 0.55, z - 0.02), (w * 1.5, 0.04, w * 1.5), trim)


def arrow(m, x, y, z0, z1, head="#9AA3AE", glow_head=None):
    m.box((x, y, (z0 + z1) / 2), (0.022, 0.022, z1 - z0), "#B58A55")
    m.pyramid((x, y, z1), (0.07, 0.07), 0.1, glow_head or head, rot=(90, 0, 0))
    m.box((x, y, z0 + 0.02), (0.05, 0.04, 0.05), "#E8E2CC")


def quiver(m, n=3, big=False, col="#6B4A2B", trim=None):
    m.box((0.1, 0.55, -0.2), (0.12, 0.34 if not big else 0.42, 0.12 if not big else 0.16), col, rot=(0, 0, -15), bevel=0.01)
    for k in range(n):
        x = 0.06 + 0.035 * k
        m.limb((x, 0.72, -0.2), (x + 0.02, 0.86 + 0.02 * (k % 2), -0.22), 0.02, "#B58A55")
        m.box((x + 0.02, 0.88 + 0.02 * (k % 2), -0.22), (0.045, 0.06, 0.03), "#E8E2CC")
    if trim:
        m.box((0.1, 0.7, -0.2), (0.14, 0.025, 0.14), trim, rot=(0, 0, -15))


def ranger_arms(m, hand, w=0.9):
    sk_arm(m, -1, hand, w=w, thick=0.05)
    sk_arm(m, 1, (0.18 * w, 0.58, 0.28), w=w, thick=0.05)  # bow hand held forward? (left supports string)


def skeleton_ranger_common():
    m = Model("skeleton_ranger_common")
    ranger_body(m)
    bow(m)
    arrow(m, -0.26, 0.62, 0.05, 0.62)
    quiver(m, n=3)
    sk_arm(m, -1, (-0.26, 0.62, 0.3), w=0.9, thick=0.05)
    sk_arm(m, 1, (-0.26, 0.62, 0.1), w=0.9, thick=0.05)
    m.set_muzzle((-0.26, 0.62, 0.7))
    m.fit(height=1.1)
    return m


def skeleton_ranger_rare():
    m = Model("skeleton_ranger_rare")
    ranger_body(m, w=0.98, hs=1.25)
    m.limb((0.19, 0.68, 0.0), (-0.15, 0.4, 0.12), 0.045, "#6B4A2B")  # leather shoulder strap
    for sx in (-1, 1):
        m.box((sx * 0.3, 0.7, -0.04), (0.14, 0.05, 0.3), "#6B4A2B")  # leather mantle
        m.box((sx * 0.3, 0.725, -0.04), (0.14, 0.015, 0.3), PUR)
    bow(m, h=0.4, trim=PUR, w=0.06)
    arrow(m, -0.26, 0.62, 0.05, 0.62, glow_head="G:#B66BFF")
    quiver(m, n=5)
    sk_arm(m, -1, (-0.26, 0.62, 0.3), w=0.9, thick=0.05)
    sk_arm(m, 1, (-0.26, 0.62, 0.1), w=0.9, thick=0.05)
    m.set_muzzle((-0.26, 0.62, 0.72))
    m.fit(height=1.1)
    return m


def skeleton_ranger_super_rare():
    m = Model("skeleton_ranger_super_rare")
    ranger_body(m, w=1.06, hs=1.1)
    for k in range(3):  # cloak of stacked cloth blocks
        m.box((0, 0.66 - k * 0.15, -0.28 - 0.01 * k), (0.7 - 0.05 * k, 0.15, 0.05), (CLOTH, CLOTH_D, CLOTH)[k], bevel=0.01)
    m.pyramid((0, 1.12, -0.2), (0.24, 0.24), 0.26, shade(HOOD_G, 0.9), rot=(-30, 0, 0))  # long hood tail
    bow(m, h=0.46, trim=BLU, w=0.065)
    m.box((-0.26, 0.62, 0.34), (0.06, 0.12, 0.06), "G:#56A0FF")  # glowing rune on the bow
    arrow(m, -0.26, 0.62, 0.05, 0.66, glow_head="G:#56A0FF")
    quiver(m, n=5, big=True, trim=BLU)
    sk_arm(m, -1, (-0.26, 0.62, 0.3), w=0.95, thick=0.05)
    sk_arm(m, 1, (-0.26, 0.62, 0.1), w=0.95, thick=0.05)
    m.set_muzzle((-0.26, 0.62, 0.76))
    m.fit(height=1.1)
    return m


def skeleton_ranger_legend():
    m = Model("skeleton_ranger_legend")
    ranger_body(m, w=1.14, hs=1.2)
    m.box((0, 1.1, 0.0), (0.52, 0.04, 0.48), GOLD)  # gold-trimmed hood + clasp
    m.box((0, 0.74, 0.12), (0.08, 0.08, 0.04), GOLD)
    m.box((0, 0.58, -0.28), (0.8, 0.7, 0.05), CLOTH_D, bevel=0.01)  # tattered gold-bordered cloak
    m.box((0, 0.24, -0.282), (0.82, 0.04, 0.054), GOLD)
    for sx in (-1, 1):
        m.box((sx * 0.41, 0.58, -0.282), (0.04, 0.72, 0.054), GOLD)
    for k in range(4):
        m.pyramid((-0.27 + k * 0.18, 0.24, -0.28), (0.1, 0.05), 0.1, CLOTH_D, rot=(180, 0, 0))
    bow(m, h=0.52, trim=GOLD, glow="G:#FFF3DC", w=0.07)  # long gold-banded bow, warm glowing string
    for s in (-1, 1):
        m.box((-0.26, 0.62 + s * 0.25, 0.28), (0.09, 0.04, 0.09), GOLD)
    arrow(m, -0.26, 0.62, 0.05, 0.7, head=GOLD)
    quiver(m, n=6, big=True, trim=GOLD)
    sk_arm(m, -1, (-0.26, 0.62, 0.3), w=1.0, thick=0.05)
    sk_arm(m, 1, (-0.26, 0.62, 0.1), w=1.0, thick=0.05)
    m.set_muzzle((-0.26, 0.62, 0.82))
    m.fit(height=1.1)
    return m


# ---- armored skeleton (Rusty Guard line)
def armored_body(m, w=1.3, plate=RUST):
    sk_body(m, w=w, thin=1.2, ribs=3)
    m.box((0, 0.55, 0.11), (0.38 * w * 0.8, 0.3, 0.06), plate, bevel=0.015)  # steel chest plate
    m.box((0, 1.09, 0.0), (0.54, 0.14, 0.5), plate, bevel=0.02)  # steel helmet (over the skull top)
    for sx in (-1, 1):
        m.box((sx * 0.26, 0.98, 0.0), (0.05, 0.2, 0.44), plate)


def shield(m, w=0.26, h=0.38, col=RUST, x=0.33, y=0.52, z=0.1, stripe=None, glow=None, trim=None):
    m.box((x, y, z), (0.05, h, w), col, bevel=0.01)
    if stripe:
        m.box((x + 0.03, y, z), (0.02, h, 0.07), stripe)
    if trim:
        m.box((x + 0.03, y + h / 2 - 0.015, z), (0.025, 0.03, w), trim)
        m.box((x + 0.03, y - h / 2 + 0.015, z), (0.025, 0.03, w), trim)
    if glow:
        m.box((x + 0.035, y, z), (0.02, 0.12, 0.12), glow, rot=(45, 0, 0))


def sword(m, x=-0.26, y=0.56, z0=0.1, length=0.34, col=RUST, glow=None, gold=None):
    m.box((x, y, z0 + 0.04), (0.05, 0.05, 0.1), "#6B4A2B")  # grip
    m.box((x, y, z0 + 0.1), (0.05, 0.14, 0.04), gold or col)  # guard
    m.box((x, y, z0 + 0.1 + length / 2), (0.05, 0.08, length), gold or col, bevel=0.008)  # short chunky blade
    m.pyramid((x, y, z0 + 0.1 + length), (0.08, 0.05), 0.07, gold or col, rot=(90, 0, 0))
    if glow:
        m.box((x, y, z0 + 0.1 + length / 2), (0.056, 0.03, length * 0.8), glow)
    return z0 + 0.1 + length + 0.07


def skeleton_armored_common():
    m = Model("skeleton_armored_common")
    armored_body(m)
    shield(m, w=0.22, h=0.3)
    z = sword(m)
    sk_arm(m, -1, (-0.26, 0.56, 0.13), w=1.3, thick=0.06)
    sk_arm(m, 1, (0.28, 0.52, 0.1), w=1.3, thick=0.06)
    m.set_muzzle((-0.26, 0.56, z))
    m.fit(height=1.1)
    return m


def skeleton_armored_rare():
    m = Model("skeleton_armored_rare")
    armored_body(m, w=1.42)
    for sx in (-1, 1):  # thicker plates on shoulders + knees with purple trim
        m.box((sx * 0.27, 0.72, 0), (0.18, 0.09, 0.24), RUST, bevel=0.015)
        m.box((sx * 0.27, 0.77, 0), (0.18, 0.02, 0.24), PUR)
        m.box((sx * 0.12, 0.2, 0.07), (0.12, 0.1, 0.06), RUST)
        m.box((sx * 0.12, 0.25, 0.075), (0.12, 0.02, 0.066), PUR)
    shield(m, w=0.28, h=0.4, stripe=PUR)
    m.box((0.365, 0.64, 0.02), (0.02, 0.05, 0.05), "G:#B66BFF")  # two purple glow rivets
    m.box((0.365, 0.4, 0.18), (0.02, 0.05, 0.05), "G:#B66BFF")
    z = sword(m)
    sk_arm(m, -1, (-0.26, 0.56, 0.13), w=1.35, thick=0.06)
    sk_arm(m, 1, (0.3, 0.52, 0.1), w=1.35, thick=0.06)
    m.set_muzzle((-0.26, 0.56, z))
    m.fit(height=1.1)
    return m


def skeleton_armored_super_rare():
    m = Model("skeleton_armored_super_rare")
    armored_body(m, w=1.55)
    m.box((0, 0.57, 0.14), (0.44, 0.3, 0.05), shade(RUST, 0.85), bevel=0.015)
    m.box((0, 0.73, 0.145), (0.44, 0.025, 0.056), BLU)
    for sx in (-1, 1):  # full plate: pauldrons, knees, cheek guards
        m.box((sx * 0.28, 0.72, 0), (0.2, 0.1, 0.26), RUST, bevel=0.015)
        m.box((sx * 0.28, 0.78, 0), (0.2, 0.02, 0.26), BLU)
        m.box((sx * 0.12, 0.2, 0.08), (0.13, 0.11, 0.07), RUST)
    m.pyramid((0, 1.16, -0.02), (0.1, 0.46), 0.3, shade(RUST, 0.8), rot=(0, 0, 0))  # crested helmet
    m.box((0, 1.24, 0.0), (0.06, 0.16, 0.44), BLU)
    shield(m, w=0.32, h=0.44, trim=BLU, glow="G:#56A0FF", z=0.12)
    z = sword(m, glow="G:#56A0FF")
    sk_arm(m, -1, (-0.26, 0.56, 0.13), w=1.4, thick=0.065)
    sk_arm(m, 1, (0.32, 0.52, 0.1), w=1.4, thick=0.065)
    m.set_muzzle((-0.26, 0.56, z))
    m.fit(height=1.1)
    return m


def skeleton_armored_legend():
    m = Model("skeleton_armored_legend")
    armored_body(m, w=1.7)
    m.box((0, 0.57, 0.14), (0.46, 0.32, 0.05), IVORY, bevel=0.015)  # ornate gold-trimmed plate + ivory
    for sx in (-1, 1):
        m.box((sx * 0.23, 0.57, 0.145), (0.025, 0.32, 0.056), GOLD)
        m.box((sx * 0.29, 0.73, 0), (0.22, 0.1, 0.26), GOLD, bevel=0.015)
        m.box((sx * 0.12, 0.2, 0.08), (0.13, 0.11, 0.07), GOLD)
    m.box((0, 0.74, 0.145), (0.46, 0.03, 0.056), GOLD)
    m.box((0, 0.4, 0.145), (0.46, 0.03, 0.056), GOLD)
    m.box((0, 1.17, 0.0), (0.56, 0.05, 0.52), GOLD)  # tall plumed crest helmet
    for k in range(5):
        m.box((0, 1.26 + 0.05 * (k % 2 == 0), 0.2 - 0.1 * k), (0.06, 0.2 + 0.07 * (2 - abs(2 - k)), 0.1), "#C8453B" if k % 2 else GOLD)
    shield(m, w=0.34, h=0.46, col=IVORY, trim=GOLD, glow="G:#FFF3DC", z=0.12)
    m.box((0.33, 0.52, 0.12 - 0.17), (0.055, 0.46, 0.03), GOLD)
    m.box((0.33, 0.52, 0.12 + 0.17), (0.055, 0.46, 0.03), GOLD)
    z = sword(m, gold=GOLD, glow="G:#FFF3DC")
    sk_arm(m, -1, (-0.26, 0.56, 0.13), w=1.45, thick=0.065)
    sk_arm(m, 1, (0.34, 0.52, 0.1), w=1.45, thick=0.065)
    m.set_muzzle((-0.26, 0.56, z))
    m.fit(height=1.1)
    return m


# ---- dual-blade skeleton (Twin Blade line): slim, leaning forward in a running pose
def blade(m, x, y, z0, length=0.3, col=STEEL, glow=None, edge=None, curve=0.1, out=0.0):
    """Chunky curved blade pointing forward (+Z), tip curving up."""
    m.box((x, y, z0 + 0.04), (0.045, 0.05, 0.1), "#6B4A2B")
    sg = 1 if x > 0 else -1
    xm, xe = x + sg * out * 0.4, x + sg * out
    m.limb((x, y, z0 + 0.09), (xm, y + 0.01, z0 + 0.09 + length * 0.55), 0.06, col, d=0.04)
    m.limb((xm, y + 0.01, z0 + 0.09 + length * 0.55), (xe, y + curve, z0 + 0.09 + length), 0.05, col, d=0.035)
    if edge:
        m.limb((x, y + 0.045, z0 + 0.09), (xe, y + curve + 0.03, z0 + 0.09 + length), 0.02, edge)
    if glow:
        m.limb((x, y + 0.03, z0 + 0.12), (xe, y + curve + 0.01, z0 + 0.09 + length * 0.95), 0.025, glow)


def dual_legs(m, bone=BONE, w=0.95):
    for sx, fz in ((-1, 0.12), (1, -0.06)):  # stride
        m.limb((sx * 0.08 * w, 0.37, 0.0), (sx * 0.09 * w, 0.22, fz * 0.5), 0.07, bone)
        m.box((sx * 0.09 * w, 0.21, fz * 0.5), (0.08, 0.06, 0.08), JOINT)
        m.limb((sx * 0.09 * w, 0.19, fz * 0.5), (sx * 0.1 * w, 0.06, fz), 0.065, bone)
        m.box((sx * 0.1 * w, 0.03, fz + 0.04), (0.1, 0.06, 0.16), bone)
    m.box((0, 0.38, 0), (0.24 * w, 0.09, 0.16), shade(bone, 0.93))
    m.box((0, 0.35, 0), (0.28 * w, 0.14, 0.2), CLOTH_D)  # tattered shorts


def dual_upper(m, w=0.95, headband=CLOTH_D, band_glow=None):
    """Upper body leans forward (call inside m.group). Returns nothing."""
    m.box((0, 0.52, -0.04), (0.06, 0.3, 0.06), BONE)
    for k in range(3):
        m.box((0, 0.46 + 0.09 * k, 0.0), (0.26 * w * (1.0 - 0.06 * k), 0.04, 0.17), BONE)
    m.box((0, 0.7, 0.0), (0.07, 0.06, 0.07), JOINT)
    skull(m, (0, 0.88, 0.01), 0.44, BONE, SOCK, GEYE, jaw=True)
    m.box((0, 0.94, 0.0), (0.46, 0.06, 0.42), headband)  # headband
    m.box((0.22, 0.94, -0.2), (0.08, 0.05, 0.2), headband, rot=(0, 20, 0))


def dual_arms(m, rh, lh, w=0.95, thick=0.052):
    sk_arm(m, -1, rh, w=w, thick=thick, sx_off=0.17)
    sk_arm(m, 1, lh, w=w, thick=thick, sx_off=0.17)


def _dual(name, blade_kw, band, extras, muzzle_dz=0.0):
    m = Model(name)
    dual_legs(m)
    with m.group(rot=(14, 0, 0), pivot=(0, 0.35, 0)):
        dual_upper(m, headband=band)
        rh, lh = (-0.24, 0.6, 0.2), (0.24, 0.6, 0.14)
        dual_arms(m, rh, lh)
        L = blade_kw.get("length", 0.3)
        blade(m, -0.24, 0.6, 0.18, **blade_kw)
        blade(m, 0.24, 0.6, 0.12, **blade_kw)
        extras(m)
        m.set_muzzle((-0.24, 0.6 + blade_kw.get("curve", 0.1), 0.18 + 0.09 + L + muzzle_dz))
    m.fit(height=1.1)
    return m


def skeleton_dual_common():
    return _dual("skeleton_dual_common", dict(length=0.28), CLOTH_D, lambda m: None)


def skeleton_dual_rare():
    def ex(m):
        m.box((0.0, 0.68, -0.2), (0.12, 0.08, 0.16), PUR)  # purple scarf tail
        m.box((0.0, 0.66, -0.32), (0.1, 0.07, 0.14), PUR, rot=(15, 0, 0))
        m.box((0.0, 0.64, -0.44), (0.08, 0.06, 0.12), shade(PUR, 0.8), rot=(25, 0, 0))
        m.box((-0.24, 0.66, 0.3), (0.045, 0.045, 0.05), "G:#B66BFF")
        m.box((0.24, 0.66, 0.24), (0.045, 0.045, 0.05), "G:#B66BFF")
        for sx in (-1, 1):
            m.box((sx * 0.26, 0.76, 0.0), (0.05, 0.07, 0.06), PUR)
            m.box((sx * 0.24, 0.94, -0.14), (0.12, 0.06, 0.1), PUR, rot=(0, -sx * 25, 0))  # headband tails flaring out
            m.box((sx * 0.29, 0.92, -0.22), (0.08, 0.05, 0.08), shade(PUR, 0.8), rot=(0, -sx * 40, 0))
    return _dual("skeleton_dual_rare", dict(length=0.34, curve=0.13, edge=PUR, out=0.05), CLOTH_D, ex)


def skeleton_dual_super_rare():
    def ex(m):
        for k in range(3):  # long streaming scarf of 3 stacked wedge blocks
            m.pyramid((0.0, 0.67 - 0.015 * k, -0.16 - 0.12 * k), (0.14, 0.22 - 0.04 * k), 0.14, BLU if k % 2 == 0 else shade(BLU, 0.7),
                      rot=(-90, 0, 0))
        for sx in (-1, 1):  # small shoulder spikes
            m.pyramid((sx * 0.27, 0.72, 0.0), (0.08, 0.08), 0.12, RUST, rot=(0, 0, -sx * 60))
    return _dual("skeleton_dual_super_rare", dict(length=0.44, curve=0.17, edge=BLU, glow="G:#56A0FF", out=0.09), CLOTH_D, ex)


def skeleton_dual_legend():
    def ex(m):
        m.box((0, 1.0, 0.0), (0.12, 0.12, 0.3), GOLD)  # golden headband crest
        m.pyramid((0, 1.06, 0.0), (0.1, 0.1), 0.16, GOLD)
        for k, c in enumerate((GOLD, IVORY, FLAME, GOLD)):  # long flame-coloured scarf of 4 wedges
            m.pyramid((0.0, 0.67 - 0.01 * k, -0.15 - 0.1 * k), (0.15, 0.22 - 0.035 * k), 0.13, c, rot=(-90, 0, 0))
        for sx in (-1, 1):
            m.pyramid((sx * 0.27, 0.72, 0.0), (0.09, 0.09), 0.14, GOLD, rot=(0, 0, -sx * 60))
    return _dual("skeleton_dual_legend", dict(length=0.5, curve=0.19, edge=GOLD, glow="G:#FFF3DC", out=0.1), GOLD_D, ex)


SUMMONS = {
    "turret": (turret_common, turret_rare, turret_super_rare, turret_legend),
    "tree_golem": (tree_golem_common, tree_golem_rare, tree_golem_super_rare, tree_golem_legend),
    "bush_golem": (bush_golem_common, bush_golem_rare, bush_golem_super_rare, bush_golem_legend),
    "flower_golem": (flower_golem_common, flower_golem_rare, flower_golem_super_rare, flower_golem_legend),
    "skeleton": (skeleton_common, skeleton_rare, skeleton_super_rare, skeleton_legend),
    "skeleton_ranger": (skeleton_ranger_common, skeleton_ranger_rare, skeleton_ranger_super_rare, skeleton_ranger_legend),
    "skeleton_armored": (skeleton_armored_common, skeleton_armored_rare, skeleton_armored_super_rare, skeleton_armored_legend),
    "skeleton_dual": (skeleton_dual_common, skeleton_dual_rare, skeleton_dual_super_rare, skeleton_dual_legend),
}
