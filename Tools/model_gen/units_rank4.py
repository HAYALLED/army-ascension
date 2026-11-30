"""Rank ladder #4, batch A: Summoner units - Engineer, Druid, Necromancer, Common / Rare / Super Rare / Legend.
Same soldier space as units.py: 1.3 m tall, front +Z, right hand = -X, feet at y=0.
Colors "G:#RRGGBB" = rank glow (emissive primitive); everything else is flat / matte.
New file only: nothing in the older generators is touched."""
import math
from glbkit import Model, shade
from units import SKIN, DARK, WHITE, EYE, legs, torso, head, arm, helmet, hood
from units_rank import PUR, GPUR, BLU, GBLU, GOLD, cuff
from units_rank2 import IVORY, GWARM, BLK

# ---- base palettes (section 3 of the asset brief)
TEAL, BRASS, DSTEEL = "#1FA8A8", "#C99A2E", "#2B2F36"
BARK, LEAF, WOOD_L = "#6B4A2B", "#6BBF3A", "#B58A55"
MOSS = "#4F8F2F"
CHAR, BONE, VOID = "#3B3F4A", "#E8E2CC", "#23202E"
STEEL, STEEL_D, WOOD = "#9AA3AE", "#6E7787", "#8A6A3C"
GOLD_D = "#B8861F"
PALE = "#D8D2BC"
SX = -0.3  # staff x (held outside the head silhouette)
SOCK = "#17151F"


# ------------------------------------------------------------------ shared helpers
def cog(m, c, r, col, depth=0.03, teeth=6, hole=None, tooth=0.05):
    """Flat cog facing +Z centred at c."""
    x, y, z = c
    m.cyl((x, y, z), r, depth, col, sides=8, rot=(90, 0, 0))
    for k in range(teeth):
        a = 360.0 * k / teeth
        ax, ay = math.cos(math.radians(a)) * (r + tooth * 0.35), math.sin(math.radians(a)) * (r + tooth * 0.35)
        m.box((x + ax, y + ay, z), (tooth, tooth, depth), col, rot=(0, 0, a))
    if hole:
        m.cyl((x, y, z + depth * 0.5), r * 0.38, depth * 0.5, hole, sides=6, rot=(90, 0, 0))


def leaf(m, c, s, col, rot=(0, 0, 0)):
    """Flat chunky leaf block (diamond-ish)."""
    m.box(c, (s * 0.62, s, s * 0.16), col, rot=rot)


def skull(m, c, s, bone=BONE, eye=SOCK, glow=None, jaw=True):
    """Chunky box skull facing +Z, centre c, width s."""
    x, y, z = c
    m.box((x, y, z), (s, s * 0.82, s * 0.9), bone, bevel=s * 0.12)
    if jaw:
        m.box((x, y - s * 0.46, z + s * 0.04), (s * 0.7, s * 0.18, s * 0.7), shade(bone, 0.9))
    ez = z + s * 0.45
    for sx in (-1, 1):
        m.box((x + sx * s * 0.22, y + s * 0.02, ez), (s * 0.24, s * 0.26, s * 0.06), eye)
        if glow:
            m.box((x + sx * s * 0.22, y + s * 0.02, ez + s * 0.02), (s * 0.15, s * 0.16, s * 0.05), glow)
    m.box((x, y - s * 0.16, ez), (s * 0.1, s * 0.1, s * 0.05), eye)


def staff(m, a, b, col=WOOD_L, w=0.06):
    m.limb(a, b, w, col)


def hold_pt(a, b, z=0.2):
    t = (z - a[2]) / (b[2] - a[2])
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def arms_hold(m, col, rh, left=(0.27, 0.46, 0.06), sh=0.235, w=0.105, trim=None, hand=SKIN, hand_s=0.11):
    a1, a2 = (-sh, 0.70, 0.0), (sh, 0.70, 0.0)
    arm(m, -1, a1, rh, col, hand=hand, w=w, hand_s=hand_s)
    arm(m, 1, a2, left, col, hand=hand, w=w, hand_s=hand_s)
    if trim:
        cuff(m, a1, rh, trim, w=w + 0.015)
        cuff(m, a2, left, trim, w=w + 0.015)


def shotgun(m, x=-0.2, y=0.58, z0=0.06, body=DSTEEL, barrel=DSTEEL, stock=WOOD, thick=1.0, double=False,
            ring=None, tip=None, brass=None, length=0.2):
    """Chunky toy shotgun along +Z with a wide muzzle. Returns the muzzle z."""
    m.box((x, y - 0.03, z0 + 0.04), (0.075, 0.13, 0.14), stock)
    m.box((x, y, z0 + 0.20), (0.11 * thick, 0.13 * thick, 0.26), body, bevel=0.01)
    m.box((x, y - 0.08, z0 + 0.38), (0.1 * thick, 0.06, 0.14), stock)  # pump
    zb = z0 + 0.36 + length / 2
    if double:
        for sx in (-1, 1):
            m.box((x + sx * 0.032 * thick, y + 0.005, zb), (0.06 * thick, 0.075 * thick, length), barrel)
    else:
        m.box((x, y + 0.005, zb), (0.085 * thick, 0.085 * thick, length), barrel)
    zm = z0 + 0.36 + length + 0.02
    m.box((x, y + 0.005, zm), (0.16 * thick, 0.125 * thick, 0.06), shade(barrel, 0.75))  # wide muzzle
    if ring:
        m.box((x, y + 0.005, zm - 0.045), (0.18 * thick, 0.145 * thick, 0.03), ring)
    if tip:
        for sx in ((-1, 1) if double else (0,)):
            m.box((x + sx * 0.032 * thick, y + 0.005, zm + 0.03), (0.05, 0.05, 0.025), tip)
    if brass:
        m.box((x, y + 0.075, z0 + 0.2), (0.05, 0.03, 0.16), brass)
    return zm + 0.03


def goggles_hat(m, y=1.30, z=0.1, lens="#CFE9F2", strap=DSTEEL):
    """Goggles pushed up on top of a hat."""
    for sx in (-1, 1):
        m.box((sx * 0.1, y, z), (0.13, 0.095, 0.05), strap)
        m.box((sx * 0.1, y + 0.012, z + 0.03), (0.095, 0.065, 0.02), lens)


def apron(m, col, trim=None, w=0.36, y0=0.14, y1=0.5, z=0.145, tw=None):
    m.box((0, (y0 + y1) / 2, z), (w, y1 - y0, 0.04), col, bevel=0.012)
    if trim:
        m.box((0, y0 + 0.012, z + 0.006), (w + 0.02, 0.026, 0.046), trim)


def robe(m, col, y0=0.14, y1=0.78, bw=0.5, bd=0.36, tw=0.4, td=0.28, trim=None, hem=0.045):
    m.frustum((0, y0, 0), (bw, bd), (tw, td), y1 - y0, col)
    if trim:
        m.box((0, y0 + hem / 2, 0), (bw + 0.012, hem, bd + 0.012), trim)


def feet(m, col, w=1.0, y=0.05):
    for sx in (-1, 1):
        m.box((sx * 0.095 * w, y, 0.03), (0.15 * w, 0.10, 0.22), col)


def twig(m, a, b, col, w=0.04):
    m.limb(a, b, w, col)


# ================================================================================ ENGINEER
def engineer_common():
    m = Model("engineer_common")
    legs(m, TEAL, DSTEEL, w=0.86)
    torso(m, TEAL, w=0.92, belt=BRASS)
    m.box((0, 0.56, 0.137), (0.3, 0.2, 0.02), shade(TEAL, 0.82))  # bib pocket
    for sx in (-1, 1):  # overall straps
        m.box((sx * 0.1, 0.62, 0.135), (0.05, 0.3, 0.022), shade(TEAL, 0.7))
    m.box((0.14, 0.33, 0.14), (0.05, 0.2, 0.03), STEEL, rot=(0, 0, 10))  # wrench on belt
    m.box((0.14, 0.21, 0.14), (0.09, 0.07, 0.03), STEEL, bevel=0.01)
    m.box((0, 0.56, -0.19), (0.30, 0.30, 0.12), DSTEEL, bevel=0.02)  # backpack
    m.box((0, 0.66, -0.29), (0.20, 0.17, 0.12), BRASS, bevel=0.015)  # folded turret kit
    m.box((0, 0.70, -0.37), (0.05, 0.05, 0.10), DSTEEL)  # stub barrel
    head(m)
    helmet(m, BRASS, y=1.2, w=0.58, d=0.54, h=0.21, brim=False)
    m.box((0, 1.15, 0.268), (0.12, 0.07, 0.035), "#F6E7C8")  # flat lamp (NOT glowing)
    goggles_hat(m, y=1.31, z=-0.02)
    rh = (-0.2, 0.57, 0.2)
    arms_hold(m, TEAL, rh)
    z = shotgun(m)
    m.set_muzzle((-0.2, 0.585, z))
    m.fit(height=1.3)
    return m


def engineer_rare():
    m = Model("engineer_rare")
    legs(m, TEAL, DSTEEL, w=1.0)
    for sx in (-1, 1):  # knee plates
        m.box((sx * 0.095, 0.2, 0.08), (0.15, 0.1, 0.05), STEEL)
        m.box((sx * 0.095, 0.255, 0.082), (0.15, 0.02, 0.054), PUR)
    torso(m, TEAL, w=1.08, belt=BRASS)
    m.box((0, 0.56, 0.15), (0.38, 0.28, 0.05), STEEL)  # chest plate
    m.box((0, 0.69, 0.155), (0.38, 0.025, 0.056), PUR)
    m.box((0, 0.43, 0.155), (0.38, 0.025, 0.056), PUR)
    for sx in (-1, 1):  # shoulder plates
        m.box((sx * 0.275, 0.76, 0), (0.15, 0.09, 0.25), STEEL)
        m.box((sx * 0.275, 0.808, 0), (0.15, 0.02, 0.25), PUR)
    for i, sx in enumerate((-0.14, 0.0, 0.14)):  # tool belt gadgets
        m.box((sx, 0.31, 0.17), (0.07, 0.12, 0.045), (BRASS, STEEL, DSTEEL)[i], bevel=0.01)
    cog(m, (0.0, 0.25, 0.185), 0.035, BRASS, depth=0.03, teeth=6, tooth=0.03)
    m.box((0, 0.56, -0.2), (0.36, 0.34, 0.14), DSTEEL)  # bigger backpack
    m.box((0, 0.62, -0.285), (0.26, 0.16, 0.06), BRASS)
    for sx in (-1, 1):  # folded tripod legs sticking up behind the head
        m.limb((sx * 0.1, 0.62, -0.26), (sx * 0.16, 1.1, -0.3), 0.05, STEEL)
    m.box((0, 1.12, -0.3), (0.22, 0.06, 0.06), STEEL)
    for sx in (-1, 1):
        m.box((sx * 0.13, 0.7, -0.275), (0.045, 0.045, 0.03), GPUR)  # glow lights
    head(m)
    helmet(m, STEEL, y=1.2, w=0.6, d=0.56, h=0.22, brim=False)
    m.box((0, 1.325, 0.0), (0.06, 0.02, 0.44), PUR)  # stripe
    m.box((0, 1.27, 0.255), (0.46, 0.04, 0.12), DSTEEL, rot=(-30, 0, 0))  # flip-down visor frame (up)
    m.box((0, 1.285, 0.3), (0.40, 0.09, 0.02), "#CFE9F2", rot=(-30, 0, 0))
    rh = (-0.2, 0.57, 0.2)
    arms_hold(m, TEAL, rh, sh=0.25, trim=PUR)
    z = shotgun(m, body=STEEL_D, barrel=DSTEEL, thick=1.3, ring=GPUR, brass=BRASS)
    m.set_muzzle((-0.2, 0.585, z))
    m.fit(height=1.3)
    return m


def engineer_super_rare():
    m = Model("engineer_super_rare")
    legs(m, TEAL, DSTEEL, w=1.05)
    for sx in (-1, 1):  # knee guards
        m.box((sx * 0.1, 0.2, 0.085), (0.16, 0.11, 0.06), DSTEEL, bevel=0.015)
        m.box((sx * 0.1, 0.26, 0.088), (0.16, 0.022, 0.064), BLU)
    torso(m, TEAL, w=1.15, belt=BRASS)
    m.box((0, 0.57, 0.15), (0.42, 0.3, 0.055), DSTEEL, bevel=0.02)  # chest plate
    m.box((0, 0.715, 0.156), (0.42, 0.03, 0.062), BLU)
    m.box((0, 0.57, 0.185), (0.1, 0.12, 0.02), GBLU)  # glow chest core
    apron(m, shade(TEAL, 0.8), BLU, w=0.42, y0=0.12, y1=0.42, z=0.15)  # wide tool apron
    for sx in (-1, 1):
        m.box((sx * 0.29, 0.77, 0), (0.16, 0.1, 0.26), DSTEEL, bevel=0.02)  # pauldron
        m.box((sx * 0.29, 0.825, 0), (0.16, 0.022, 0.26), BLU)
    m.limb((0.3, 0.8, 0.0), (0.34, 1.0, 0.1), 0.05, STEEL)  # mechanical toolarm on the left shoulder
    cog(m, (0.34, 1.02, 0.12), 0.06, BRASS, depth=0.05, teeth=6, tooth=0.04)
    m.box((0, 0.57, -0.21), (0.42, 0.40, 0.16), DSTEEL, bevel=0.02)  # big backpack
    m.box((0, 0.57, -0.305), (0.3, 0.2, 0.03), BRASS)
    m.box((0, 0.84, -0.22), (0.30, 0.14, 0.12), STEEL_D, bevel=0.015)  # folded double-leg turret on top
    for sx in (-1, 1):
        m.limb((sx * 0.1, 0.84, -0.26), (sx * 0.16, 1.12, -0.33), 0.05, STEEL)
    m.box((0, 0.9, -0.14), (0.05, 0.05, 0.2), STEEL)
    m.box((0, 0.845, -0.1), (0.07, 0.07, 0.03), GBLU)  # glowing blue lens
    head(m)
    m.box((0, 1.2, 0), (0.6, 0.24, 0.56), DSTEEL, bevel=0.03)  # full helmet
    for sx in (-1, 1):
        m.box((sx * 0.3, 1.02, 0.0), (0.06, 0.32, 0.5), DSTEEL)  # cheek guards
    m.box((0, 1.325, 0), (0.07, 0.03, 0.42), BLU)
    m.box((0, 1.08, 0.255), (0.4, 0.13, 0.03), GBLU)  # glowing blue visor
    m.limb((0.12, 1.31, -0.1), (0.14, 1.46, -0.1), 0.03, STEEL)  # antenna
    m.box((0.14, 1.47, -0.1), (0.05, 0.04, 0.05), GBLU)
    rh = (-0.2, 0.57, 0.2)
    arms_hold(m, TEAL, rh, sh=0.265, w=0.115, trim=BLU)
    z = shotgun(m, body=DSTEEL, barrel=STEEL_D, thick=1.35, double=True, tip=GBLU, brass=BRASS, length=0.24)
    m.set_muzzle((-0.2, 0.585, z))
    m.fit(height=1.3)
    return m


def engineer_legend():
    m = Model("engineer_legend")
    legs(m, IVORY, GOLD_D, w=1.1)
    for sx in (-1, 1):
        m.box((sx * 0.105, 0.2, 0.09), (0.17, 0.11, 0.06), GOLD, bevel=0.015)
    torso(m, TEAL, w=1.2, belt=GOLD)
    m.frustum((0, 0.12, 0), (0.62, 0.4), (0.46, 0.3), 0.62, TEAL)  # long teal coat
    m.box((0, 0.3, 0.17), (0.2, 0.36, 0.03), IVORY)  # ivory front panel
    m.box((0, 0.13, 0), (0.64, 0.05, 0.42), GOLD)  # gold hem
    m.box((0, 0.55, 0.155), (0.46, 0.34, 0.05), TEAL, bevel=0.02)  # teal chest panel
    m.box((0, 0.74, 0.157), (0.48, 0.03, 0.06), GOLD)
    cog(m, (0.0, 0.57, 0.19), 0.085, "G:#FFF3DC", depth=0.03, teeth=6, tooth=0.05)  # glow chest cog
    apron(m, IVORY, GOLD, w=0.4, y0=0.1, y1=0.4, z=0.2)  # wide gold-bordered apron
    for sx in (-1, 1):
        m.box((sx * 0.1, 0.27, 0.225), (0.025, 0.3, 0.01), GOLD)
    for sx in (-1, 1):  # big round gold pauldrons
        m.ball((sx * 0.31, 0.77, 0), 0.14, GOLD, seg=8, rings=3, scale=(1.0, 0.7, 1.05))
        m.box((sx * 0.31, 0.68, 0), (0.2, 0.03, 0.22), GOLD_D)
    # large back-mounted turret rig
    m.box((0, 0.56, -0.2), (0.44, 0.42, 0.18), BRASS, bevel=0.025)
    m.box((0, 0.56, -0.3), (0.34, 0.3, 0.03), GOLD)
    for sx in (-1, 1):
        m.cyl((sx * 0.14, 0.9, -0.24), 0.035, 0.34, BRASS, sides=6)  # brass pipes
    m.box((0, 0.94, -0.24), (0.3, 0.12, 0.2), GOLD, bevel=0.02)  # turret head
    m.box((0, 0.95, -0.02), (0.07, 0.07, 0.38), GOLD)  # gold barrel
    m.box((0, 0.95, 0.18), (0.11, 0.11, 0.05), GOLD_D)
    m.box((0, 0.94, -0.12), (0.12, 0.09, 0.03), "G:#FFF3DC")  # warm glowing core
    for sx in (-1, 1):  # two small gold tool arms
        m.limb((sx * 0.2, 0.7, -0.3), (sx * 0.42, 0.95, -0.3), 0.045, GOLD)
        m.box((sx * 0.44, 0.97, -0.3), (0.09, 0.07, 0.05), BRASS)
    head(m)
    m.box((0, 1.19, 0), (0.6, 0.24, 0.56), BRASS, bevel=0.03)  # tall brass-gold helmet
    m.box((0, 1.31, 0), (0.62, 0.05, 0.58), GOLD)
    m.box((0, 1.075, 0.258), (0.42, 0.12, 0.03), "G:#FFF3DC")  # warm glowing visor
    cog(m, (0, 1.43, 0.0), 0.1, GOLD, depth=0.07, teeth=8, tooth=0.06)  # cog crest
    m.box((0, 1.34, 0), (0.05, 0.06, 0.05), GOLD)  # post
    rh = (-0.2, 0.57, 0.2)
    arms_hold(m, TEAL, rh, sh=0.3, w=0.125, trim=GOLD)
    z = shotgun(m, body=GOLD_D, barrel=GOLD, stock=BRASS, thick=1.45, double=True, tip=GWARM, ring=GOLD, length=0.26)
    m.set_muzzle((-0.2, 0.585, z))
    m.fit(height=1.3)
    return m


# ================================================================================== DRUID
def druid_common():
    m = Model("druid_common")
    feet(m, BARK, w=0.9)
    robe(m, BARK, y0=0.14, y1=0.78, bw=0.46, bd=0.34, tw=0.36, td=0.26)
    m.box((0, 0.4, 0), (0.4, 0.05, 0.3), WOOD_L)  # rope belt
    head(m)
    for k, a in enumerate((-30, 0, 30)):  # three plain leaf blocks
        leaf(m, (k * 0.13 - 0.13, 1.25 + (0.015 if a == 0 else 0), 0.02), 0.2, LEAF, rot=(0, 0, -a))
    m.box((0, 1.17, 0.0), (0.54, 0.05, 0.5), BARK)  # head band
    a, b = (SX, 0.28, -0.04), (SX, 0.98, 0.5)
    staff(m, a, b, WOOD_L)
    m.ball((SX, 1.02, 0.54), 0.065, LEAF, seg=6, rings=2)  # plain green bulb
    rh = hold_pt(a, b, 0.2)
    arms_hold(m, BARK, rh)
    m.set_muzzle((SX, 1.02, 0.6))
    m.fit(height=1.3)
    return m


def druid_rare():
    m = Model("druid_rare")
    feet(m, BARK, w=1.0)
    robe(m, BARK, y0=0.14, y1=0.78, bw=0.52, bd=0.38, tw=0.42, td=0.3, trim=PUR)
    m.box((0, 0.4, 0), (0.44, 0.05, 0.33), MOSS)  # vine belt
    for sx in (-1, 1):  # bark-plate shoulder pads
        m.box((sx * 0.27, 0.78, 0), (0.15, 0.09, 0.25), shade(BARK, 0.8), bevel=0.02)
        m.box((sx * 0.27, 0.828, 0), (0.15, 0.02, 0.25), PUR)
    for k, (x, y, z) in enumerate(((0.29, 0.86, 0.04), (0.33, 0.87, -0.04), (0.26, 0.87, -0.05))):  # mushrooms
        m.box((x, y - 0.02, z), (0.03, 0.05, 0.03), IVORY)
        m.box((x, y + 0.02, z), (0.07, 0.035, 0.07), "#C8453B", bevel=0.01)
    head(m)
    hood(m, BARK)  # hood
    for sx in (-1, 1):  # two short twig antlers
        twig(m, (sx * 0.17, 1.28, 0), (sx * 0.24, 1.46, 0.0), shade(BARK, 0.7))
        twig(m, (sx * 0.22, 1.4, 0), (sx * 0.34, 1.46, 0.0), shade(BARK, 0.7), w=0.03)
    for k in range(5):  # ring of leaf blocks
        t = -0.24 + k * 0.12
        leaf(m, (t, 1.255, 0.2), 0.14, LEAF, rot=(0, 0, 0))
    a, b = (SX, 0.26, -0.06), (SX, 1.02, 0.5)
    staff(m, a, b, shade(WOOD_L, 0.85), w=0.07)
    for sx in (-1, 1):  # root cage
        m.limb((SX + sx * 0.05, 1.0, 0.52), (SX + sx * 0.07, 1.16, 0.56), 0.03, BARK)
    m.ball((SX, 1.1, 0.56), 0.075, GPUR, seg=6, rings=2)  # glowing purple seed
    m.box((SX, 0.98, 0.5), (0.13, 0.03, 0.13), BARK)
    rh = hold_pt(a, b, 0.2)
    arms_hold(m, BARK, rh, sh=0.26, trim=PUR)
    m.set_muzzle((SX, 1.1, 0.64))
    m.fit(height=1.3)
    return m


def druid_super_rare():
    m = Model("druid_super_rare")
    feet(m, BARK, w=1.05)
    m.frustum((0, 0.1, 0), (0.62, 0.42), (0.46, 0.32), 0.68, MOSS)  # long moss-green coat
    m.frustum((0, 0.1, 0.0), (0.4, 0.44), (0.3, 0.34), 0.66, BARK)
    m.box((0, 0.11, 0), (0.64, 0.045, 0.44), BLU)  # blue hem
    m.box((0, 0.4, 0), (0.48, 0.05, 0.36), WOOD_L)
    # cape of stacked leaf blocks
    for k in range(3):
        m.box((0, 0.7 - k * 0.2, -0.24 - 0.01 * k), (0.5 - k * 0.04, 0.17, 0.05), (MOSS, LEAF, MOSS)[k], bevel=0.012)
    for sx in (-1, 1):  # round bark pauldrons with moss tufts
        m.ball((sx * 0.3, 0.78, 0), 0.13, BARK, seg=8, rings=3, scale=(1.0, 0.75, 1.0))
        m.box((sx * 0.3, 0.87, 0), (0.1, 0.06, 0.1), MOSS)
    m.box((0, 0.6, 0.16), (0.1, 0.12, 0.04), GBLU, rot=(0, 0, 45))  # blue seed pendant
    head(m)
    m.box((0, 1.17, 0), (0.56, 0.06, 0.52), BARK)
    # antler crown of six chunky branches
    for sx in (-1, 1):
        twig(m, (sx * 0.15, 1.2, 0), (sx * 0.2, 1.5, 0), BARK, w=0.05)
        twig(m, (sx * 0.19, 1.34, 0), (sx * 0.36, 1.46, 0), BARK, w=0.04)
        twig(m, (sx * 0.2, 1.48, 0), (sx * 0.1, 1.6, 0), BARK, w=0.04)
        m.box((sx * 0.37, 1.48, 0), (0.07, 0.07, 0.05), GBLU)  # glowing buds
    m.box((0, 1.66, 0), (0.07, 0.07, 0.05), GBLU)
    twig(m, (0, 1.2, 0), (0, 1.62, 0), BARK, w=0.05)
    a, b = (SX, 0.22, -0.08), (SX, 1.04, 0.5)
    staff(m, a, b, BARK, w=0.075)
    twig(m, (SX - 0.08, 0.6, 0.2), (SX, 0.9, 0.46), MOSS, w=0.035)  # twisted root
    for k in range(5):  # blue flower head
        ang = 72 * k
        m.box((SX + math.cos(math.radians(ang)) * 0.1, 1.1 + math.sin(math.radians(ang)) * 0.1, 0.56),
              (0.09, 0.09, 0.05), GBLU, rot=(0, 0, ang))
    m.box((SX, 1.1, 0.56), (0.08, 0.08, 0.07), "#F6E7C8")
    rh = hold_pt(a, b, 0.2)
    arms_hold(m, BARK, rh, sh=0.285, w=0.115, trim=BLU)
    m.set_muzzle((SX, 1.1, 0.64))
    m.fit(height=1.3)
    return m


def druid_legend():
    m = Model("druid_legend")
    feet(m, GOLD_D, w=1.1)
    m.frustum((0, 0.08, 0), (0.7, 0.46), (0.5, 0.34), 0.72, MOSS)  # deep green robe
    m.frustum((0, 0.08, 0.0), (0.4, 0.48), (0.3, 0.36), 0.72, BARK)
    m.box((0, 0.09, 0), (0.72, 0.05, 0.48), GOLD)
    for k, (x, y) in enumerate(((-0.2, 0.3), (0.18, 0.22), (-0.1, 0.18), (0.22, 0.38))):  # leaf blocks on robe
        leaf(m, (x, y, 0.24), 0.14, LEAF, rot=(0, 0, 20 * (k - 2)))
    m.box((0, 0.42, 0), (0.5, 0.05, 0.38), GOLD)
    # wide leaf cape with thick gold border
    m.box((0, 0.58, -0.25), (0.66, 0.56, 0.05), MOSS, bevel=0.015)
    m.box((0, 0.3, -0.255), (0.68, 0.05, 0.055), GOLD)
    for sx in (-1, 1):
        m.box((sx * 0.33, 0.58, -0.255), (0.05, 0.58, 0.055), GOLD)
    for k in range(4):
        leaf(m, (-0.2 + k * 0.133, 0.5 + 0.06 * (k % 2), -0.285), 0.17, LEAF, rot=(0, 0, 0))
    for sx in (-1, 1):  # round gold-capped bark pauldrons with sprouts
        m.ball((sx * 0.33, 0.78, 0), 0.15, BARK, seg=8, rings=3, scale=(1.0, 0.75, 1.0))
        m.box((sx * 0.33, 0.87, 0), (0.2, 0.04, 0.2), GOLD)
        m.box((sx * 0.33, 0.93, 0), (0.035, 0.09, 0.035), MOSS)
        leaf(m, (sx * 0.33, 0.99, 0), 0.08, LEAF)
    m.box((0, 0.62, 0.19), (0.1, 0.13, 0.04), "G:#FFF3DC", rot=(0, 0, 45))  # glowing seed gem
    m.box((0, 0.73, 0.185), (0.34, 0.05, 0.05), GOLD)  # collar
    head(m)
    m.box((0, 1.17, 0), (0.56, 0.06, 0.52), GOLD)
    m.box((0, 0.97, 0.245), (0.36, 0.17, 0.03), IVORY)  # ivory bark mask half-cover
    for sx in (-1, 1):
        m.box((sx * 0.12, 1.0, 0.262), (0.07, 0.07, 0.02), EYE)
    # tall branching crown of 5+ branches with golden leaf blocks
    for k, sx in enumerate((-0.2, -0.1, 0.0, 0.1, 0.2)):
        top = 1.5 + (0.12 if k == 2 else 0.06 if k in (1, 3) else 0.0)
        twig(m, (sx * 0.8, 1.2, 0), (sx * 1.3, top, 0), BARK, w=0.05)
        leaf(m, (sx * 1.3, top + 0.06, 0), 0.15, GOLD, rot=(0, 0, -sx * 80))
    twig(m, (-0.2, 1.38, 0), (-0.34, 1.46, 0), BARK, w=0.035)
    twig(m, (0.2, 1.38, 0), (0.34, 1.46, 0), BARK, w=0.035)
    leaf(m, (-0.36, 1.5, 0), 0.12, GOLD, rot=(0, 0, 30))
    leaf(m, (0.36, 1.5, 0), 0.12, GOLD, rot=(0, 0, -30))
    a, b = (SX, 0.2, -0.1), (SX, 1.06, 0.5)
    staff(m, a, b, BARK, w=0.085)
    for k in range(3):  # root wraps
        m.box((SX, 0.46 + 0.17 * k, 0.1 + 0.07 * k), (0.12, 0.04, 0.12), MOSS)
    m.ball((SX, 1.14, 0.57), 0.1, "G:#FFF3DC", seg=6, rings=3)  # warm orb
    for k in range(6):  # ring of golden leaves
        ang = 60 * k
        leaf(m, (SX + math.cos(math.radians(ang)) * 0.16, 1.14 + math.sin(math.radians(ang)) * 0.16, 0.57), 0.12, GOLD,
             rot=(0, 0, ang))
    rh = hold_pt(a, b, 0.2)
    arms_hold(m, MOSS, rh, sh=0.32, w=0.125, trim=GOLD)
    m.set_muzzle((SX, 1.14, 0.68))
    m.fit(height=1.3)
    return m


# ============================================================================== NECROMANCER
def neck_face(m, y=0.95, glow=None):
    """Pale face with big dark eye sockets."""
    head(m, skin=PALE, eyes=SOCK, eye_size=(0.1, 0.12), y=y)
    if glow:
        for sx in (-1, 1):
            m.box((sx * 0.12, y + 0.03, 0.238), (0.055, 0.07, 0.014), glow)


def necromancer_common():
    m = Model("necromancer_common")
    feet(m, VOID, w=0.85)
    robe(m, CHAR, y0=0.14, y1=0.78, bw=0.42, bd=0.3, tw=0.34, td=0.24)
    m.box((0, 0.4, 0), (0.36, 0.04, 0.27), VOID)
    m.box((0, 0.6, 0.12), (0.11, 0.1, 0.02), BONE, bevel=0.01)  # skull badge
    for sx in (-1, 1):
        m.box((sx * 0.026, 0.605, 0.132), (0.025, 0.03, 0.01), SOCK)
    neck_face(m)
    hood(m, CHAR)
    a, b = (SX, 0.28, -0.04), (SX, 0.96, 0.46)
    staff(m, a, b, WOOD, w=0.05)
    skull(m, (SX, 1.0, 0.5), 0.14, BONE, SOCK, None, jaw=False)
    rh = hold_pt(a, b, 0.2)
    arms_hold(m, CHAR, rh, sh=0.21, w=0.09, hand=PALE, hand_s=0.1)
    m.set_muzzle((SX, 1.0, 0.6))
    m.fit(height=1.3)
    return m


def necromancer_rare():
    m = Model("necromancer_rare")
    feet(m, VOID, w=0.95)
    robe(m, CHAR, y0=0.14, y1=0.78, bw=0.48, bd=0.34, tw=0.38, td=0.27, trim=PUR)
    for k in range(4):  # tattered hem spikes
        m.box((-0.18 + k * 0.12, 0.13, 0.17), (0.07, 0.07, 0.04), CHAR, rot=(0, 0, 45))
    m.box((0, 0.4, 0), (0.4, 0.05, 0.3), VOID)
    skull(m, (0, 0.4, 0.16), 0.1, BONE, SOCK, None, jaw=False)  # skull buckle
    for sx in (-1, 1):  # spiky rib-bone shoulder pads
        m.box((sx * 0.26, 0.77, 0), (0.15, 0.07, 0.22), BONE, bevel=0.015)
        for k, z in enumerate((-0.07, 0.0, 0.07)):
            m.pyramid((sx * 0.3, 0.8, z), (0.06, 0.06), 0.13, BONE, rot=(0, 0, -sx * 35))
        m.box((sx * 0.26, 0.81, 0), (0.15, 0.015, 0.22), PUR)
    neck_face(m)
    hood(m, CHAR)
    m.box((0, 1.11, 0.255), (0.5, 0.05, 0.05), BONE)  # bone brow ridge
    a, b = (SX, 0.26, -0.06), (SX, 1.0, 0.48)
    staff(m, a, b, BONE, w=0.065)
    skull(m, (SX, 1.06, 0.52), 0.17, BONE, SOCK, GPUR, jaw=True)
    m.pyramid((SX, 1.17, 0.52), (0.1, 0.1), 0.17, GPUR)  # purple flame
    rh = hold_pt(a, b, 0.2)
    arms_hold(m, CHAR, rh, sh=0.24, w=0.1, trim=PUR, hand=PALE, hand_s=0.105)
    m.set_muzzle((SX, 1.06, 0.64))
    m.fit(height=1.3)
    return m


def necromancer_super_rare():
    m = Model("necromancer_super_rare")
    feet(m, VOID, w=1.0)
    robe(m, CHAR, y0=0.12, y1=0.78, bw=0.52, bd=0.36, tw=0.4, td=0.28, trim=BLU)
    for k in range(4):
        m.box((-0.18 + k * 0.12, 0.11, 0.18), (0.08, 0.08, 0.04), CHAR, rot=(0, 0, 45))
    m.box((0, 0.57, 0.15), (0.3, 0.3, 0.04), BONE, bevel=0.015)  # ribcage chest plate
    for k in range(3):
        m.box((0, 0.5 + 0.08 * k, 0.175), (0.3, 0.03, 0.02), CHAR)
    m.box((0, 0.57, 0.175), (0.04, 0.3, 0.02), CHAR)
    m.box((0, 0.74, 0.155), (0.3, 0.022, 0.05), BLU)
    # tattered cape of stacked cloth blocks
    for k in range(3):
        m.box((0, 0.7 - k * 0.2, -0.22 - 0.012 * k), (0.46 - 0.03 * k, 0.17, 0.05), (CHAR, VOID, CHAR)[k], bevel=0.012)
    for sx in (-1, 1):  # belt skulls on short posts with blue flames
        m.box((sx * 0.27, 0.4, 0.04), (0.04, 0.04, 0.1), BONE)
        skull(m, (sx * 0.31, 0.42, 0.13), 0.12, BONE, SOCK, None, jaw=False)
        m.pyramid((sx * 0.31, 0.485, 0.13), (0.07, 0.07), 0.11, GBLU)
    m.box((0, 0.4, 0), (0.44, 0.05, 0.32), VOID)
    neck_face(m)
    m.box((0, 1.2, 0), (0.62, 0.26, 0.58), BONE, bevel=0.04)  # horned skull helmet
    for sx in (-1, 1):
        m.box((sx * 0.3, 1.05, 0), (0.06, 0.3, 0.5), BONE)
    m.box((0, 1.0, 0.27), (0.36, 0.05, 0.03), SOCK)  # helmet mouth slit
    for sx in (-1, 1):
        m.box((sx * 0.14, 1.12, 0.285), (0.15, 0.12, 0.02), SOCK)
        m.box((sx * 0.14, 1.12, 0.296), (0.1, 0.07, 0.015), GBLU)  # blue glow sockets
        m.limb((sx * 0.25, 1.3, 0), (sx * 0.38, 1.46, 0.02), 0.07, BONE)  # big curved horns
        m.limb((sx * 0.38, 1.46, 0.02), (sx * 0.3, 1.6, 0.04), 0.05, BONE)
    a, b = (SX, 0.22, -0.08), (SX, 1.06, 0.5)
    staff(m, a, b, BONE, w=0.07)
    skull(m, (SX, 1.14, 0.54), 0.21, BONE, SOCK, GBLU, jaw=True)
    m.pyramid((SX, 1.27, 0.54), (0.13, 0.13), 0.2, GBLU)  # soul flame
    rh = hold_pt(a, b, 0.2)
    arms_hold(m, CHAR, rh, sh=0.265, w=0.11, trim=BLU, hand=PALE, hand_s=0.11)
    m.set_muzzle((SX, 1.14, 0.68))
    m.fit(height=1.3)
    return m


def necromancer_legend():
    m = Model("necromancer_legend")
    feet(m, GOLD_D, w=1.1)
    m.frustum((0, 0.08, 0), (0.64, 0.42), (0.46, 0.32), 0.72, CHAR)  # charcoal-and-ivory robe
    m.box((0, 0.38, 0.18), (0.18, 0.6, 0.05), IVORY)
    m.box((0, 0.09, 0), (0.66, 0.05, 0.44), GOLD)
    for k in range(5):
        m.box((-0.24 + k * 0.12, 0.08, 0.2), (0.08, 0.08, 0.04), GOLD, rot=(0, 0, 45))
    m.box((0, 0.74, 0.0), (0.44, 0.05, 0.32), GOLD)  # collar
    m.box((0, 0.57, 0.155), (0.34, 0.32, 0.05), BONE, bevel=0.015)  # gold-edged ribcage armor
    for k in range(3):
        m.box((0, 0.5 + 0.08 * k, 0.18), (0.34, 0.03, 0.02), CHAR)
    for sx in (-1, 1):
        m.box((sx * 0.18, 0.57, 0.18), (0.025, 0.32, 0.02), GOLD)
    m.box((0, 0.57, 0.19), (0.09, 0.12, 0.03), "G:#FFF3DC", rot=(0, 0, 45))  # soul gem
    # long tattered cape with thick gold border
    m.box((0, 0.55, -0.25), (0.68, 0.6, 0.05), CHAR, bevel=0.015)
    m.box((0, 0.25, -0.255), (0.7, 0.05, 0.055), GOLD)
    for sx in (-1, 1):
        m.box((sx * 0.345, 0.55, -0.255), (0.05, 0.62, 0.055), GOLD)
    for k in range(5):
        m.pyramid((-0.26 + k * 0.13, 0.22, -0.26), (0.1, 0.06), 0.1, CHAR, rot=(180, 0, 0))
    for sx in (-1, 1):  # big round gold skull pauldrons
        m.ball((sx * 0.33, 0.78, 0), 0.15, GOLD, seg=8, rings=3, scale=(1.0, 0.75, 1.0))
        skull(m, (sx * 0.4, 0.8, 0.07), 0.12, BONE, SOCK, None, jaw=False)
    m.box((0, 0.4, 0), (0.48, 0.05, 0.34), GOLD)
    neck_face(m)
    m.box((0, 1.17, 0), (0.58, 0.07, 0.54), GOLD)  # bone-and-gold spiked crown
    for k, x in enumerate((-0.24, -0.12, 0.0, 0.12, 0.24)):
        h = 0.34 if k == 2 else 0.26 if k in (1, 3) else 0.2
        m.pyramid((x, 1.2, 0.0), (0.1, 0.1), h, BONE if k % 2 == 0 else GOLD)
    for sx in (-1, 1):
        m.pyramid((sx * 0.26, 1.2, 0.2), (0.09, 0.09), 0.18, GOLD)
        m.pyramid((sx * 0.26, 1.2, -0.2), (0.09, 0.09), 0.18, GOLD)
    m.box((0, 1.11, 0.255), (0.5, 0.05, 0.05), BONE)
    a, b = (SX, 0.18, -0.1), (SX, 1.06, 0.5)
    staff(m, a, b, BONE, w=0.08)
    for k in range(3):
        m.box((SX, 0.46 + 0.17 * k, 0.1 + 0.07 * k), (0.12, 0.04, 0.12), GOLD)
    skull(m, (SX, 1.15, 0.55), 0.24, BONE, SOCK, GWARM, jaw=True)  # gold-banded skull
    m.box((SX, 1.2, 0.55), (0.26, 0.04, 0.24), GOLD)
    m.ball((SX, 1.34, 0.56), 0.1, "G:#FFF3DC", seg=6, rings=3)  # warm soul orb
    for sx in (-1, 1):
        m.pyramid((SX + sx * 0.13, 1.25, 0.56), (0.07, 0.07), 0.14, GOLD, rot=(0, 0, -sx * 20))
    rh = hold_pt(a, b, 0.2)
    arms_hold(m, CHAR, rh, sh=0.32, w=0.125, trim=GOLD, hand=PALE, hand_s=0.115)
    m.set_muzzle((SX, 1.34, 0.68))
    m.fit(height=1.3)
    return m


RANK4_UNITS = (engineer_common, engineer_rare, engineer_super_rare, engineer_legend,
               druid_common, druid_rare, druid_super_rare, druid_legend,
               necromancer_common, necromancer_rare, necromancer_super_rare, necromancer_legend)
