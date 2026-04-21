@tool
extends EditorPlugin

var export_panel: Control = null

func _enter_tree() -> void:
	export_panel = load("res://addons/openmsh_sdk/ExportPanel.tscn").instantiate()
	add_control_to_dock(EditorPlugin.DOCK_SLOT_RIGHT_UL, export_panel)

func _exit_tree() -> void:
	if export_panel:
		remove_control_from_docks(export_panel)
		export_panel.queue_free()
