class_name Soldier
extends Node3D
## One soldier (scene: Scene/Units/Soldier.tscn). A plain Node3D, no physics:
## targeting and bullets use cheap distance checks so big armies stay light.
##
## Node layout:  Soldier -> Body (yaw / bob / recoil) -> ModelSlot (scale) -> Model (.glb)
## Each class is an inherited scene in Scene/Units/Soldiers/ that instances its
## .glb under ModelSlot. The glb's "Muzzle" node is the bullet spawn point.

static var _next_uid: int = 1

var uid: int = 0
## Set per class in the inherited scene (Scene/Units/Soldiers/*.tscn).
@export var type: SoldierDB.Type = SoldierDB.Type.RIFLEMAN
var display_name: String = ""
var rank_id: StringName = &"common"
var level: int = 1
var max_hp: float = 100.0
var hp: float = 100.0
var base_damage: float = 10.0
var attack_speed: float = 3.0
var follow_rate: float = 10.0
var attack_range: float = 15.0
var bullet_speed: float = 45.0
var pierce: int = 0
var aoe: float = 0.0
var spread: float = 0.02
var heal_amount: float = 0.0
var heal_interval: float = 1.2
var heal_range: float = 6.0
var sfx: String = "shoot_rifle"
var row_priority: int = 1
var dead: bool = false
var slot: Vector3 = Vector3.ZERO
var radius: float = 0.35
var target: Enemy = null
## Projectile look in ProjectilePool (index into its KIND_ tables).
var proj_kind: int = 0
## "nearest" | "strongest" (highest max hp first) | "cluster" (biggest crowd first, for mortars).
var prefer: StringName = &"nearest"
## Share of incoming damage that is ignored (Shield Knight).
var armor: float = 0.0
## Enemies within this distance attack this soldier first (Shield Knight). 0 = no taunt.
var taunt_radius: float = 0.0
## Melee soldiers only hit enemies in `attack_range`; `cleave` also hits enemies that close to the target.
var melee: bool = false
var cleave: float = 0.0
## Lobbed shell (Mortar): lands `lob_flight` seconds after the shot.
var lob: bool = false
var lob_flight: float = 0.9
## Auras, refreshed every AURA_INTERVAL. Drummer: allies get +damage / +fire rate.
## Weakener: enemies deal less damage. Blinder: enemies may miss. All stay in `aura_range`.
var buff_dmg: float = 0.0
var buff_rate: float = 0.0
var weaken_frac: float = 0.0
var blind_chance: float = 0.0
var aura_range: float = 0.0
## Hit heal (Cleric): every hit heals the soldiers within `heal_range` for this share of the damage dealt.
var hit_heal: float = 0.0
## Rush (Daredevil): sprints at its target at this speed (m/s), explodes (blast = damage / aoe), loses half
## of its current hp and is thrown back to its slot. `attack_speed` = rushes per second. 0 = no rush.
var rush_speed: float = 0.0
## Stealth (Daredevil): enemies skip this soldier while any non-stealth soldier is alive (see is_untargetable).
var stealth: bool = false

## ---- Legend passives (data keys in SoldierDB, all 0 / false = off) ----
## Golden Marshal: every hit slows the enemy's attacks by `suppress` (up to `suppress_cap`).
var suppress: float = 0.0
var suppress_cap: float = 0.0
## Ghillie Phantom: every hit makes the enemy take `mark` more damage (up to `mark_cap`); mini bosses / bosses use the _boss values.
var mark: float = 0.0
var mark_cap: float = 0.0
var mark_boss: float = 0.0
var mark_boss_cap: float = 0.0
## Doomsday Bombardier: projectiles per shot.
var volley: int = 1
## Siege Marshal: every hit blinds (chance, seconds) and burns for `hit_burn` of the hit per second.
var hit_blind: float = 0.0
var hit_blind_s: float = 0.0
var hit_burn: float = 0.0
## Hexlord Archdoctor: enemies in the aura take `curse_frac` (`curse_boss_frac` for bosses) more damage and get poisoned.
var curse_frac: float = 0.0
var curse_boss_frac: float = 0.0
var poison_aura: bool = false
## Solar Illuminator: soldiers within `dodge_range` dodge enemy attacks with this chance.
var dodge_chance: float = 0.0
var dodge_range: float = 0.0
## Supernova Daredevil: Show Must Go On (see PassiveState) + instant re-attack when hp rises above half.
var nova: bool = false
## Gatling Warlord: Hot Barrel.
var hot_barrel: bool = false
## Archangel Surgeon: removes debuffs from soldiers within this range.
var cleanse_range: float = 0.0
## War Drum Warlord: Hot Blood (see PassiveState).
var hot_blood: bool = false
## Paladin Lord: takes the damage aimed at other soldiers, `guard_extra` more.
var guardian: bool = false
var guard_extra: float = 0.0
## Grand Cleric: own reflect share, the share every soldier gets while it lives, and the share of its reflect it heals.
var reflect: float = 0.0
var team_reflect: float = 0.0
var reflect_heal: float = 0.0

## Burn / Bleed / Poison on this soldier (nothing applies them yet; the Archangel cleanse removes them).
var status := StatusSet.new()

@onready var _body: Node3D = $Body
@onready var _slot: Node3D = $Body/ModelSlot

var _data: Dictionary = {}
var _muzzle: Node3D = null
var _muzzle_flash: MeshInstance3D = null
var _meshes: Array = []
var _anim: AnimationPlayer = null
var _has_run_anim: bool = false
var _cooldown: float = 0.0
var _retarget_t: float = 0.0
var _heal_t: float = 0.0
var _flash_t: float = 0.0
var _muzzle_t: float = 0.0
var _recoil: float = 0.0
var _age: float = 0.0
var _phase: float = 0.0
var _scale_mul: Vector3 = Vector3.ONE
var _jitter: Vector2 = Vector2.ZERO
var _squeeze_var: float = 1.0
## Enemy debuffs (Blinder / Weakener). Seconds left; 0 = not affected.
var _blind_t: float = 0.0
var _weak_t: float = 0.0
## Drummer buff received from an ally. Seconds left; 0 = not affected.
var _drum_t: float = 0.0
var _drum_dmg: float = 0.0
var _drum_rate: float = 0.0
var _aura_t: float = 0.0
var _beat_t: float = 0.0
## Rush state (Daredevil): waiting in its slot / sprinting at the target / flying back to the slot.
enum Rush { IDLE, DASH, FLY }
var _rush: Rush = Rush.IDLE
var _fly_t: float = 0.0
var _fly_from: Vector3 = Vector3.ZERO
## Dodge buff from a Solar Illuminator (seconds left / chance), and the Supernova buff (seconds left / damage share).
var _dodge_t: float = 0.0
var _dodge: float = 0.0
var _dodge_pop_t: float = 0.0
var _nova_t: float = 0.0
var _nova_frac: float = 0.0
var _nova_above: bool = true
## Hot Barrel: stacks, seconds of continuous fire towards the next stack, seconds without a shot, decay timer.
var _hot_stacks: int = 0
var _hot_gain: float = 0.0
var _hot_idle: float = 0.0
var _hot_decay: float = 0.0
var _fired: bool = false
var _max_burst: int = 1
var _sfx_t: float = 0.0
## Doomsday volley: where the last shot was aimed (extra rockets still fly there if the target died).
var _last_aim: Vector3 = Vector3.ZERO

## A rushing soldier blows up when it is this close (plus both radii) to its target.
const RUSH_HIT_REACH := 0.7
## Flight back to the slot after the blast: seconds, arc height (m).
const FLY_SECONDS := 0.7
const FLY_HEIGHT := 4.0

## While blinded a soldier's shots scatter this much (radians). While weakened it deals this fraction of its damage.
const BLIND_SPREAD := 0.5
const WEAK_DAMAGE_MULT := 0.6
## Aura soldiers (Drummer / Weakener / Blinder) refresh their effect this often; an effect lasts AURA_SECONDS.
const AURA_INTERVAL := 0.5
const AURA_SECONDS := 1.2
## Pulse ring + sound at most this often per aura soldier.
const BEAT_INTERVAL := 1.2
## A blinded mortar's shell lands up to this far from its aim point.
const BLIND_LOB_SCATTER := 4.0
## Hot Barrel: +100% fire rate and +5% damage resistance per stack, 5 stacks (500%) / 15% resistance at most.
const HOT_RATE_PER_STACK := 1.0
const HOT_RESIST_PER_STACK := 0.05
const HOT_RESIST_CAP := 0.15
const HOT_MAX_STACKS := 5
const HOT_IDLE_SECONDS := 3.0
## Hot Barrel can catch up this many shots in one frame (a 6x gatling out-fires a 30 fps frame) and plays its sound this often at most.
const HOT_MAX_BURST := 4
const HOT_SFX_GAP := 0.07
## Doomsday volley: seconds between the rockets and the angle between them (radians).
const VOLLEY_GAP := 0.08
const VOLLEY_SPREAD := 0.06
## Dodge text at most this often per soldier.
const DODGE_POP_GAP := 0.5


func setup(p_level: int = 1) -> void:
	level = p_level
	uid = _next_uid
	_next_uid += 1
	var d := SoldierDB.stats(type, level)
	_data = d
	display_name = d["name"]
	rank_id = d["rank"]
	# Army-wide upgrades (Upgrades tab) stack on top of this class's own level (Soldiers tab).
	max_hp = float(d["health"]) * PlayerData.health_mult()
	hp = max_hp
	base_damage = float(d["damage"]) * PlayerData.damage_mult()
	attack_speed = float(d["attack_speed"]) * PlayerData.rate_mult()
	follow_rate = d["follow_rate"]
	attack_range = d["range"]
	bullet_speed = d["bullet_speed"]
	pierce = d["pierce"]
	aoe = d["aoe"]
	spread = d["spread"]
	heal_amount = float(d["heal"]) * PlayerData.health_mult()
	heal_interval = d["heal_interval"]
	heal_range = d["heal_range"]
	sfx = d["sfx"]
	row_priority = d["row"]
	proj_kind = int(d.get("proj", int(type)))
	prefer = d.get("prefer", &"nearest")
	armor = float(d.get("armor", 0.0))
	taunt_radius = float(d.get("taunt", 0.0))
	melee = bool(d.get("melee", false))
	cleave = float(d.get("cleave", 0.0))
	lob = bool(d.get("lob", false))
	lob_flight = float(d.get("flight", 0.9))
	radius = float(d.get("radius", 0.35))
	buff_dmg = float(d.get("buff_dmg", 0.0))
	buff_rate = float(d.get("buff_rate", 0.0))
	weaken_frac = float(d.get("weaken", 0.0))
	blind_chance = float(d.get("blind", 0.0))
	aura_range = float(d.get("aura_range", 0.0))
	hit_heal = float(d.get("hit_heal", 0.0))
	rush_speed = float(d.get("rush", 0.0))
	stealth = bool(d.get("stealth", false))
	suppress = float(d.get("suppress", 0.0))
	suppress_cap = float(d.get("suppress_cap", 0.0))
	mark = float(d.get("mark", 0.0))
	mark_cap = float(d.get("mark_cap", 0.0))
	mark_boss = float(d.get("mark_boss", 0.0))
	mark_boss_cap = float(d.get("mark_boss_cap", 0.0))
	volley = maxi(int(d.get("volley", 1)), 1)
	hit_blind = float(d.get("hit_blind", 0.0))
	hit_blind_s = float(d.get("hit_blind_s", 0.0))
	hit_burn = float(d.get("hit_burn", 0.0))
	curse_frac = float(d.get("curse", 0.0))
	curse_boss_frac = float(d.get("curse_boss", 0.0))
	poison_aura = bool(d.get("poison_aura", false))
	dodge_chance = float(d.get("dodge", 0.0))
	dodge_range = float(d.get("dodge_range", 0.0))
	nova = bool(d.get("nova", false))
	hot_barrel = bool(d.get("hot_barrel", false))
	_max_burst = HOT_MAX_BURST if hot_barrel else 1
	cleanse_range = float(d.get("cleanse", 0.0))
	hot_blood = bool(d.get("hot_blood", false))
	guardian = bool(d.get("guardian", false))
	guard_extra = float(d.get("guard_extra", 0.0))
	reflect = float(d.get("reflect", 0.0))
	team_reflect = float(d.get("team_reflect", 0.0))
	reflect_heal = float(d.get("reflect_heal", 0.0))


func _ready() -> void:
	_meshes = Models.collect_meshes(_slot)
	_anim = Models.find_anim_player(_slot)
	_has_run_anim = _anim != null and Models.find_anim(_anim, "run") != &""
	_muzzle = _slot.find_child("Muzzle", true, false) as Node3D
	if _muzzle == null:
		_muzzle = Node3D.new()
		_muzzle.position = Vector3(0.2, 0.7, -0.7)
		_body.add_child(_muzzle)
	_muzzle_flash = Mats.part(_muzzle, Mats.sphere(0.12, 8), Mats.unshaded(Color(1.0, 0.9, 0.5)))
	_muzzle_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_muzzle_flash.visible = false
	status.attach(self, 1.8)
	_cooldown = randf() * 0.5
	_heal_t = randf() * heal_interval
	_phase = randf() * TAU
	_jitter = Vector2(randf_range(-0.12, 0.12), randf_range(-0.1, 0.1))
	_squeeze_var = randf_range(0.8, 1.2)
	_scale_mul = Vector3.ONE * 0.1
	var tw := create_tween()
	tw.tween_property(self, "_scale_mul", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	var army := Game.army
	var slim := 1.0
	if army != null:
		slim = 1.0 - 0.22 * clampf(army.squeeze * _squeeze_var, 0.0, 1.0)
	_slot.scale = _scale_mul * Vector3(slim, 1.0, 1.0)
	if dead:
		return
	_age += delta
	if army != null:
		if _rush == Rush.IDLE:
			position = position.lerp(_slot_goal(), 1.0 - exp(-follow_rate * delta))
		rotation.z = lerpf(rotation.z, -army.lean * 0.28, 1.0 - exp(-10.0 * delta))
	if _flash_t > 0.0:
		_flash_t -= delta
		if _flash_t <= 0.0:
			_set_overlay(null)
	if _muzzle_t > 0.0:
		_muzzle_t -= delta
		if _muzzle_t <= 0.0:
			_muzzle_flash.visible = false

	var playing := Game.state == Game.State.PLAYING
	if _rush != Rush.IDLE and not playing:
		_end_rush()
	var face := Vector3(0, 0, -1)
	if playing:
		_retarget_t -= delta
		if _rush != Rush.DASH and (_retarget_t <= 0.0 or not is_instance_valid(target) or target.dead):
			_retarget_t = 0.15 + randf() * 0.1
			_acquire_target()
		if is_instance_valid(target):
			face = target.position - position
			face.y = 0.0
		_blind_t = maxf(_blind_t - delta, 0.0)
		_weak_t = maxf(_weak_t - delta, 0.0)
		_drum_t = maxf(_drum_t - delta, 0.0)
		_dodge_t = maxf(_dodge_t - delta, 0.0)
		_nova_t = maxf(_nova_t - delta, 0.0)
		_sfx_t = maxf(_sfx_t - delta, 0.0)
		_dodge_pop_t = maxf(_dodge_pop_t - delta, 0.0)
		var dot := status.tick(delta, max_hp, 1.0)
		if dot > 0.0:
			take_dot(dot)
			if dead:
				return
		if nova:
			var above := hp > max_hp * 0.5
			if above and not _nova_above:
				_cooldown = 0.0   # Show Must Go On: back above half hp = ready to attack again at once
			_nova_above = above
		if aura_range > 0.0 or dodge_range > 0.0 or cleanse_range > 0.0:
			_aura_t -= delta
			if _aura_t <= 0.0:
				_aura_t = AURA_INTERVAL
				_aura_pulse()
		_cooldown -= delta
		_fired = false
		if hot_barrel:
			_cooldown = maxf(_cooldown, -0.05)   # no stored-up burst after a pause
		if rush_speed > 0.0:
			_rush_step(delta)
		elif is_instance_valid(target) and base_damage > 0.0:
			var burst := 0
			while _cooldown <= 0.0 and burst < _max_burst and is_instance_valid(target):
				_shoot()
				burst += 1
		if hot_barrel:
			_hot_step(delta)
		if heal_amount > 0.0:
			_heal_t -= delta
			if _heal_t <= 0.0:
				_heal_t = heal_interval
				_heal_pulse()
	if face.length_squared() > 0.0001:
		var want := atan2(-face.x, -face.z)
		_body.rotation.y = lerp_angle(_body.rotation.y, want, 1.0 - exp(-14.0 * delta))
	# Run bob only when the model has no run clip of its own.
	var bob := 0.0
	if playing and not _has_run_anim:
		bob = absf(sin(_age * 9.0 + _phase)) * 0.06
	_recoil = move_toward(_recoil, 0.0, delta * 6.0)
	_body.position = Vector3(0, bob, _recoil * 0.12)
	if _anim != null:
		Models.play(_anim, "run" if playing else "idle")


## Where this soldier stands in the formation, squeezed + stretched while the army strafes (crowd feel).
func _slot_goal() -> Vector3:
	var army := Game.army
	var xs := lerpf(1.0, army.squeeze_min_x, clampf(army.squeeze * _squeeze_var, 0.0, 1.0))
	return army.position + Vector3(slot.x * xs + _jitter.x, 0.0, slot.z * army.z_scale + _jitter.y)


## True while enemies must skip this soldier: stealth soldiers (Daredevil) hide as long as any other kind lives.
## Area attacks (blasts, slams) do not check this and still hit.
func is_untargetable() -> bool:
	if not stealth:
		return false
	for s in Game.soldiers:
		if not s.stealth:
			return true
	return false


## Daredevil: wait for a target in range, sprint at it, blow up, fly back. One call per frame while playing.
func _rush_step(delta: float) -> void:
	match _rush:
		Rush.IDLE:
			if _cooldown <= 0.0 and is_instance_valid(target) and not target.dead:
				_rush = Rush.DASH
		Rush.DASH:
			if not is_instance_valid(target) or target.dead:
				_acquire_target()
				if target == null:
					_begin_fly()
					return
			var to := target.position - position
			to.y = 0.0
			var step := rush_speed * delta
			if to.length() <= target.radius + radius + RUSH_HIT_REACH + step:
				_detonate()
			else:
				position += to.normalized() * step
		Rush.FLY:
			_fly_t += delta / FLY_SECONDS
			var t := minf(_fly_t, 1.0)
			var p := _fly_from.lerp(_slot_goal(), t)
			p.y = sin(t * PI) * FLY_HEIGHT
			position = p
			_body.rotation.x = -t * TAU
			if _fly_t >= 1.0:
				_end_rush()


## The rush blast: area damage on enemies, half of the current hp is lost (never below 1 hp), then the flight back.
func _detonate() -> void:
	var dmg := base_damage * _dmg_mult()
	Game.player_bullets.blast(position, aoe, dmg, self)
	var before := hp
	hp = maxf(hp * 0.5, minf(hp, 1.0))
	_flash_t = 0.07
	_set_overlay(Mats.flash())
	Game.fx.popup(position + Vector3(0, 1.8, 0), "-%d" % roundi(before - hp), Color(1.0, 0.45, 0.35), 0.9)
	_cooldown = 1.0 / (attack_speed * _rate_mult())
	_begin_fly()


func _begin_fly() -> void:
	_rush = Rush.FLY
	_fly_t = 0.0
	_fly_from = position


func _end_rush() -> void:
	_rush = Rush.IDLE
	_body.rotation.x = 0.0
	position.y = 0.0


func _acquire_target() -> void:
	var best: Enemy = null
	var best_score := -INF
	var r2 := attack_range * attack_range
	for e in Game.enemies:
		var dx := e.position.x - position.x
		var dz := e.position.z - position.z
		var d2 := dx * dx + dz * dz
		var reach2 := r2
		if melee:
			var reach := attack_range + e.radius
			reach2 = reach * reach
		if d2 > reach2:
			continue
		var score := -d2
		if prefer == &"strongest":
			score = e.max_hp * 1000.0 - d2
		elif prefer == &"cluster":
			score = float(_cluster_size(e)) * 1000.0 - d2
		if score > best_score:
			best_score = score
			best = e
	target = best


## Enemies (itself included) inside one blast radius around `center`.
func _cluster_size(center: Enemy) -> int:
	var r2 := aoe * aoe
	var n := 0
	for o in Game.enemies:
		var dx := o.position.x - center.position.x
		var dz := o.position.z - center.position.z
		if dx * dx + dz * dz <= r2:
			n += 1
	return n


func _shoot() -> void:
	_fired = true
	var interval := 1.0 / (attack_speed * _rate_mult())
	if hot_barrel:
		_cooldown += interval   # keeps the exact rate even when one frame holds several shots
	else:
		_cooldown = interval
	var dmg := base_damage * _dmg_mult()
	var from := _muzzle.global_position
	var to := target.position
	if melee:
		_melee_hit(dmg)
		return
	if lob:
		_lob_shell(from, to, dmg)
		return
	_last_aim = to
	_fire_bullet(from, to, dmg, 0.0)
	if volley > 1:
		# Use More Guns: the other rockets follow right behind the first, each fanned slightly sideways.
		var tw := create_tween()
		for i in range(1, volley):
			var side := 1.0 if i % 2 == 1 else -1.0
			tw.tween_interval(VOLLEY_GAP)
			tw.tween_callback(_volley_shot.bind(side * VOLLEY_SPREAD * float(ceili(float(i) / 2.0))))
	_muzzle_flash.visible = true
	_muzzle_t = 0.05
	_recoil = 1.0
	if not hot_barrel or _sfx_t <= 0.0:
		_sfx_t = HOT_SFX_GAP
		if _anim != null:
			Models.play(_anim, "shoot")
		AudioManager.play(sfx)


## One bullet from `from` at `to`: spread + blind scatter + `extra_angle`, travel and blast sized to the distance.
func _fire_bullet(from: Vector3, to: Vector3, dmg: float, extra_angle: float) -> void:
	var dir := to - from
	dir.y = 0.0
	if dir.length_squared() < 0.0001:
		dir = Vector3(0, 0, -1)
	var scatter := spread + (BLIND_SPREAD if _blind_t > 0.0 else 0.0)
	dir = dir.normalized().rotated(Vector3.UP, randf_range(-scatter, scatter) + extra_angle)
	var travel := attack_range + 4.0
	if aoe > 0.0:
		travel = maxf(from.distance_to(to) - 0.5, 1.0)
	Game.player_bullets.fire(from, dir, bullet_speed, dmg, travel, pierce, aoe, proj_kind, 0.18, self)


## The 2nd and 3rd rocket of a Doomsday volley. Aims at the live target, else where the volley was aimed.
func _volley_shot(angle: float) -> void:
	if dead or Game.state != Game.State.PLAYING or not is_instance_valid(Game.player_bullets):
		return
	var to := _last_aim
	if is_instance_valid(target) and not target.dead:
		to = target.position
	_fire_bullet(_muzzle.global_position, to, base_damage * _dmg_mult(), angle)
	_muzzle_flash.visible = true
	_muzzle_t = 0.05
	_recoil = 1.0
	AudioManager.play(sfx, 0.9)


## Total damage multiplier on this soldier's shots: army buffs, Drummer, Hot Blood, Show Must Go On, Weakener.
func _dmg_mult() -> float:
	var nova_frac := Game.passives.nova_team_frac()
	if _nova_t > 0.0:
		nova_frac = maxf(nova_frac, _nova_frac)
	return Game.damage_buff * _drum_dmg_mult() * (1.0 + Game.passives.hot_blood_frac()) * (1.0 + nova_frac) * (WEAK_DAMAGE_MULT if _weak_t > 0.0 else 1.0)


## Total fire rate multiplier: army buffs, Drummer, Hot Blood, Hot Barrel.
func _rate_mult() -> float:
	return Game.rate_buff * _drum_rate_mult() * (1.0 + Game.passives.hot_blood_frac()) * (1.0 + HOT_RATE_PER_STACK * float(_hot_stacks))


func _hot_resist() -> float:
	return minf(float(_hot_stacks) * HOT_RESIST_PER_STACK, HOT_RESIST_CAP)


## Hot Barrel: one stack per second of continuous fire; after HOT_IDLE_SECONDS without a shot one stack drops per second.
func _hot_step(delta: float) -> void:
	if _fired:
		_hot_idle = 0.0
		_hot_decay = 0.0
		if _hot_stacks < HOT_MAX_STACKS:
			_hot_gain += delta
			while _hot_gain >= 1.0 and _hot_stacks < HOT_MAX_STACKS:
				_hot_gain -= 1.0
				_hot_stacks += 1
		else:
			_hot_gain = 0.0
		return
	_hot_gain = 0.0
	_hot_idle += delta
	if _hot_idle >= HOT_IDLE_SECONDS and _hot_stacks > 0:
		_hot_decay += minf(delta, _hot_idle - HOT_IDLE_SECONDS)   # only the time past the idle threshold counts
		while _hot_decay >= 1.0 and _hot_stacks > 0:
			_hot_decay -= 1.0
			_hot_stacks -= 1


## Shield Knight: a direct hit on the target, plus a weaker hit on enemies close to it (cleave).
func _melee_hit(dmg: float) -> void:
	var victim := target
	var at := Vector3(victim.position.x, 0.9, victim.position.z)
	victim.take_damage(dmg, at, self)
	if hit_heal > 0.0:
		_heal_area(dmg * hit_heal)
	if cleave > 0.0:
		var r2 := cleave * cleave
		for e: Enemy in Game.enemies.duplicate():
			if e == victim or e.dead:
				continue
			var dx := e.position.x - at.x
			var dz := e.position.z - at.z
			if dx * dx + dz * dz <= r2:
				e.take_damage(dmg * 0.6, Vector3(e.position.x, 0.9, e.position.z), self)
	_recoil = 1.0
	if _anim != null:
		Models.play(_anim, "attack")
	AudioManager.play(sfx, 0.8)


## Mortar: aims a little ahead of the target (enemies walk toward the army), then lobs a shell.
func _lob_shell(from: Vector3, to: Vector3, dmg: float) -> void:
	var spot := to
	var back := position - to
	back.y = 0.0
	if back.length_squared() > 0.01:
		spot += back.normalized() * minf(target.speed * lob_flight, back.length())
	if _blind_t > 0.0:
		spot += Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)) * BLIND_LOB_SCATTER
	LobShell.fire(get_parent() as Node3D, from, spot, lob_flight, aoe, dmg, self)
	_muzzle_flash.visible = true
	_muzzle_t = 0.08
	_recoil = 1.0
	AudioManager.play(sfx, 0.7)


func _drum_dmg_mult() -> float:
	return 1.0 + _drum_dmg if _drum_t > 0.0 else 1.0


func _drum_rate_mult() -> float:
	return 1.0 + _drum_rate if _drum_t > 0.0 else 1.0


## Drummer / Weakener / Blinder: refreshes the effect on everyone in `aura_range`.
## Legends add: Hexlord curse + poison on enemies, Solar dodge and Archangel cleanse on soldiers.
func _aura_pulse() -> void:
	var r2 := aura_range * aura_range
	var touched := 0
	if buff_dmg > 0.0 or buff_rate > 0.0:
		for s in Game.soldiers:
			if s == self:
				continue
			var dx := s.position.x - position.x
			var dz := s.position.z - position.z
			if dx * dx + dz * dz <= r2:
				s.apply_drum(buff_dmg, buff_rate, AURA_SECONDS)
				touched += 1
	if weaken_frac > 0.0 or blind_chance > 0.0:
		for e in Game.enemies:
			var ex := e.position.x - position.x
			var ez := e.position.z - position.z
			if ex * ex + ez * ez <= r2:
				if weaken_frac > 0.0:
					e.apply_weaken(weaken_frac, AURA_SECONDS)
				if blind_chance > 0.0:
					e.apply_blind(blind_chance, AURA_SECONDS)
				if curse_frac > 0.0:
					e.apply_curse(curse_frac, curse_boss_frac, AURA_SECONDS)
				if poison_aura:
					e.apply_status(StatusSet.Kind.POISON, StatusSet.POISON_MAX_HP_FRAC)
				touched += 1
	var extra := 0
	if dodge_range > 0.0:
		var dr2 := dodge_range * dodge_range
		for s in Game.soldiers:
			var dx := s.position.x - position.x
			var dz := s.position.z - position.z
			if dx * dx + dz * dz <= dr2:
				s.apply_dodge(dodge_chance, AURA_SECONDS)
				if s != self:
					extra += 1
	if cleanse_range > 0.0:
		var cr2 := cleanse_range * cleanse_range
		for s in Game.soldiers:
			var dx := s.position.x - position.x
			var dz := s.position.z - position.z
			if dx * dx + dz * dz <= cr2 and s.cleanse():
				extra += 1
	_beat_t -= AURA_INTERVAL
	if _beat_t > 0.0:
		return
	if touched > 0:
		_beat_t = BEAT_INTERVAL
		if buff_dmg > 0.0 or buff_rate > 0.0:
			Game.fx.pulse(position, aura_range, Color(1.0, 0.85, 0.3, 0.45))
			AudioManager.play("hit", 0.5)
		elif weaken_frac > 0.0:
			Game.fx.pulse(position, aura_range, Color(0.7, 0.4, 1.0, 0.4))
			AudioManager.play("heal", 0.6)
		else:
			Game.fx.pulse(position, aura_range, Color(1.0, 0.95, 0.6, 0.45))
			AudioManager.play("shoot_sniper", 1.6)
	elif extra > 0:
		_beat_t = BEAT_INTERVAL
		if cleanse_range > 0.0:
			Game.fx.pulse(position, cleanse_range, Color(0.5, 0.9, 1.0, 0.45))
			AudioManager.play("heal", 1.3)
		else:
			Game.fx.pulse(position, dodge_range, Color(1.0, 0.95, 0.55, 0.4))


func _heal_pulse() -> void:
	_heal_area(heal_amount)


## Heals every hurt soldier within `heal_range` (this one included) by `amount`.
func _heal_area(amount: float) -> void:
	var r2 := heal_range * heal_range
	var healed := 0
	for s in Game.soldiers:
		if s.hp >= s.max_hp:
			continue
		var dx := s.position.x - position.x
		var dz := s.position.z - position.z
		if dx * dx + dz * dz <= r2:
			s.heal(amount)
			if healed < 5:
				Game.fx.heal_spark(s.position)
			healed += 1
	if healed > 0:
		Game.fx.pulse(position, heal_range)
		AudioManager.play("heal")


## Blinder hit: shots scatter for `seconds`. A longer running effect is never shortened.
func apply_blind(seconds: float) -> void:
	if not dead:
		_blind_t = maxf(_blind_t, seconds)


## Weakener hit: damage is reduced for `seconds`. A longer running effect is never shortened.
func apply_weaken(seconds: float) -> void:
	if not dead:
		_weak_t = maxf(_weak_t, seconds)


## Drummer aura: +damage / +fire rate for `seconds`. Several drummers do not stack; the best value wins.
func apply_drum(dmg: float, rate: float, seconds: float) -> void:
	if dead:
		return
	if _drum_t <= 0.0:
		_drum_dmg = dmg
		_drum_rate = rate
	else:
		_drum_dmg = maxf(_drum_dmg, dmg)
		_drum_rate = maxf(_drum_rate, rate)
	_drum_t = maxf(_drum_t, seconds)


func is_blinded() -> bool:
	return _blind_t > 0.0


func is_weakened() -> bool:
	return _weak_t > 0.0


func heal(amount: float) -> void:
	if dead:
		return
	hp = minf(hp + amount * status.heal_mult(), max_hp)


## Solar Illuminator aura: `chance` to dodge enemy attacks for `seconds`. The best chance wins.
func apply_dodge(chance: float, seconds: float) -> void:
	if dead:
		return
	_dodge = chance if _dodge_t <= 0.0 else maxf(_dodge, chance)
	_dodge_t = maxf(_dodge_t, seconds)


## Show Must Go On (Supernova itself): +`frac` damage for `seconds`.
func start_nova_buff(frac: float, seconds: float) -> void:
	if dead:
		return
	_nova_frac = frac
	_nova_t = seconds


## Archangel Surgeon: removes Blind, Weaken, Burn, Bleed and Poison. True when something was removed.
func cleanse() -> bool:
	if dead:
		return false
	var had := _blind_t > 0.0 or _weak_t > 0.0 or status.has_any()
	_blind_t = 0.0
	_weak_t = 0.0
	status.clear()
	return had


func is_dodging() -> bool:
	return _dodge_t > 0.0


## Damage over time (Burn / Bleed / Poison): ignores armor, dodge, redirect and reflect.
func take_dot(amount: float) -> void:
	if dead or amount <= 0.0:
		return
	hp -= amount
	if hp <= 0.0:
		_die()


## Damage from the enemy side. `source` = the enemy that caused it (null when it is gone or unknown): needed for reflect.
## `env` = true for traps and system kills: no dodge, no Paladin redirect, no reflect.
## Order: dodge -> Paladin redirect (other soldiers only) -> armor and Hot Barrel resistance -> reflect.
func take_damage(amount: float, source: Object = null, env: bool = false) -> void:
	if dead:
		return
	if not env:
		if _dodge_t > 0.0 and randf() < _dodge:
			if _dodge_pop_t <= 0.0:
				_dodge_pop_t = DODGE_POP_GAP
				Game.fx.popup(position + Vector3(0, 1.8, 0), "DODGE", Color(1.0, 0.95, 0.5), 0.8)
			return
		var guards := Game.passives.guardians_for(self)
		if not guards.is_empty():
			var each := amount / float(guards.size())
			for g in guards:
				g._receive(each * (1.0 + g.guard_extra), source)
			return
	_receive(amount, source)


## Damage that really lands on this soldier (after dodge / redirect): armor, Hot Barrel resistance, reflect, death.
func _receive(amount: float, source: Object) -> void:
	if dead:
		return
	var taken := amount * (1.0 - armor) * (1.0 - _hot_resist())
	hp -= taken
	_flash_t = 0.07
	_set_overlay(Mats.flash())
	if taken > 0.0 and source != null:
		_reflect(taken, source)
	if hp <= 0.0:
		_die()


## Grand Cleric: the attacker takes back a share of the damage; the Cleric itself heals half of it.
func _reflect(taken: float, source: Object) -> void:
	var enemy := source as Enemy
	if enemy == null or enemy.dead:
		return
	var frac := maxf(reflect, Game.passives.team_reflect)
	if frac <= 0.0:
		return
	var back := taken * frac
	enemy.take_damage(back)
	if reflect_heal > 0.0:
		heal(back * reflect_heal)


## Called by Enemy.take_damage after one of this soldier's hits landed (not for deaths): Suppressive Fire,
## Ghost mark, Shell Shock. `dealt` = damage that went through (what Burn is based on).
func on_hit_enemy(e: Enemy, dealt: float) -> void:
	if suppress > 0.0:
		e.add_slow(suppress, suppress_cap)
	if mark > 0.0:
		if e.is_boss():
			e.add_mark(mark_boss, mark_boss_cap)
		else:
			e.add_mark(mark, mark_cap)
	if hit_blind > 0.0:
		e.apply_blind(hit_blind, hit_blind_s)
	if hit_burn > 0.0:
		e.apply_status(StatusSet.Kind.BURN, dealt * hit_burn)


func _set_overlay(mat: Material) -> void:
	for m in _meshes:
		m.material_overlay = mat


func _die() -> void:
	dead = true
	Game.passives.on_soldier_died(self)   # before it leaves the roster: a dying Supernova still triggers Show Must Go On
	Game.soldiers.erase(self)
	Game.passives.refresh_roster()
	var body: Color = _data["body"]
	Game.fx.death_burst(position + Vector3(0, 0.7, 0), body)
	AudioManager.play("soldier_die")
	_set_overlay(null)
	if _anim != null:
		Models.play(_anim, "die")
	var tw := create_tween()
	tw.tween_property(self, "_scale_mul", Vector3(1.2, 0.05, 1.2), 0.3).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)
	if Game.army != null:
		Game.army.on_soldier_died()
