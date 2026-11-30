extends Node
## Headless tests for the Daredevil (rush + explode, stealth) and the Cleric (hit heal, hp band).
## Run: godot --headless --path . res://Tools/test_daredevil_cleric.tscn
## Needs the battle scene (soldiers and enemies read Game.fx etc.), so it loads Battle.tscn first.

const T := SoldierDB.Type
const DAREDEVILS := [T.DAREDEVIL_COMMON, T.DAREDEVIL_RARE, T.DAREDEVIL_SUPER_RARE, T.DAREDEVIL_LEGEND]
const CLERICS := [T.CLERIC_COMMON, T.CLERIC_RARE, T.CLERIC_SUPER_RARE, T.CLERIC_LEGEND]
const SHIELDS := [T.SHIELD_KNIGHT, T.SHIELD_KNIGHT_RARE, T.SHIELD_KNIGHT_SUPER_RARE, T.SHIELD_KNIGHT_LEGEND]

var _failed := 0


func _check(name: String, ok: bool) -> void:
	print("%s  %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		_failed += 1


func _ready() -> void:
	SaveManager.enabled = false
	_test_data()
	var battle: Node = load("res://Scene/Ingame/Battle.tscn").instantiate()
	add_child(battle)
	await get_tree().process_frame
	await get_tree().process_frame
	var units: Node3D = battle.get_node("Units")
	Game.state = Game.State.LOADING   # freeze soldiers / bullets; the test calls the logic itself
	await _test_stealth(units)
	await _test_rush(units)
	await _test_cleric_heal(units)
	print("DAREDEVIL_CLERIC %s" % ("OK" if _failed == 0 else "FAILED (%d)" % _failed))
	get_tree().quit(1 if _failed > 0 else 0)


func _test_data() -> void:
	var dmg := [16.0, 25.0, 40.0, 54.0]
	for i in 4:
		var c: Dictionary = SoldierDB.DATA[CLERICS[i]]
		var rank: StringName = c["rank"]
		var knight_hp := float(SoldierDB.DATA[SHIELDS[i]]["health"])
		var tougher_than_all_others := true
		for t in SoldierDB.DATA:
			var o: Dictionary = SoldierDB.DATA[t]
			if o["rank"] == rank and not SHIELDS.has(t) and not CLERICS.has(t) and not DAREDEVILS.has(t):
				tougher_than_all_others = tougher_than_all_others and float(c["health"]) > float(o["health"])
		_check("%s: hp below its Shield Knight, above every other %s unit" % [c["name"], rank], float(c["health"]) < knight_hp and tougher_than_all_others)
		_check("%s: damage %d, class unique, melee, heals half the damage" % [c["name"], int(dmg[i])], is_equal_approx(float(c["damage"]), dmg[i]) and c["class"] == &"unique" and bool(c["melee"]) and is_equal_approx(float(c["hit_heal"]), 0.5))
		var d: Dictionary = SoldierDB.DATA[DAREDEVILS[i]]
		_check("%s: glass cannon (hp %d), explosive class, rearmost row, stealth" % [d["name"], int(d["health"])], d["class"] == &"explosive" and int(d["row"]) == 4 and bool(d["stealth"]) and float(d["health"]) < float(SoldierDB.DATA[CLERICS[i]]["health"]) * 0.5)
	_check("daredevil ranks escalate (hp, blast damage, blast radius)", _escalates(DAREDEVILS, "health") and _escalates(DAREDEVILS, "damage") and _escalates(DAREDEVILS, "aoe"))
	_check("cleric ranks escalate (hp, damage, heal radius)", _escalates(CLERICS, "health") and _escalates(CLERICS, "damage") and _escalates(CLERICS, "heal_range"))
	_check("ability texts exist", SoldierDB.ability_text(T.DAREDEVIL_COMMON) != "" and SoldierDB.ability_text(T.CLERIC_COMMON).contains("heals"))
	var max_row := 0
	for t in SoldierDB.DATA:
		if not DAREDEVILS.has(t):
			max_row = maxi(max_row, int(SoldierDB.DATA[t]["row"]))
	_check("daredevil row is behind every other class", int(SoldierDB.DATA[T.DAREDEVIL_COMMON]["row"]) > max_row)


func _escalates(types: Array, key: String) -> bool:
	for i in range(1, types.size()):
		if float(SoldierDB.DATA[types[i]][key]) <= float(SoldierDB.DATA[types[i - 1]][key]):
			return false
	return true


## Moves every other soldier far away so only the soldiers under test matter.
func _park_others(keep: Array) -> void:
	for s in Game.soldiers:
		if not keep.has(s):
			s.position = Vector3(40, 0, 40)


func _test_stealth(units: Node3D) -> void:
	var army := Game.army
	var rifle := army.add_soldier(T.RIFLEMAN, 1)
	var dare := army.add_soldier(T.DAREDEVIL_COMMON, 1)
	await get_tree().process_frame
	army.position = Vector3.ZERO
	_park_others([dare])
	rifle.position = Vector3(0, 0, -12)
	dare.position = Vector3(0, 0, -3)
	var e := Enemy.spawn(units, EnemyDB.Kind.BASIC, Vector3(0, 0, -6))
	await get_tree().process_frame
	_check("daredevil is untargetable while other soldiers live", dare.is_untargetable() and not rifle.is_untargetable())
	e.position = Vector3(0, 0, -6)
	e._find_target()
	_check("enemy ignores the closer hidden daredevil", e.target != null and e.target != dare)
	var saved: Array = Game.soldiers.duplicate()
	Game.soldiers.assign([dare])
	_check("alone, the daredevil is targetable again", not dare.is_untargetable())
	e._find_target()
	_check("enemy targets a lone daredevil", e.target == dare)
	Game.soldiers.assign(saved)
	var a := Vector3(0, 0.5, -3.0)
	var b := Vector3(0, 0.5, -2.0)
	_check("direct enemy bullets pass a hidden daredevil", not Game.enemy_bullets._hit_soldiers(0, a, b))
	Game.state = Game.State.PLAYING   # MortarEnemy.detonate only works while playing; no frame runs in between
	var hp0 := dare.hp
	MortarEnemy.detonate(dare.position, 3.0, 10.0)
	Game.state = Game.State.LOADING
	_check("area attacks still hit a hidden daredevil", dare.hp < hp0)
	army.rebuild_formation()
	var back := true
	for s in Game.soldiers:
		back = back and dare.slot.z >= s.slot.z
	_check("formation puts the daredevil in the back row", back)
	e.queue_free()
	await get_tree().process_frame


func _test_rush(units: Node3D) -> void:
	var army := Game.army
	var dare := army.add_soldier(T.DAREDEVIL_RARE, 1)
	await get_tree().process_frame
	army.position = Vector3.ZERO
	_park_others([dare])
	dare.position = Vector3(0, 0, 0)
	var e := Enemy.spawn(units, EnemyDB.Kind.BASIC, Vector3(1, 0, -9))
	await get_tree().process_frame
	e.position = Vector3(1, 0, -9)
	var e_hp := e.hp
	var start_hp := dare.hp
	dare.target = e
	dare._cooldown = 0.0
	dare._rush_step(0.016)
	_check("rush starts when ready and a target is in range", dare._rush == Soldier.Rush.DASH)
	var steps := 0
	while dare._rush == Soldier.Rush.DASH and steps < 200:
		dare._rush_step(0.05)
		steps += 1
	_check("daredevil reaches the enemy and blows up (%d steps)" % steps, dare._rush == Soldier.Rush.FLY and steps < 200)
	_check("the blast hurt the enemy", e.hp < e_hp)
	_check("the blast cost half of the current hp", is_equal_approx(dare.hp, start_hp * 0.5))
	_check("rush cooldown is 1 / rushes per second (5 s)", is_equal_approx(dare._cooldown, 5.0))
	steps = 0
	var peak := 0.0
	while dare._rush == Soldier.Rush.FLY and steps < 100:
		dare._rush_step(0.05)
		peak = maxf(peak, dare.position.y)
		steps += 1
	_check("thrown back through the air to its slot", dare._rush == Soldier.Rush.IDLE and peak > 1.0 and dare.position.distance_to(dare._slot_goal()) < 0.05)
	_check("body flip and height reset after the flight", is_zero_approx(dare._body.rotation.x) and is_zero_approx(dare.position.y))
	dare.hp = 40.0
	dare._detonate()
	_check("second blast halves the current hp again (40 -> 20)", is_equal_approx(dare.hp, 20.0))
	dare._end_rush()
	dare.hp = 1.5
	dare._detonate()
	_check("blast never kills: hp stops at 1", is_equal_approx(dare.hp, 1.0) and not dare.dead)
	dare._end_rush()
	dare._detonate()
	_check("at 1 hp the blast leaves 1 hp", is_equal_approx(dare.hp, 1.0) and not dare.dead)
	dare._end_rush()
	e.queue_free()
	await get_tree().process_frame


func _test_cleric_heal(units: Node3D) -> void:
	var army := Game.army
	var cleric := army.add_soldier(T.CLERIC_COMMON, 1)
	var near := army.add_soldier(T.RIFLEMAN, 1)
	var far := army.add_soldier(T.RIFLEMAN, 1)
	await get_tree().process_frame
	army.position = Vector3.ZERO
	_park_others([cleric, near, far])
	cleric.position = Vector3(0, 0, 0)
	near.position = Vector3(2, 0, 0)
	far.position = Vector3(20, 0, 0)
	near.hp = near.max_hp - 50.0
	far.hp = far.max_hp - 50.0
	cleric.hp = cleric.max_hp - 50.0
	var e := Enemy.spawn(units, EnemyDB.Kind.ARMORED, Vector3(0, 0, -2))
	await get_tree().process_frame
	e.position = Vector3(0, 0, -2)
	cleric.target = e
	var dmg := 16.0
	var near0 := near.hp
	var far0 := far.hp
	var self0 := cleric.hp
	var e_hp := e.hp
	cleric._melee_hit(dmg)
	_check("the hit damaged the enemy", e.hp < e_hp)
	_check("a hit heals allies in range for half of the damage (+8)", is_equal_approx(near.hp - near0, 8.0))
	_check("the cleric heals itself too", is_equal_approx(cleric.hp - self0, 8.0))
	_check("allies out of range are not healed", is_equal_approx(far.hp, far0))
	near.hp = near.max_hp - 3.0
	cleric._melee_hit(dmg)
	_check("healing never goes above max hp", is_equal_approx(near.hp, near.max_hp))
	e.queue_free()
	await get_tree().process_frame
