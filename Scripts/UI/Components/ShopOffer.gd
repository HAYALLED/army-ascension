class_name ShopOffer
extends PanelContainer
## Wide shop offer (ad reward, starter bundle). Same fields as ShopItem.
## Purchases are MOCKED in dev.

signal buy(item_id: String)

@export var item_id: String = ""
@export var title: String = "OFFER"
@export var description: String = ""
@export var price_text: String = "$2.99"
@export var icon: Texture2D = null
@export_enum("ButtonGold", "ButtonPrimary", "ButtonSecondary") var button_style: String = "ButtonGold"
## Shows the check box row under the description (rewarded ads watched). Fill it with set_progress().
@export var show_progress: bool = false

@onready var _title: Label = %TitleLabel
@onready var _desc: Label = %DescLabel
@onready var _icon: TextureRect = %Icon
@onready var _button: Button = %BuyButton
@onready var _progress: AdProgress = %Progress


func _ready() -> void:
	_title.text = title
	_desc.text = description
	_desc.visible = description != ""
	_icon.texture = icon
	_progress.visible = show_progress
	_button.text = price_text
	_button.theme_type_variation = button_style
	_button.pressed.connect(func() -> void:
		AudioManager.play("ui_click")
		buy.emit(item_id))


## Replaces the description text (hidden when empty).
func set_description(text: String) -> void:
	_desc.text = text
	_desc.visible = text != ""


## Checks `count` of `total` boxes (only when show_progress is on).
func set_progress(count: int, total: int) -> void:
	_progress.set_progress(count, total)


## Replaces the buy button text; a disabled button (OWNED, SOON) uses the gray style.
func set_button(text: String, disabled: bool) -> void:
	_button.text = text
	_button.disabled = disabled
	_button.theme_type_variation = &"ButtonDisabled" if disabled else StringName(button_style)
