extends CanvasLayer

signal restart_requested
signal main_menu_requested

@onready var art: Label = $Center/Content/ArtHost/Panel/Art
@onready var title: Label = $Center/Title
@onready var restart_button: Button = $Center/Content/Buttons/Restart
@onready var menu_button: Button = $Center/Content/Buttons/MainMenu
@onready var background: ColorRect = $Background
@onready var center: Control = $Center

var fade_tween: Tween
var original_art: String = ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	visible = false
	background.modulate = Color(1.0, 1.0, 1.0, 0.0)
	center.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var file := FileAccess.open("res://assets/.internal/.resources/.data/ui_layout.txt", FileAccess.READ)
	if file:
		original_art = file.get_as_text()
	apply_language()
	restart_button.visible = true
	menu_button.visible = true

	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_main_menu_pressed)
	G.language_changed.connect(apply_language)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_on_viewport_size_changed()

func apply_language() -> void:
	title.text = G.tr_key("you_died")
	restart_button.text = G.tr_key("restart")
	menu_button.text = G.tr_key("main_menu")
	var localized_art := original_art
	var original_quote := "Hello, beautiful 🌸"
	var localized_quote := str(G.tr_key("ascii_quote"))
	var quote_width := original_quote.length()
	if localized_quote.length() < quote_width:
		while localized_quote.length() < quote_width:
			localized_quote += " "
	elif localized_quote.length() > quote_width:
		localized_quote = localized_quote.substr(0, quote_width)
	localized_art = localized_art.replace(original_quote, localized_quote)
	art.text = localized_art
	art.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	art.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	art.autowrap_mode = TextServer.AUTOWRAP_OFF
	art.clip_text = false

func _on_viewport_size_changed() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var font_size := 10
	if viewport_size.x >= 2560:
		font_size = 12
	if viewport_size.x >= 3440:
		font_size = 14
	if viewport_size.x >= 5120:
		font_size = 16
	if viewport_size.x <= 1280:
		font_size = 8
	art.add_theme_font_size_override("font_size", font_size)

func show_death_screen() -> void:
	visible = true
	get_tree().paused = true
	if fade_tween:
		fade_tween.kill()
	fade_tween = create_tween()
	fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_tween.tween_property(background, "modulate:a", 1.0, 0.8).from(0.0)
	fade_tween.parallel().tween_property(center, "modulate:a", 1.0, 0.8).from(0.0)
	restart_button.grab_focus()

func _on_restart_pressed() -> void:
	get_tree().paused = false
	emit_signal("restart_requested")

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	emit_signal("main_menu_requested")
