class_name UnitFilterBar
extends MarginContainer
## Unit class | name search | rank filter row (scene: Scene/UI/Components/UnitFilterBar.tscn).
## Used by the Soldiers tab and Prepare your army. Class and rank open a picker popup (tap the
## active option again to clear it); the middle field filters by unit name. All three combine (AND).
## Options come from UnitClassDB / RankDB, so a new class or rank .tres shows up by itself.
## Use: connect `changed`, then show a unit only when matches(type) is true.

signal changed()

const STYLE_IDLE := &"FilterDrop"
const STYLE_ACTIVE := &"FilterDropActive"
const FIELD_IDLE := &"FilterField"
const FIELD_FOCUS := &"FilterFieldFocus"
const CLASS_TEXT := "CLASS"
const RANK_TEXT := "RANK"

## Width of the class and rank buttons; the search field takes the rest of the row.
@export var class_button_width: float = 200.0
@export var rank_button_width: float = 180.0

@onready var _class_button: Button = %ClassButton
@onready var _class_arrow: TextureRect = %ClassArrow
@onready var _rank_button: Button = %RankButton
@onready var _rank_arrow: TextureRect = %RankArrow
@onready var _search_box: PanelContainer = %SearchBox
@onready var _search: LineEdit = %SearchField
@onready var _clear: TextureButton = %ClearButton

var _class_id: StringName = &""
var _rank_id: StringName = &""
var _query := ""
var _picking := false


func _ready() -> void:
	_class_button.custom_minimum_size.x = class_button_width
	_rank_button.custom_minimum_size.x = rank_button_width
	_class_button.pressed.connect(_pick_class)
	_rank_button.pressed.connect(_pick_rank)
	_search.text_changed.connect(set_query)
	_search.text_submitted.connect(func(_t: String) -> void: _search.release_focus())
	_search.focus_entered.connect(_refresh_field)
	_search.focus_exited.connect(_refresh_field)
	_clear.pressed.connect(func() -> void:
		AudioManager.play("ui_click")
		set_query(""))
	_refresh()


## True when the unit passes all three filters (an empty filter passes everything).
func matches(type: int) -> bool:
	var d: Dictionary = SoldierDB.DATA[type]
	if _class_id != &"" and d["class"] != _class_id:
		return false
	if _rank_id != &"" and d["rank"] != _rank_id:
		return false
	return _query == "" or str(d["name"]).to_lower().contains(_query)


## &"" shows every class.
func set_class(id: StringName) -> void:
	if id == _class_id:
		return
	_class_id = id
	_refresh()
	changed.emit()


## &"" shows every rank.
func set_rank(id: StringName) -> void:
	if id == _rank_id:
		return
	_rank_id = id
	_refresh()
	changed.emit()


## Name search; case and outer spaces are ignored.
func set_query(text: String) -> void:
	if _search != null and _search.text != text:
		_search.text = text
	var clean := text.strip_edges().to_lower()
	_refresh_field()
	if clean == _query:
		return
	_query = clean
	changed.emit()


func _pick_class() -> void:
	if _picking:
		return
	_search.release_focus()
	_picking = true
	AudioManager.play("ui_click")
	var options: Array[Dictionary] = []
	for c: UnitClassData in UnitClassDB.get_sorted():
		options.append({"id": c.id, "text": c.display_name, "icon": c.icon_texture})
	var id: StringName = await FilterPicker.open(get_tree().current_scene, "UNIT CLASS", options, _class_id)
	_picking = false
	set_class(id)


func _pick_rank() -> void:
	if _picking:
		return
	_search.release_focus()
	_picking = true
	AudioManager.play("ui_click")
	var options: Array[Dictionary] = []
	for r: RankData in RankDB.get_sorted():
		options.append({"id": r.id, "text": r.display_name, "icon": r.gem_texture})
	var id: StringName = await FilterPicker.open(get_tree().current_scene, "RANK", options, _rank_id)
	_picking = false
	set_rank(id)


func _refresh() -> void:
	var unit_class: UnitClassData = UnitClassDB.get_unit_class(_class_id) if _class_id != &"" else null
	_show_choice(_class_button, _class_arrow, CLASS_TEXT, unit_class.display_name if unit_class else "", unit_class.icon_texture if unit_class else null)
	var rank: RankData = RankDB.get_rank(_rank_id) if _rank_id != &"" else null
	_show_choice(_rank_button, _rank_arrow, RANK_TEXT, rank.display_name if rank else "", rank.gem_texture if rank else null)
	_refresh_field()


## Idle: label + arrow. Active (a choice is set): green button, the choice name and its icon.
func _show_choice(button: Button, arrow: TextureRect, idle_text: String, choice: String, icon: Texture2D) -> void:
	var active := choice != ""
	button.text = choice if active else idle_text
	button.icon = icon if active else null
	button.theme_type_variation = STYLE_ACTIVE if active else STYLE_IDLE
	arrow.visible = not active


func _refresh_field() -> void:
	_clear.visible = _search.text != ""
	_search_box.theme_type_variation = FIELD_FOCUS if _search.has_focus() else FIELD_IDLE
