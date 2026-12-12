extends CanvasLayer

signal restart_requested
signal main_menu_requested

@onready var art: RichTextLabel = $Center/Panel/Art
@onready var title: Label = $Center/Title
@onready var restart_button: Button = $Center/Buttons/Restart
@onready var menu_button: Button = $Center/Buttons/MainMenu

var fade_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	visible = false
	self.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var file := FileAccess.open("res://assets/.internal/.resources/.data/ui_layout.txt", FileAccess.READ)
	if file:
		art.text = file.get_as_text()

	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_main_menu_pressed)

func show_death_screen() -> void:
	visible = true
	get_tree().paused = true
	if fade_tween:
		fade_tween.kill()
	fade_tween = create_tween()
	fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_tween.tween_property(self, "modulate:a", 1.0, 0.8).from(0.0)
	restart_button.grab_focus()

func _on_restart_pressed() -> void:
	get_tree().paused = false
	emit_signal("restart_requested")

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	emit_signal("main_menu_requested")
