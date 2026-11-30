class_name AdProgress
extends HBoxContainer
## Row of check boxes that shows how many rewarded ads were watched (scene: Scene/UI/Components/AdProgress.tscn).
## The boxes are child nodes of the scene (TextureRects); `set_progress(count, total)` checks the first
## `count` of them and hides the ones past `total`. A newly checked box pops.

@export var off_texture: Texture2D
@export var on_texture: Texture2D
@export_range(1.0, 2.0, 0.05) var pop_scale: float = 1.3

var _boxes: Array[TextureRect] = []
var _checked := -1


func _ready() -> void:
	_collect()


## `total` is clamped to the boxes the scene has. Only a rise animates, never the first call.
func set_progress(count: int, total: int) -> void:
	_collect()
	total = clampi(total, 0, _boxes.size())
	count = clampi(count, 0, total)
	var previous := _checked
	if previous == count and _shown() == total:
		return
	for i in _boxes.size():
		var box := _boxes[i]
		box.visible = i < total
		box.texture = on_texture if i < count else off_texture
		if previous >= 0 and i >= previous and i < count and is_visible_in_tree():
			_pop(box)
	_checked = count


func _collect() -> void:
	if not _boxes.is_empty():
		return
	for child in get_children():
		if child is TextureRect:
			_boxes.append(child)


func _shown() -> int:
	var n := 0
	for box in _boxes:
		n += int(box.visible)
	return n


func _pop(box: TextureRect) -> void:
	box.pivot_offset = box.size * 0.5
	var tween := create_tween()
	tween.tween_property(box, "scale", Vector2.ONE * pop_scale, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(box, "scale", Vector2.ONE, 0.14)
