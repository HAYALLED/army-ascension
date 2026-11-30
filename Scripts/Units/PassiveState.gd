class_name PassiveState
extends RefCounted
## Army-wide passive state (Game.passives): which passive carriers are alive and the timed team buffs.
## Soldier.take_damage / damage and rate helpers read it; Battle ticks it; Enemy and Soldier report deaths to it.

## War Drum Warlord "Hot Blood": every enemy death adds a stack of +5% damage and fire rate (max 5), 8 s, refreshed by each kill.
const HOT_BLOOD_STEP := 0.05
const HOT_BLOOD_MAX_STACKS := 5
const HOT_BLOOD_SECONDS := 8.0
## Supernova Daredevil "Show Must Go On": when any soldier dies, everyone deals +50% damage for 5 s, the Supernova +100% for 10 s.
const NOVA_TEAM_FRAC := 0.5
const NOVA_TEAM_SECONDS := 5.0
const NOVA_SELF_FRAC := 1.0
const NOVA_SELF_SECONDS := 10.0
## Roster is rebuilt this often on top of the explicit refresh calls.
const ROSTER_INTERVAL := 0.5

## Living Paladin-type soldiers (damage redirect). Never contains a dead soldier after refresh_roster().
var guardians: Array[Soldier] = []
## Reflect share every soldier gets while a Grand Cleric lives.
var team_reflect: float = 0.0
var _nova_alive: bool = false
var _warlord_alive: bool = false
var _hb_stacks: int = 0
var _hb_t: float = 0.0
var _nova_team_t: float = 0.0
var _roster_t: float = 0.0


func reset() -> void:
	guardians.clear()
	team_reflect = 0.0
	_nova_alive = false
	_warlord_alive = false
	_hb_stacks = 0
	_hb_t = 0.0
	_nova_team_t = 0.0
	_roster_t = 0.0


## Rescans Game.soldiers. Called when a soldier joins / dies and every ROSTER_INTERVAL.
func refresh_roster() -> void:
	guardians.clear()
	team_reflect = 0.0
	_nova_alive = false
	_warlord_alive = false
	for s: Soldier in Game.soldiers:
		if s.dead:
			continue
		if s.guardian:
			guardians.append(s)
		team_reflect = maxf(team_reflect, s.team_reflect)
		_nova_alive = _nova_alive or s.nova
		_warlord_alive = _warlord_alive or s.hot_blood


func tick(delta: float) -> void:
	_roster_t -= delta
	if _roster_t <= 0.0:
		_roster_t = ROSTER_INTERVAL
		refresh_roster()
	if _hb_t > 0.0:
		_hb_t -= delta
		if _hb_t <= 0.0:
			_hb_stacks = 0
	_nova_team_t = maxf(_nova_team_t - delta, 0.0)


## Enemy.take_damage -> _die and Kamikaze._explode report here.
func on_enemy_died() -> void:
	if not _warlord_alive:
		return
	_hb_stacks = mini(_hb_stacks + 1, HOT_BLOOD_MAX_STACKS)
	_hb_t = HOT_BLOOD_SECONDS


## Soldier._die reports here BEFORE it leaves Game.soldiers, so a dying Supernova triggers it too.
func on_soldier_died(dying: Soldier) -> void:
	if not _nova_alive:
		return
	_nova_team_t = NOVA_TEAM_SECONDS
	for s: Soldier in Game.soldiers:
		if s.nova and s != dying and not s.dead:
			s.start_nova_buff(NOVA_SELF_FRAC, NOVA_SELF_SECONDS)


## Soldiers that stand in for `victim` (Paladin Lord). Empty for guardians themselves.
func guardians_for(victim: Soldier) -> Array[Soldier]:
	if victim.guardian or guardians.is_empty():
		return []
	var out: Array[Soldier] = []
	for g in guardians:
		if is_instance_valid(g) and not g.dead:
			out.append(g)
	return out


## +damage share every soldier gets from Hot Blood (0 without a living War Drum Warlord).
func hot_blood_frac() -> float:
	return HOT_BLOOD_STEP * float(_hb_stacks) if _hb_t > 0.0 and _warlord_alive else 0.0


## Team part of Show Must Go On (0 when not active).
func nova_team_frac() -> float:
	return NOVA_TEAM_FRAC if _nova_team_t > 0.0 else 0.0
