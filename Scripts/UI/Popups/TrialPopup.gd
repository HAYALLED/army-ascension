class_name TrialPopup
extends Control
## Modal "try before you buy" offer for NO RANDOM ADS. Answers "trial", "buy" or "" (cancelled).
## Built in code with the shared UI theme. Use: var choice := await TrialPopup.ask(host, battles, price).

signal answered(choice: String)

const THEME := preload("res://Resources/UI/ui_theme.tres")

var _battles := 0
var _price := ""


## Opens the offer under `host` and waits for the answer.
static func ask(host: Node, battles: int, price: String) -> String:
	var p := TrialPopup.new()
	p._battles = battles
	p._price = price
	host.add_child(p)
	return await p.answered


func _ready() -> void:
	theme = THEME
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"PanelPopup"
	panel.custom_minimum_size = Vector2(600, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title := Label.new()
	title.theme_type_variation = &"LabelBig"
	title.text = "TRY IT FIRST?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var body := Label.new()
	body.text = "Before buying, do you want to try the trial version of this?\n\nThe trial lasts %d battles: every battle pays 2X gold and no random ads. It starts only when you tap START TRIAL." % _battles
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_theme_font_size_override("font_size", 26)
	box.add_child(body)
	_add(box, "START TRIAL  (%d BATTLES)" % _battles, &"ButtonGold", "trial")
	_add(box, "BUY NOW  %s" % _price, &"ButtonPrimary", "buy")
	_add(box, "NOT NOW", &"ButtonSecondary", "")


func _add(box: VBoxContainer, text: String, variation: StringName, choice: String) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 88)
	b.focus_mode = Control.FOCUS_NONE
	b.theme_type_variation = variation
	b.add_theme_font_size_override("font_size", 28)
	b.pressed.connect(_finish.bind(choice))
	box.add_child(b)


func _finish(choice: String) -> void:
	AudioManager.play("ui_click")
	answered.emit(choice)
	queue_free()
