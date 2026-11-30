class_name StatusSet
extends RefCounted
## Burn / Bleed / Poison stacks of one unit (Enemy or Soldier owns one as `status`).
##
## Every stack has its own timer. At the stack cap a new stack replaces the oldest one.
## Damage is dealt in chunks every TICK seconds (tick() returns the chunk), never per frame.
## Burn power = damage per second (25% of the hit that lit it); Bleed / Poison power = share of max HP per second.

enum Kind { BURN, BLEED, POISON }

const KIND_COUNT := 3
const NAMES: Array[String] = ["Burn", "Bleed", "Poison"]
const COLORS: Array[Color] = [Color(1.0, 0.55, 0.15), Color(0.9, 0.12, 0.18), Color(0.45, 0.9, 0.25)]
const MAX_STACKS: Array[int] = [8, 5, 4]
const SECONDS: Array[float] = [4.0, 5.0, 6.0]
## Burn: share of the source hit that burns per second, per stack.
const BURN_HIT_FRAC := 0.25
## Bleed / Poison: share of max HP lost per second, per stack.
const BLEED_MAX_HP_FRAC := 0.005
const POISON_MAX_HP_FRAC := 0.01
## Healing a poisoned unit receives is multiplied by this.
const POISON_HEAL_MULT := 0.5
## Mini bosses and bosses take this share of the damage over time.
const BOSS_DOT_MULT := 0.5
## Damage over time is dealt in chunks this often.
const TICK := 0.5

const DOT_STEP_X := 0.26

static var _dot_mesh: SphereMesh = null
static var _dot_mats: Array = []

## Per kind: Array of [seconds_left, power].
var _stacks: Array = [[], [], []]
var _acc: float = 0.0
var _acc_kind := PackedFloat32Array([0.0, 0.0, 0.0])
var _tick_t: float = TICK
var _last_kind: int = Kind.BURN
var _dots: Array = []
var _dots_parent: Node3D = null
var _dots_height: float = 2.0
var _dirty: bool = false


## Adds one stack of `kind`. `power` see the class comment.
func add(kind: int, power: float) -> void:
	var list: Array = _stacks[kind]
	if list.size() < int(MAX_STACKS[kind]):
		list.append([SECONDS[kind], power])
	else:
		var oldest := 0
		for i in list.size():
			if float((list[i] as Array)[0]) < float((list[oldest] as Array)[0]):
				oldest = i
		list[oldest] = [SECONDS[kind], power]
	_dirty = true


func add_burn(source_hit: float) -> void:
	add(Kind.BURN, source_hit * BURN_HIT_FRAC)


func add_bleed() -> void:
	add(Kind.BLEED, BLEED_MAX_HP_FRAC)


func add_poison() -> void:
	add(Kind.POISON, POISON_MAX_HP_FRAC)


func count(kind: int) -> int:
	return (_stacks[kind] as Array).size()


func has_any() -> bool:
	return not (_stacks[0] as Array).is_empty() or not (_stacks[1] as Array).is_empty() or not (_stacks[2] as Array).is_empty()


## Share of healing a poisoned unit still receives.
func heal_mult() -> float:
	return POISON_HEAL_MULT if count(Kind.POISON) > 0 else 1.0


## Removes every stack (Archangel Surgeon). True when something was removed.
func clear() -> bool:
	var had := has_any()
	for list: Array in _stacks:
		list.clear()
	_acc = 0.0
	_acc_kind.fill(0.0)
	if had:
		_dirty = true
	return had


func clear_kind(kind: int) -> void:
	if not (_stacks[kind] as Array).is_empty():
		(_stacks[kind] as Array).clear()
		_dirty = true


## Colour of the effect that did most of the last chunk (damage numbers).
func dominant_color() -> Color:
	return COLORS[_last_kind]


## Call every frame. Returns damage to deal now: 0 most frames, a chunk every TICK seconds.
## `max_hp` = the owner's max hp; `dot_mult` = 1.0, or BOSS_DOT_MULT for bosses.
func tick(delta: float, max_hp: float, dot_mult: float) -> float:
	for kind in KIND_COUNT:
		var list: Array = _stacks[kind]
		if list.is_empty():
			continue
		var i := list.size() - 1
		while i >= 0:
			var st: Array = list[i]
			var live := minf(delta, float(st[0]))
			var power := float(st[1])
			var dmg := power * live * dot_mult
			if kind != Kind.BURN:
				dmg *= max_hp
			_acc += dmg
			_acc_kind[kind] += dmg
			st[0] = float(st[0]) - delta
			if float(st[0]) <= 0.0:
				list.remove_at(i)
				_dirty = true
			i -= 1
	if _dirty:
		_refresh_dots()
	_tick_t -= delta
	if _tick_t > 0.0:
		return 0.0
	_tick_t = TICK
	var out := _acc
	if out > 0.0:
		var best := 0
		for k in KIND_COUNT:
			if _acc_kind[k] > _acc_kind[best]:
				best = k
		_last_kind = best
	_acc = 0.0
	_acc_kind.fill(0.0)
	return out


## Little coloured balls above the unit: one per active effect kind (burn / bleed / poison).
func attach(parent: Node3D, height: float) -> void:
	_dots_parent = parent
	_dots_height = height


func _refresh_dots() -> void:
	_dirty = false
	if _dots_parent == null or not is_instance_valid(_dots_parent):
		return
	if _dots.is_empty():
		if _dot_mesh == null:
			_dot_mesh = SphereMesh.new()
			_dot_mesh.radius = 0.1
			_dot_mesh.height = 0.2
			_dot_mesh.radial_segments = 8
			_dot_mesh.rings = 4
			for k in KIND_COUNT:
				_dot_mats.append(Mats.unshaded(COLORS[k]))
		for k in KIND_COUNT:
			var m := MeshInstance3D.new()
			m.mesh = _dot_mesh
			m.material_override = _dot_mats[k]
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.visible = false
			_dots_parent.add_child(m)
			_dots.append(m)
	var shown := 0
	for k in KIND_COUNT:
		var m: MeshInstance3D = _dots[k]
		var n := count(k)
		m.visible = n > 0
		if n > 0:
			m.position = Vector3((float(shown) - 0.5 * float(_active_kinds() - 1)) * DOT_STEP_X, _dots_height, 0.0)
			m.scale = Vector3.ONE * (0.8 + 0.12 * float(n))
			shown += 1


func _active_kinds() -> int:
	var n := 0
	for k in KIND_COUNT:
		if count(k) > 0:
			n += 1
	return n


## Tap-for-help text of one effect, built from the constants above so it never goes stale.
static func info_text(kind: int) -> String:
	match kind:
		Kind.BURN:
			return "Burn: sets the target on fire. Every stack burns for %d%% of the hit that lit it, each second, for %d s. Stacks up to %d times. Mini bosses and bosses take half." % [roundi(BURN_HIT_FRAC * 100.0), int(SECONDS[kind]), MAX_STACKS[kind]]
		Kind.BLEED:
			return "Bleed: the target loses %.1f%% of its max HP every second per stack, for %d s. Stacks up to %d times. Mini bosses and bosses take half." % [BLEED_MAX_HP_FRAC * 100.0, int(SECONDS[kind]), MAX_STACKS[kind]]
		_:
			return "Poison: the target loses %d%% of its max HP every second per stack, for %d s, and heals %d%% less. Stacks up to %d times. Mini bosses and bosses take half." % [roundi(POISON_MAX_HP_FRAC * 100.0), int(SECONDS[kind]), roundi((1.0 - POISON_HEAL_MULT) * 100.0), MAX_STACKS[kind]]


## "burn" / "bleed" / "poison" (any case) -> Kind, or -1.
static func kind_from_name(word: String) -> int:
	return NAMES.find(word.capitalize())
