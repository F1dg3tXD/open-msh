extends Control

@onready var experience_list: ItemList = $Panel/VBox/ExperienceList
@onready var server_list: ItemList = $Panel/VBox/ServerList
@onready var join_button: Button = $Panel/VBox/Buttons/JoinButton
@onready var host_button: Button = $Panel/VBox/Buttons/HostButton
@onready var refresh_button: Button = $Panel/VBox/Buttons/RefreshButton
@onready var status_label: Label = $Panel/StatusLabel

var available_experiences: Array = []
var available_servers: Array = []

signal join_experience(experience_data: Dictionary)
signal host_experience(experience_data: Dictionary)
signal open_profile()

func _ready() -> void:
	join_button.pressed.connect(_on_join_pressed)
	host_button.pressed.connect(_on_host_pressed)
	refresh_button.pressed.connect(_on_refresh_pressed)
	
	_populate_demo_experiences()

func _populate_demo_experiences() -> void:
	available_experiences = [
		{"id": "demo_place", "name": "Welcome Place", "description": "Starting area for new players", "players": 0},
		{"id": "obby", "name": "Obby Challenge", "description": "Jump through obstacle courses", "players": 15},
		{"id": "sandbox", "name": "Creative Sandbox", "description": "Build and explore freely", "players": 42}
	]
	
	experience_list.clear()
	for exp in available_experiences:
		experience_list.add_item(exp["name"] + " (" + str(exp["players"]) + " players)")

func _on_join_pressed() -> void:
	var selected = experience_list.get_selected_items()
	if selected.size() > 0:
		var experience = available_experiences[selected[0]]
		join_experience.emit(experience)

func _on_host_pressed() -> void:
	var selected = experience_list.get_selected_items()
	if selected.size() > 0:
		var experience = available_experiences[selected[0]]
		host_experience.emit(experience)

func _on_refresh_pressed() -> void:
	status_label.text = "Refreshing..."
	_populate_demo_experiences()
	status_label.text = "Ready"

func show_profile() -> void:
	open_profile.emit()
