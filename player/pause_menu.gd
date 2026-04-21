extends Control

var menu_visible: bool = false

@onready var menu_panel: PanelContainer = $MenuPanel
@onready var resume_button: Button = $MenuPanel/VBox/ResumeButton
@onready var leave_button: Button = $MenuPanel/VBox/LeaveButton

func _ready() -> void:
	visible = false
	menu_panel.visible = false
	
	resume_button.pressed.connect(_on_resume_pressed)
	leave_button.pressed.connect(_on_leave_pressed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_pause()

func _toggle_pause() -> void:
	menu_visible = not menu_visible
	visible = menu_visible
	menu_panel.visible = menu_visible
	
	if menu_visible:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().paused = true
	else:
		get_tree().paused = false

func _on_resume_pressed() -> void:
	_toggle_pause()

func _on_leave_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main.tscn")
