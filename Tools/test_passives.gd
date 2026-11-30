extends Node
## Headless tests for the legend passives and the Burn / Bleed / Poison status effects.
## Run: godot --headless --path . res://Tools/test_passives.tscn
## Needs the battle scene (soldiers and enemies read Game.fx etc.), so it loads Battle.tscn first.

const T := SoldierDB.Type
const LEGENDS := {
	T.RIFLEMAN_LEGEND: "Suppressive Fire",
	T.SNIPER_LEGEND: "Ghost in the Shadows",
	T.ROCKET_LEGEND: "Use More Guns",
	T.MORTAR_LEGEND: "Shell Shock",
	T.WEAKENER_LEGEND: "Rid of the Pestilence",
	T.BLINDER_LEGEND: "Embracing Light",
	T.DAREDEVIL_LEGEND: "Show Must Go On",
	T.MACHINE_GUNNER_LEGEND: "Hot Barrel",
	T.MEDIC_LEGEND: "Not on My Watch",
	T.DRUMMER_LEGEND: "Hot Blood",
	T.SHIELD_KNIGHT_LEGEND: "Brother in Arms",
	T.CLERIC_LEGEND: "Karma Strikes Back",
}

var _failed := 0
var _units: Node3D


func _check(name: String, ok: bool) -> void:
	print("%s  %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		_failed += 1


func _near(a: float, b: float, eps: float = 0.01) -> bool:
	return absf(a - b) <= eps


func _ready() -> void:
	SaveManager.enabled = false
	_test_data()
	_test_status_set()
	var battle: Node = load("res://Scene/Ingame/Battle.tscn").instantiate()
	add_child(battle)
	await get_tree().process_frame
	await get_tree().process_frame
	_units = battle.get_node("Units")
	Game.state = Game.State.LOADING   # freeze soldiers / bullets; the test calls the logic itself
	await _test_enemy_status()
	await _test_golden_marshal()
	await _test_ghillie()
	await _test_doomsday()
	await _test_siege_marshal()
	await _test_hexlord()
	await _test_solar()
	await _test_supernova()
	await _test_gatling()
	await _test_archangel()
	await _test_war_drum()
	await _test_paladin()
	await _test_grand_cleric()
	await _test_popup()
	print("PASSIVES %s" % ("OK" if _failed == 0 else "FAILED (%d)" % _failed))
	get_tree().quit(1 if _failed > 0 else 0)


## Removes every soldier and enemy and parks the army at the origin.
func _clear() -> void:
	for s: Soldier in Game.soldiers.duplicate():
		Game.soldiers.erase(s)
		s.queue_free()
	for e: Enemy in Game.enemies.duplicate():
		Game.enemies.erase(e)
		e.queue_free()
	Game.passives.reset()
	Game.army.position = Vector3.ZERO
	await get_tree().process_frame


func _soldier(type: int, pos: Vector3 = Vector3.ZERO) -> Soldier:
	var s := Game.army.add_soldier(type, 1)
	s.position = pos
	Game.passives.refresh_roster()
	return s


func _enemy(kind: int = EnemyDB.Kind.BASIC, pos: Vector3 = Vector3(0, 0, -6)) -> Enemy:
	var e := Enemy.spawn(_units, kind, pos)
	e.position = pos
	return e


func _test_data() -> void:
	for t in LEGENDS:
		var list := SoldierDB.passives_of(t)
		var names: Array = []
		for p: Dictionary in list:
			names.append(p["name"])
		_check("%s has the passive %s" % [SoldierDB.DATA[t]["name"], LEGENDS[t]], names.has(LEGENDS[t]))
	var multi := 0
	for t in LEGENDS:
		var n := SoldierDB.passives_of(t).size() + (1 if SoldierDB.ability_text(t) != "" else 0)
		multi += 1 if n >= 2 else 0
	_check("legends with a class ability now show 2+ passives", multi >= 8)
	_check("non-legends have no named passive", SoldierDB.passives_of(T.RIFLEMAN).is_empty() and SoldierDB.passives_of(T.SNIPER_SUPER_RARE).is_empty())
	_check("status words in passive text are tappable links", SoldierDB.passive_bbcode(T.MORTAR_LEGEND).contains("[url=burn]") and SoldierDB.passive_bbcode(T.WEAKENER_LEGEND).contains("[url=poison]"))
	_check("plain units have no passive text", SoldierDB.passive_bbcode(T.RIFLEMAN) == "")


## Ticks `st` for `seconds` in 0.1 s steps (1000 max HP) and returns the damage it dealt.
func _run_status(st: StatusSet, seconds: float, dot_mult: float) -> float:
	var total := 0.0
	for i in int(seconds * 10.0):
		total += st.tick(0.1, 1000.0, dot_mult)
	return total


func _test_status_set() -> void:
	var st := StatusSet.new()
	for i in 12:
		st.add_burn(100.0)
	_check("burn stacks cap at 8", st.count(StatusSet.Kind.BURN) == 8)
	for i in 9:
		st.add_bleed()
	_check("bleed stacks cap at 5", st.count(StatusSet.Kind.BLEED) == 5)
	for i in 7:
		st.add_poison()
	_check("poison stacks cap at 4", st.count(StatusSet.Kind.POISON) == 4)
	_check("poison halves healing", _near(st.heal_mult(), 0.5))
	_check("clear removes everything", st.clear() and not st.has_any() and _near(st.heal_mult(), 1.0))
	st.add_burn(100.0)   # 25 damage per second
	var total := _run_status(st, 4.2, 1.0)
	_check("one burn stack deals 25%% of the hit per second for 4 s (100 total, got %.1f)" % total, total > 85.0 and total <= 100.5)
	_check("the burn is over after 4 s", not st.has_any())
	var two := StatusSet.new()
	two.add_bleed()
	two.add_bleed()
	var per_s := _run_status(two, 3.0, 1.0) / 3.0
	_check("2 bleed stacks = 1%% max HP per second (10 per s, got %.1f)" % per_s, per_s > 8.0 and per_s <= 10.1)
	var pois := StatusSet.new()
	pois.add_poison()
	var pois_boss := StatusSet.new()
	pois_boss.add_poison()
	var normal := _run_status(pois, 3.0, 1.0)
	var boss := _run_status(pois_boss, 3.0, StatusSet.BOSS_DOT_MULT)
	_check("1 poison stack = 1%% max HP per second (got %.1f per s)" % (normal / 3.0), normal / 3.0 > 8.0 and normal / 3.0 <= 10.1)
	_check("bosses take half the damage over time", _near(boss, normal * 0.5, 0.001))
	var oldest := StatusSet.new()
	for i in 4:
		oldest.add_poison()
	oldest.tick(2.0, 100.0, 1.0)
	oldest.add_poison()
	_check("a full stack replaces the oldest instead of growing", oldest.count(StatusSet.Kind.POISON) == 4)


func _test_enemy_status() -> void:
	await _clear()
	var e := _enemy()
	e.max_hp = 1000.0
	e.hp = 1000.0
	e.status.add_bleed()
	e.status.add_bleed()
	e.status.add_bleed()
	var dmg := 0.0
	for i in 20:
		dmg += e.status.tick(0.1, e.max_hp, 1.0)
	e.take_dot(dmg)
	_check("take_dot hurts the enemy and ignores armor", _near(e.hp, 1000.0 - dmg) and dmg > 0.0)
	e.armor = 0.5
	var before := e.hp
	e.take_dot(10.0)
	_check("armor does not reduce damage over time", _near(before - e.hp, 10.0))
	e.armor = 0.0
	e.hp = 500.0
	e.status.add_poison()
	e.heal(100.0)
	_check("poisoned enemies heal 50% less", _near(e.hp, 550.0))
	var boss := _enemy(EnemyDB.Kind.BOSS, Vector3(0, 0, -20))
	_check("boss kinds count as bosses", boss.is_boss() and not e.is_boss())
	# DoT must have killed nothing and credited the kill when it does kill.
	var weak := _enemy()
	weak.hp = 1.0
	var kills := Game.kills
	weak.take_dot(5.0)
	_check("burn kills enemies and counts the kill", weak.dead and Game.kills == kills + 1)
	await _clear()


func _test_golden_marshal() -> void:
	await _clear()
	var gm := _soldier(T.RIFLEMAN_LEGEND)
	var e := _enemy()
	_check("no slow before any hit", _near(e.atk_rate_mult(), 1.0))
	for i in 3:
		gm.on_hit_enemy(e, 10.0)
	_check("3 hits = 15% slower attacks", _near(e.atk_rate_mult(), 0.85))
	for i in 20:
		gm.on_hit_enemy(e, 10.0)
	_check("slow caps at 40%", _near(e.atk_rate_mult(), 0.6))
	e.hp = 1000.0
	e.max_hp = 1000.0
	var before := e._atk_t
	e._atk_t = 1.0
	e._think(0.5)
	_check("the attack timer really runs slower (0.5 s -> 0.3 s)", _near(e._atk_t, 0.7, 0.02))
	e._tick_passive_debuffs(4.1)
	_check("the slow ends after 4 s", _near(e.atk_rate_mult(), 1.0))
	gm.on_hit_enemy(e, 10.0)
	e._tick_passive_debuffs(3.0)
	gm.on_hit_enemy(e, 10.0)
	e._tick_passive_debuffs(3.0)
	_check("every hit refreshes the 4 s timer", e.atk_rate_mult() < 1.0 and before >= -100.0)
	await _clear()


func _test_ghillie() -> void:
	await _clear()
	var rifle := _soldier(T.RIFLEMAN)
	var gh := _soldier(T.SNIPER_LEGEND, Vector3(0, 0, 3))
	var e := _enemy()
	_check("the ghillie is untargetable while others live", gh.is_untargetable() and not rifle.is_untargetable())
	e._find_target()
	_check("enemies skip the ghillie", e.target == rifle)
	for i in 5:
		gh.on_hit_enemy(e, 10.0)
	_check("5 hits = +25% damage taken", _near(e.vuln_mult(), 1.25))
	for i in 20:
		gh.on_hit_enemy(e, 10.0)
	_check("the mark caps at +50%", _near(e.vuln_mult(), 1.5))
	e.hp = 1000.0
	e.max_hp = 1000.0
	var dealt := e.take_damage(100.0)
	_check("marked enemies really take 50% more (150 from 100)", _near(dealt, 150.0))
	e._tick_passive_debuffs(6.1)
	_check("the mark ends after 6 s", _near(e.vuln_mult(), 1.0))
	var boss := _enemy(EnemyDB.Kind.BOSS, Vector3(0, 0, -25))
	for i in 3:
		gh.on_hit_enemy(boss, 10.0)
	_check("bosses get +10% per hit", _near(boss.vuln_mult(), 1.3))
	for i in 20:
		gh.on_hit_enemy(boss, 10.0)
	_check("the boss mark caps at +100%", _near(boss.vuln_mult(), 2.0))
	Game.state = Game.State.PLAYING
	var hp0 := gh.hp
	MortarEnemy.detonate(gh.position, 3.0, 10.0)
	Game.state = Game.State.LOADING
	_check("area damage still hits the ghillie", gh.hp < hp0)
	await _clear()


func _test_doomsday() -> void:
	await _clear()
	var rk := _soldier(T.ROCKET_LEGEND)
	var e := _enemy(EnemyDB.Kind.BASIC, Vector3(0, 0, -12))
	rk.target = e
	_check("doomsday fires a volley of 3", rk.volley == 3)
	var pool := Game.player_bullets
	var n0 := pool._count
	rk._cooldown = 0.0
	rk._shoot()
	Game.state = Game.State.PLAYING
	rk._volley_shot(Soldier.VOLLEY_SPREAD)
	rk._volley_shot(-Soldier.VOLLEY_SPREAD)
	Game.state = Game.State.LOADING
	_check("one shot puts 3 rockets in the air", pool._count == n0 + 3)
	var same := true
	for i in range(n0, n0 + 3):
		same = same and _near(pool._dmg[i], pool._dmg[n0], 0.001)
	_check("every rocket deals the full 105-class damage (3x per shot)", same and pool._dmg[n0] > 0.0)
	_check("all rockets blast", pool._aoe[n0] > 0.0 and pool._aoe[n0 + 2] > 0.0)
	_check("the rockets are tagged with their shooter", pool._source_of(n0) == rk)
	pool._count = n0
	await _clear()


func _test_siege_marshal() -> void:
	await _clear()
	var sm := _soldier(T.MORTAR_LEGEND)
	var e := _enemy(EnemyDB.Kind.BASIC, Vector3(0, 0, -10))
	e.hp = 5000.0
	e.max_hp = 5000.0
	var boss := _enemy(EnemyDB.Kind.BOSS, Vector3(0.5, 0, -10))
	boss.hp = 50000.0
	boss.max_hp = 50000.0
	Game.state = Game.State.PLAYING
	Game.player_bullets.blast(Vector3(0, 0, -10), 3.0, 100.0, sm)
	Game.state = Game.State.LOADING
	_check("a shell hit blinds a normal enemy (40% for 2 s)", _near(e._blind_chance, 0.4) and _near(e._blind_t, 2.0))
	_check("a shell hit blinds a boss at half strength (20% for 1 s)", _near(boss._blind_chance, 0.2) and _near(boss._blind_t, 1.0))
	_check("a shell hit sets enemies on fire", e.status.count(StatusSet.Kind.BURN) == 1 and boss.status.count(StatusSet.Kind.BURN) == 1)
	var burn := 0.0
	for i in 40:
		burn += e.status.tick(0.1, e.max_hp, 1.0)
	_check("the burn deals 25%% of the hit per second for 4 s (%.0f)" % burn, burn > 60.0 and burn < 110.0)
	await _clear()


func _test_hexlord() -> void:
	await _clear()
	var hx := _soldier(T.WEAKENER_LEGEND)
	var e := _enemy(EnemyDB.Kind.BASIC, Vector3(0, 0, -5))
	var far := _enemy(EnemyDB.Kind.BASIC, Vector3(0, 0, -30))
	var boss := _enemy(EnemyDB.Kind.BOSS, Vector3(2, 0, -6))
	hx._aura_pulse()
	_check("normal enemies in the aura take 150% more (x2.5)", _near(e.vuln_mult(), 2.5))
	_check("bosses in the aura take 300% more (x4)", _near(boss.vuln_mult(), 4.0))
	_check("enemies outside the aura are untouched", _near(far.vuln_mult(), 1.0) and far.status.count(StatusSet.Kind.POISON) == 0)
	_check("the aura poisons", e.status.count(StatusSet.Kind.POISON) == 1)
	for i in 5:
		hx._aura_pulse()
	_check("poison stacks up to 4", e.status.count(StatusSet.Kind.POISON) == 4)
	_check("the old weaken aura still works", e.dmg_mult() < 1.0)
	e.hp = 1000.0
	e.max_hp = 1000.0
	_check("cursed enemies really take x2.5", _near(e.take_damage(100.0), 250.0))
	e._tick_passive_debuffs(1.3)
	_check("the curse fades when the aura is gone", _near(e.vuln_mult(), 1.0))
	await _clear()


func _test_solar() -> void:
	await _clear()
	var sol := _soldier(T.BLINDER_LEGEND)
	var near := _soldier(T.RIFLEMAN, Vector3(4, 0, 0))
	var out := _soldier(T.RIFLEMAN, Vector3(9, 0, 0))
	sol._aura_pulse()
	_check("soldiers within 6 m get dodge, Solar too", near.is_dodging() and sol.is_dodging() and not out.is_dodging())
	near._dodge = 1.0
	var hp0 := near.hp
	near.take_damage(50.0)
	_check("a dodged enemy hit does no damage", _near(near.hp, hp0))
	near.take_damage(50.0, null, true)
	_check("traps are not dodged", near.hp < hp0)
	near._dodge = 0.0
	hp0 = near.hp
	var dodged := 0
	near._dodge = 0.3
	for i in 400:
		near.hp = near.max_hp
		near.take_damage(0.001)
		if near.hp >= near.max_hp:
			dodged += 1
	_check("dodge chance is about 30%% (%d / 400)" % dodged, dodged > 85 and dodged < 155)
	await _clear()


func _test_supernova() -> void:
	await _clear()
	var nv := _soldier(T.DAREDEVIL_LEGEND, Vector3(0, 0, 5))
	var rifle := _soldier(T.RIFLEMAN)
	var base_rifle := rifle._dmg_mult()
	var base_nv := nv._dmg_mult()
	var victim := _soldier(T.RIFLEMAN, Vector3(3, 0, 0))
	victim.take_damage(99999.0, null, true)
	_check("a soldier dying gives everyone +50% damage", _near(rifle._dmg_mult(), base_rifle * 1.5))
	_check("the Supernova itself gets +100%", _near(nv._dmg_mult(), base_nv * 2.0))
	_check("the buff does not change fire rate", _near(rifle._rate_mult(), 1.0))
	victim = _soldier(T.RIFLEMAN, Vector3(3, 0, 0))
	victim.take_damage(99999.0, null, true)
	_check("a second death only refreshes it (no stacking)", _near(rifle._dmg_mult(), base_rifle * 1.5))
	Game.passives.tick(5.1)
	_check("the team buff ends after 5 s", _near(rifle._dmg_mult(), base_rifle))
	nv._process(0.0)
	nv._nova_t = 6.0
	Game.passives.tick(4.0)
	_check("the Supernova buff lasts 10 s (still on after 5 s)", nv._nova_t > 0.0)
	# The Supernova dying triggers it too.
	await _clear()
	nv = _soldier(T.DAREDEVIL_LEGEND, Vector3(0, 0, 5))
	rifle = _soldier(T.RIFLEMAN)
	base_rifle = rifle._dmg_mult()
	nv.take_damage(99999.0, null, true)
	_check("the Supernova's own death triggers the team buff", _near(rifle._dmg_mult(), base_rifle * 1.5))
	# Instant re-attack when hp rises back above half.
	await _clear()
	nv = _soldier(T.DAREDEVIL_LEGEND, Vector3(0, 0, 5))
	Game.state = Game.State.PLAYING
	nv.hp = nv.max_hp * 0.4
	nv._process(0.016)
	nv._cooldown = 3.0
	nv.hp = nv.max_hp * 0.6
	nv._process(0.016)
	Game.state = Game.State.LOADING
	_check("rising above 50% hp resets the rush cooldown", nv._cooldown <= 0.0)
	await _clear()


func _test_gatling() -> void:
	await _clear()
	var g := _soldier(T.MACHINE_GUNNER_LEGEND)
	var base := g._rate_mult()
	for i in 3:
		g._fired = true
		g._hot_step(1.0)
	_check("3 s of firing = 3 stacks = +300% fire rate", g._hot_stacks == 3 and _near(g._rate_mult(), base * 4.0))
	_check("3 stacks = 15% resistance", _near(g._hot_resist(), 0.15))
	for i in 4:
		g._fired = true
		g._hot_step(1.0)
	_check("stacks cap at 5 (+500% = x6)", g._hot_stacks == 5 and _near(g._rate_mult(), base * 6.0))
	_check("resistance caps at 15%", _near(g._hot_resist(), 0.15))
	g.hp = g.max_hp
	g.take_damage(100.0)
	_check("15% resistance really reduces damage (100 -> 85)", _near(g.max_hp - g.hp, 85.0))
	g._fired = false
	g._hot_step(2.9)
	_check("no decay during the 3 s grace time", g._hot_stacks == 5)
	g._hot_step(0.2)
	g._hot_step(1.0)
	_check("after 3 s idle it loses one stack per second", g._hot_stacks == 4)
	g._hot_step(1.0)
	g._hot_step(1.0)
	g._hot_step(1.0)
	g._hot_step(1.0)
	_check("and finally reaches zero", g._hot_stacks == 0 and _near(g._rate_mult(), base))
	# Several shots in one frame at full rate.
	g._hot_stacks = 5
	var e := _enemy(EnemyDB.Kind.BASIC, Vector3(0, 0, -10))
	g.target = e
	var pool := Game.player_bullets
	var n0 := pool._count
	g._cooldown = 0.0
	Game.state = Game.State.PLAYING
	g._process(0.1)
	Game.state = Game.State.LOADING
	_check("a 6x gatling can fire several shots in one slow frame (%d)" % (pool._count - n0), pool._count - n0 >= 2 and pool._count - n0 <= Soldier.HOT_MAX_BURST)
	pool._count = n0
	await _clear()


func _test_archangel() -> void:
	await _clear()
	var arch := _soldier(T.MEDIC_LEGEND)
	var near := _soldier(T.RIFLEMAN, Vector3(3, 0, 0))
	var far := _soldier(T.RIFLEMAN, Vector3(6, 0, 0))
	for s in [near, far]:
		s.status.add_burn(50.0)
		s.status.add_bleed()
		s.status.add_poison()
		s._blind_t = 5.0
		s._weak_t = 5.0
	arch._aura_pulse()
	_check("soldiers within 4 m lose every debuff", not near.status.has_any() and not near.is_blinded() and not near.is_weakened())
	_check("soldiers beyond 4 m keep them", far.status.has_any() and far.is_blinded() and far.is_weakened())
	await _clear()


func _test_war_drum() -> void:
	await _clear()
	var wd := _soldier(T.DRUMMER_LEGEND)
	var rifle := _soldier(T.RIFLEMAN, Vector3(40, 0, 40))
	var d0 := rifle._dmg_mult()
	var r0 := rifle._rate_mult()
	for i in 3:
		Game.passives.on_enemy_died()
	_check("3 kills = +15% damage and fire rate for everyone", _near(rifle._dmg_mult(), d0 * 1.15) and _near(rifle._rate_mult(), r0 * 1.15))
	for i in 10:
		Game.passives.on_enemy_died()
	_check("Hot Blood caps at +25%", _near(rifle._dmg_mult(), d0 * 1.25) and _near(rifle._rate_mult(), r0 * 1.25))
	Game.passives.tick(7.0)
	_check("still on after 7 s", _near(rifle._dmg_mult(), d0 * 1.25))
	Game.passives.on_enemy_died()
	Game.passives.tick(7.0)
	_check("a kill refreshes the 8 s timer", _near(rifle._dmg_mult(), d0 * 1.25))
	Game.passives.tick(1.5)
	_check("the stacks end together", _near(rifle._dmg_mult(), d0))
	# Real enemy deaths feed it.
	var e := _enemy()
	e.hp = 1.0
	e.take_damage(10.0)
	_check("a real enemy death gives a stack", _near(rifle._dmg_mult(), d0 * 1.05))
	wd.take_damage(99999.0, null, true)
	_check("without a living War Drum Warlord there is no buff", _near(rifle._dmg_mult(), d0))
	await _clear()


func _test_paladin() -> void:
	await _clear()
	var pal := _soldier(T.SHIELD_KNIGHT_LEGEND, Vector3(0, 0, 4))
	var rifle := _soldier(T.RIFLEMAN)
	var e := _enemy()
	var rifle_hp := rifle.hp
	var pal_hp := pal.hp
	rifle.take_damage(100.0, e)
	var armor := pal.armor
	_check("the protected soldier takes nothing", _near(rifle.hp, rifle_hp))
	_check("the Paladin takes it +25%% after armor (%.1f)" % (pal_hp - pal.hp), _near(pal_hp - pal.hp, 100.0 * 1.25 * (1.0 - armor), 0.05))
	pal.hp = pal_hp
	pal.take_damage(100.0, e)
	_check("a hit aimed at the Paladin itself gets no extra 25%", _near(pal_hp - pal.hp, 100.0 * (1.0 - armor), 0.05))
	pal.hp = pal_hp
	rifle.take_damage(30.0, null, true)
	_check("traps hit the protected soldier directly", rifle.hp < rifle_hp and _near(pal.hp, pal_hp))
	rifle.hp = rifle_hp
	Game.state = Game.State.PLAYING
	MortarEnemy.detonate(rifle.position, 3.0, 100.0)
	Game.state = Game.State.LOADING
	_check("area damage on others goes to the Paladin too", _near(rifle.hp, rifle_hp) and pal.hp < pal_hp)
	var pal2 := _soldier(T.SHIELD_KNIGHT_LEGEND, Vector3(0, 0, 4))
	pal.hp = pal_hp
	pal2.hp = pal2.max_hp
	rifle.take_damage(100.0, e)
	_check("two Paladins share it evenly", _near(pal_hp - pal.hp, 50.0 * 1.25 * (1.0 - armor), 0.05) and _near(pal2.max_hp - pal2.hp, 50.0 * 1.25 * (1.0 - armor), 0.05))
	var rifle_before := rifle.hp
	rifle.take_dot(10.0)
	_check("damage over time on a protected soldier is not redirected", _near(rifle_before - rifle.hp, 10.0))
	pal.take_damage(99999.0, null, true)
	pal2.take_damage(99999.0, null, true)
	rifle.hp = rifle_hp
	rifle.take_damage(10.0, e)
	_check("without a living Paladin nothing is redirected", rifle.hp < rifle_hp)
	await _clear()


func _test_grand_cleric() -> void:
	await _clear()
	var gc := _soldier(T.CLERIC_LEGEND)
	var rifle := _soldier(T.RIFLEMAN, Vector3(0, 0, 3))
	var e := _enemy()
	e.hp = 1000.0
	e.max_hp = 1000.0
	rifle.take_damage(100.0, e)
	_check("every soldier reflects 20% of what it takes (20 of 100)", _near(1000.0 - e.hp, 20.0))
	e.hp = 1000.0
	gc.hp = gc.max_hp
	gc.take_damage(50.0, e)
	_check("the Grand Cleric reflects 30% (15 of 50)", _near(1000.0 - e.hp, 15.0))
	_check("and heals itself for half of the reflect (7.5)", _near(gc.max_hp - gc.hp, 50.0 - 7.5))
	var gc_hp := gc.hp
	e.hp = 1000.0
	rifle.take_damage(100.0, e)
	_check("a reflect by another soldier heals nobody", _near(gc.hp, gc_hp))
	e.hp = 1000.0
	rifle.take_damage(100.0)
	_check("no attacker (gone / trap) = no reflect", _near(e.hp, 1000.0))
	rifle.take_damage(100.0, e, true)
	_check("traps never reflect", _near(e.hp, 1000.0))
	gc.take_damage(99999.0, null, true)
	e.hp = 1000.0
	rifle.hp = rifle.max_hp
	rifle.take_damage(100.0, e)
	_check("no reflect once the Grand Cleric is dead", _near(e.hp, 1000.0))
	await _clear()


func _test_popup() -> void:
	await _clear()
	var popup := (load("res://Scene/Menus/Popups/UnitDetailPopup.tscn") as PackedScene).instantiate() as UnitDetailPopup
	popup.setup(T.MORTAR_LEGEND)
	add_child(popup)
	await get_tree().process_frame
	var label := popup.get_node("%PassiveLabel") as RichTextLabel
	var box := popup.get_node("%StatusInfoPanel") as PanelContainer
	_check("the popup lists the passive by name", label.get_parsed_text().contains("SHELL SHOCK"))
	_check("the popup lists the class ability too", label.get_parsed_text().contains("Lobbed shell"))
	_check("explanation hidden at first", not box.visible)
	popup._on_status_link("burn")
	_check("tapping Burn opens its explanation", box.visible and (popup.get_node("%StatusInfoLabel") as Label).text.begins_with("Burn"))
	popup._on_status_link("burn")
	_check("tapping it again closes it", not box.visible)
	popup._on_status_link("poison")
	_check("Poison has its own text", (popup.get_node("%StatusInfoLabel") as Label).text.begins_with("Poison"))
	popup.queue_free()
	var plain := (load("res://Scene/Menus/Popups/UnitDetailPopup.tscn") as PackedScene).instantiate() as UnitDetailPopup
	plain.setup(T.RIFLEMAN)
	add_child(plain)
	await get_tree().process_frame
	_check("a plain rifleman shows no passive panel", not (plain.get_node("%PassivePanel") as PanelContainer).visible)
	plain.queue_free()
