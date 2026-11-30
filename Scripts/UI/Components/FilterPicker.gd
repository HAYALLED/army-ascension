class_name FilterPicker
extends Control
## Option list popup of the unit filter bar (scene: Scene/UI/Components/FilterPicker.tscn).
## `FilterPicker.open(host, title, options, selected)` returns the chosen id: the tapped option,
## &"" when the selected option was tapped again or SHOW ALL was pressed, or `selected` unchanged
## when the popup was dismissed (outside tap, close button, Android back).
## An option is {"id": StringName, "text": String, "icon": Texture2D (optional)}.

signal picked(id: StringName)

const SCENE := preload("res://Scene/UI/Components/FilterPicker.tscn")
const OPTION := preload("res://Scene/UI/Components/FilterOption.tscn")
const STYLE_SELECTED := &"ButtonPrimary"

@onready var _dim: ColorRect = %Dim
@onready var _title: Label = %TitleLabel
@onready var _grid: GridContainer = %Grid
@onready var _close: Button = %CloseButton
@onready var _all: Button = %AllButton

var _heading := ""
var _options: Array[Dictionary] = []
var _selected: StringName = &""
var _done := false


static func open(host: Node, heading: String, options: Array[Dictionary], selected: StringName) -> StringName:
	var popup := SCENE.instantiate() as FilterPicker
	popup._heading = heading
	popup._options = options
	popup._selected = selected
	host.add_child(popup)
	return await popup.picked


func _ready() -> void:
	_title.text = _heading
	_all.visible = _selected != &""
	_close.pressed.connect(_dismiss)
	_all.pressed.connect(_finish.bind(&""))
	_dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_dismiss())
	for option in _options:
		var id: StringName = option["id"]
		var button := OPTION.instantiate() as Button
		button.text = str(option["text"])
		button.icon = option.get("icon") as Texture2D
		if id == _selected:
			button.theme_type_variation = STYLE_SELECTED
		button.pressed.connect(func() -> void: _finish(&"" if id == _selected else id))
		_grid.add_child(button)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_dismiss()


func _dismiss() -> void:
	_finish(_selected)


func _finish(id: StringName) -> void:
	if _done:
		return
	_done = true
	AudioManager.play("ui_click")
	picked.emit(id)
	queue_free()
