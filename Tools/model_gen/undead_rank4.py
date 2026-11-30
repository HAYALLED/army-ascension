"""Asset brief #11, batch C: undead skeleton versions of the Common-rank model of every unit line (15 models).

Each undead re-runs the Common builder of its line (same silhouette, pose, gear, weapon, Muzzle), with the shared
helpers patched so that every unit gets: a bone skull face with green glowing eyes, bone forearms and shins, a faded
ragged cloth hem, a few ribs on the chest, and a recolored palette:
    skin / hands -> bone, cloth -> 40 % desaturated and darker, metal / guns -> dull rusty steel, glow -> only the eyes.
New file only: nothing in the older generators is edited (the helpers are patched at run time and restored afterwards).
"""
import colorsys
from contextlib import contextmanager

from glbkit import hex2rgb
import units
import units_rank
import units_rank2
import units_rank3
import units_rank4

BONE, SOCK, TOOTH = "#E8E2CC", "#17151F", "#F4F0E0"
EYE_GLOW = "G:#7CFF6B"
RUST = (0x7C, 0x87, 0x94)      # dull rusty steel
RUST_TINT = (0x8B, 0x5E, 0x3C)
AGED = "#CFC9B4"               # aged white
MODS = (units, units_rank, units_rank2, units_rank3, units_rank4)
_O = {"arm": units.arm, "legs": units.legs, "torso": units.torso, "head": units.head}
_LV = [0]  # detail level: 0 = everything, 3 = the bare minimum (used to stay inside the triangle budget)


def _lerp(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


# ------------------------------------------------------------------------------------ patched helpers
def _head(m, skin=None, eyes=None, angry=False, brow=None, fangs=False, grin=False, eye_size=(0.06, 0.08),
          y=0.95, hw=0.5, hh=0.38, hd=0.46):
    """Skull instead of a face: same head box, dark sockets with green glowing eyes, nose hole, teeth."""
    m.box((0, y, 0), (hw, hh, hd), "@BONE", bevel=0.05)
    zf = hd / 2 + 0.005
    for sx in (-1, 1):
        m.box((sx * 0.12, y + 0.03, zf), (0.115, 0.125, 0.024), "@SOCK")
        m.box((sx * 0.12, y + 0.03, zf + 0.011), (0.055, 0.07, 0.02), EYE_GLOW)
    m.box((0, y - 0.05, zf), (0.04, 0.055, 0.022), "@SOCK")
    m.box((0, y - 0.125, zf), (0.25, 0.055, 0.02), "@SOCK")
    teeth = (-0.075, -0.025, 0.025, 0.075) if _LV[0] == 0 else (-0.04, 0.04) if _LV[0] == 1 else ()
    for x in teeth:
        m.box((x, y - 0.125, zf + 0.011), (0.034, 0.045, 0.016), "@TOOTH")


def _arm(m, side, a, b, col, hand=units.SKIN, w=0.10, hand_s=0.11):
    _O["arm"](m, side, a, b, col, hand=hand, w=w, hand_s=hand_s)
    m.limb(_lerp(a, b, 0.5), _lerp(a, b, 0.86), w + 0.014, "@BONE")  # torn sleeve: bone forearm


def _legs(m, pants, boots, w=1.0, leg_h=0.30, spread=0.095, thick=0.13):
    _O["legs"](m, pants, boots, w=w, leg_h=leg_h, spread=spread, thick=thick)
    if _LV[0] >= 3:
        return
    for sx in (-1, 1):  # bone shins between the boots and the trousers
        m.box((sx * spread * w, 0.135, 0.0), (thick * w + 0.012, 0.07, 0.165), "@BONE")


def _hem(m, col, y, wide, front_z, back_z, n):
    xs = {4: (-0.15, -0.05, 0.05, 0.15), 3: (-0.12, 0.0, 0.12)}[n]
    for x in xs:
        for z in (front_z, back_z):
            m.pyramid((x * wide, y + 0.02, z), (0.075, 0.075), 0.085, "@CLOTH:" + col, rot=(180, 0, 0))


def _torso(m, col, w=1.0, d=0.26, y0=0.30, y1=0.76, belt=units.DARK, bev=0.04):
    _O["torso"](m, col, w=w, d=d, y0=y0, y1=y1, belt=belt, bev=bev)
    lv = _LV[0]
    zf = d / 2 + 0.008
    if lv <= 2:  # a few ribs on the chest
        ys = (y1 - 0.09, y1 - 0.17, y1 - 0.25) if lv <= 1 else (y1 - 0.12, y1 - 0.22)
        for y in ys:
            m.box((0, y, zf), (max(0.22, 0.25 * w), 0.034, 0.022), "@BONE")
        if lv == 0:
            m.box((0, (ys[0] + ys[-1]) / 2, zf), (0.034, ys[0] - ys[-1] + 0.04, 0.022), "@BONE")  # sternum
    if lv <= 1:
        _hem(m, col, y0, w, d / 2 - 0.01, -d / 2 + 0.01, 3)


def _robe4(m, col, y0=0.14, y1=0.78, bw=0.5, bd=0.36, tw=0.4, td=0.28, trim=None, hem=0.045):
    units_rank4_robe(m, col, y0=y0, y1=y1, bw=bw, bd=bd, tw=tw, td=td, trim=trim, hem=hem)
    if _LV[0] <= 1:
        _hem(m, col, y0, bw / 0.46, bd / 2 - 0.01, -bd / 2 + 0.01, 4 if _LV[0] == 0 else 3)


def _robe3(m, col, w, hem_trim=None, tall=0.32):
    units_rank3_robe(m, col, w, hem_trim=hem_trim, tall=tall)
    if _LV[0] <= 1:
        _hem(m, col, 0.12, 1.1 * w, 0.145, -0.145, 4 if _LV[0] == 0 else 3)


units_rank4_robe = units_rank4.robe
units_rank3_robe = units_rank3._robe_base
_WRAP = {"arm": _arm, "legs": _legs, "torso": _torso, "head": _head}


@contextmanager
def patched(level):
    """Swap the shared helpers in every generator module; always restore them."""
    _LV[0] = level
    saved = []
    for mod in MODS:
        for name, fn in _WRAP.items():
            if hasattr(mod, name):
                saved.append((mod, name, getattr(mod, name)))
                setattr(mod, name, fn)
    saved.append((units_rank4, "robe", units_rank4.robe))
    saved.append((units_rank3, "_robe_base", units_rank3._robe_base))
    units_rank4.robe, units_rank3._robe_base = _robe4, _robe3
    try:
        yield
    finally:
        for mod, name, fn in saved:
            setattr(mod, name, fn)


# ------------------------------------------------------------------------------------------- recolor
def _hex(r, g, b):
    return "#%02X%02X%02X" % tuple(max(0, min(255, int(round(c)))) for c in (r, g, b))


def recolor(c):
    """Original palette color -> undead palette color."""
    if c == "@BONE" or c in (units.SKIN, units_rank4.PALE):
        return BONE
    if c == "@SOCK":
        return SOCK
    if c == "@TOOTH":
        return TOOTH
    if c == EYE_GLOW:
        return EYE_GLOW
    if c.startswith("@CLOTH:"):
        return recolor(c[7:])
    if c.startswith("G:"):  # no glow except the eyes
        c = c[2:]
    if c == "TINT":
        return c
    r, g, b = (x / 255 for x in hex2rgb(c))
    h, s, v = colorsys.rgb_to_hsv(r, g, b)
    if v > 0.8 and s < 0.30:  # white / cream cloth: aged, not steel
        return AGED
    if s < 0.30:  # metal, guns, belts: dull rusty steel, keeping the original lightness
        f = min(1.3, max(0.45, v / 0.5))
        return _hex(*(RUST[i] * f * 0.8 + RUST_TINT[i] * f * 0.2 for i in range(3)))
    r, g, b = colorsys.hsv_to_rgb(h, s * 0.55, v * 0.8)  # cloth: 40 % desaturated and darker
    return _hex(r * 255, g * 255, b * 255)


# ------------------------------------------------------------------------------------------- builders
LINES = {  # line -> (Common-rank builder, source glb stem in Assets/Units)
    "rifleman": (units.rifleman, "rifleman"),
    "machine_gunner": (units.machine_gunner, "machine_gunner"),
    "sniper": (units.sniper, "sniper"),
    "rocket_soldier": (units.rocket_soldier, "rocket_soldier"),
    "medic": (units_rank2.medic_common, "medic_common"),
    "mortar": (units_rank.mortar_common, "mortar_common"),
    "weakener": (units_rank.weakener_common, "weakener_common"),
    "drummer": (units_rank.drummer_common, "drummer_common"),
    "blinder": (units_rank.blinder_common, "blinder_common"),
    "shield_knight": (units_rank.shield_knight_common, "shield_knight_common"),
    "daredevil": (units_rank3.daredevil_common, "daredevil_common"),
    "cleric": (units_rank3.cleric_common, "cleric_common"),
    "engineer": (units_rank4.engineer_common, "engineer_common"),
    "druid": (units_rank4.druid_common, "druid_common"),
    "necromancer": (units_rank4.necromancer_common, "necromancer_common"),
}
BUDGET = 600


def build(line):
    """Undead Model of a line: the richest detail level that stays inside the 600-triangle budget."""
    fn = LINES[line][0]
    for level in range(4):
        with patched(level):
            m = fn()
        m.parts = [(p, recolor(c)) for p, c in m.parts]
        m.name = f"undead_{line}"
        m.optimize = True
        if m.tri_count() <= BUDGET:
            m.level = level
            return m
    raise RuntimeError(f"{line}: {m.tri_count()} tris at the lowest detail level")


def undead_models():
    return [build(line) for line in LINES]
