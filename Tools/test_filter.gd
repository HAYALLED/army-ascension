extends Node
## Headless test for the class | name search | rank filter bar on the Soldiers tab and Prepare your army,
## its picker popup, and the ad check boxes of the shop gold chest.
## Run: godot --headless --path . res://Tools/test_filter.tscn

var _failed := 0


func _check(name: String, ok: bool) -> void:
	print("%s  %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		_failed += 1


func _ready() -> void:
	SaveManager.enabled = false
	PlayerData.reset_to_defaults()
	await _test_soldiers_page()
	await _test_formation()
	await _test_picker()
	await _test_ad_boxes()
	PlayerData.reset_to_defaults()
	get_tree().quit(0 if _failed == 0 else 1)


func _visible(grid: Container) -> Array:
	return grid.get_children().filter(func(c: Node) -> bool: return (c as Control).visible)


func _bar(root: Node) -> UnitFilterBar:
	return root.find_child("FilterBar", true, false) as UnitFilterBar


func _test_soldiers_page() -> void:
	var page := load("res://Scene/Menus/Pages/SoldiersPage.tscn").instantiate() as SoldiersPage
	add_child(page)
	await get_tree().process_frame
	var grid := page.get_node("%Grid") as GridContainer
	var bar := _bar(page)
	_check("filter bar is a node of the scene", bar != null and bar.get_node("%ClassButton") != null and bar.get_node("%SearchField") != null and bar.get_node("%RankButton") != null)
	var row := bar.get_node("Row") as HBoxContainer
	_check("row order is class | name search | rank", row.get_child(0).name == &"ClassButton" and row.get_child(1).name == &"SearchBox" and row.get_child(2).name == &"RankButton")
	var all := _visible(grid).size()
	_check("soldiers tab lists %d units, owned and locked" % all, all == SoldierDB.listed_types().size() and all > PlayerData.owned_types().size())
	bar.set_class(&"support")
	var support := _visible(grid).size()
	var want := 0
	for t in SoldierDB.listed_types():
		want += int(SoldierDB.DATA[t]["class"] == &"support")
	_check("class filter shows only that class (%d)" % support, support == want and support > 0 and support < all)
	_check("class button shows the choice", (bar.get_node("%ClassButton") as Button).text == "Support" and (bar.get_node("%ClassButton") as Button).theme_type_variation == &"FilterDropActive")
	bar.set_rank(&"rare")
	var both := _visible(grid).size()
	_check("class + rank combine (AND)", both > 0 and both < support)
	bar.set_rank(&"")
	_check("clearing the rank restores the class list", _visible(grid).size() == support)
	bar.set_class(&"")
	_check("no filter = everything again", _visible(grid).size() == all)
	_check("idle button shows its label", (bar.get_node("%ClassButton") as Button).text == "CLASS" and (bar.get_node("%RankButton") as Button).text == "RANK")
	bar.set_query("  MORTAR ")
	var named := _visible(grid).size()
	var want_named := 0
	for t in SoldierDB.listed_types():
		want_named += int(str(SoldierDB.DATA[t]["name"]).to_lower().contains("mortar"))
	_check("name search ignores case and outer spaces (%d)" % named, named == want_named and named > 0 and named < all)
	_check("clear button shows while text is typed", (bar.get_node("%ClearButton") as TextureButton).visible)
	bar.set_class(&"explosive")
	_check("name + class combine", _visible(grid).size() <= named)
	bar.set_class(&"")
	(bar.get_node("%ClearButton") as TextureButton).pressed.emit()
	_check("clear button empties the search", (bar.get_node("%SearchField") as LineEdit).text == "" and _visible(grid).size() == all and not (bar.get_node("%ClearButton") as TextureButton).visible)
	bar.set_query("zzzz-none")
	_check("no match hides every card", _visible(grid).is_empty())
	page.queue_free()


func _test_formation() -> void:
	var pop := load("res://Scene/Menus/Popups/FormationPopup.tscn").instantiate() as FormationPopup
	add_child(pop)
	await get_tree().process_frame
	var grid := pop.get_node("%Grid") as GridContainer
	var owned := PlayerData.owned_types().size()
	_check("prepare your army lists owned units only", _visible(grid).size() == owned)
	var bar := _bar(pop)
	_check("prepare your army has the filter bar in its scene", bar != null)
	var first_class: StringName = SoldierDB.DATA[PlayerData.owned_types()[0]]["class"]
	bar.set_class(first_class)
	var shown := _visible(grid).size()
	_check("filter narrows the owned list (%d of %d)" % [shown, owned], shown > 0 and shown <= owned)
	bar.set_class(&"")
	var first_name := str(SoldierDB.DATA[PlayerData.owned_types()[0]]["name"])
	bar.set_query(first_name.substr(0, 4))
	_check("name search works in prepare your army", _visible(grid).size() >= 1)
	pop.queue_free()


func _test_picker() -> void:
	var page := load("res://Scene/Menus/Pages/SoldiersPage.tscn").instantiate() as SoldiersPage
	add_child(page)
	await get_tree().process_frame
	var bar := _bar(page)
	var class_button := bar.get_node("%ClassButton") as Button
	class_button.pressed.emit()
	await get_tree().process_frame
	var pickers := _pickers()
	_check("class button opens the picker", pickers.size() == 1)
	var picker := pickers[0] as FilterPicker
	var grid := picker.get_node("%Grid") as GridContainer
	_check("picker lists every class", grid.get_child_count() == UnitClassDB.get_sorted().size())
	_check("show all is hidden while nothing is chosen", not (picker.get_node("%AllButton") as Button).visible)
	(grid.get_child(1) as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var chosen: UnitClassData = UnitClassDB.get_sorted()[1]
	_check("tapping an option sets the class", (class_button.text == chosen.display_name) and _pickers().is_empty())
	class_button.pressed.emit()
	await get_tree().process_frame
	picker = _pickers()[0] as FilterPicker
	_check("chosen option is highlighted", (picker.get_node("%Grid").get_child(1) as Button).theme_type_variation == &"ButtonPrimary" and (picker.get_node("%AllButton") as Button).visible)
	(picker.get_node("%Grid").get_child(1) as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check("tapping the chosen option again clears it", class_button.text == "CLASS")
	var rank_button := bar.get_node("%RankButton") as Button
	rank_button.pressed.emit()
	await get_tree().process_frame
	picker = _pickers()[0] as FilterPicker
	_check("rank picker lists every rank", picker.get_node("%Grid").get_child_count() == RankDB.get_sorted().size())
	(picker.get_node("%CloseButton") as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check("closing the picker changes nothing", rank_button.text == "RANK" and _pickers().is_empty())
	page.queue_free()


func _pickers() -> Array:
	return get_children().filter(func(n: Node) -> bool: return n is FilterPicker)


func _test_ad_boxes() -> void:
	var offer := load("res://Scene/UI/Components/ShopOffer.tscn").instantiate() as ShopOffer
	offer.show_progress = true
	add_child(offer)
	await get_tree().process_frame
	var progress := offer.get_node("%Progress") as AdProgress
	_check("ad boxes are visible on the gold chest card", progress.visible and progress.get_child_count() == 5)
	var checked := func() -> int:
		var n := 0
		for box: TextureRect in progress.get_children():
			n += int(box.visible and box.texture == progress.on_texture)
		return n
	offer.set_progress(0, 5)
	_check("0 watched = 0 checked", checked.call() == 0)
	offer.set_progress(3, 5)
	_check("3 watched = 3 checked", checked.call() == 3)
	offer.set_progress(5, 5)
	_check("5 watched = all checked", checked.call() == 5)
	offer.set_progress(2, 3)
	var shown := 0
	for box: TextureRect in progress.get_children():
		shown += int(box.visible)
	_check("total below 5 hides the extra boxes", shown == 3 and checked.call() == 2)
	offer.set_progress(99, 5)
	_check("count is clamped to the total", checked.call() == 5)
	var plain := load("res://Scene/UI/Components/ShopOffer.tscn").instantiate() as ShopOffer
	add_child(plain)
	await get_tree().process_frame
	_check("other offers keep the boxes hidden", not (plain.get_node("%Progress") as Control).visible)
	offer.queue_free()
	plain.queue_free()
