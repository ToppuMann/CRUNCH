extends Control

const GAME_SCENE = "res://whole.scn"


func _on_play_pressed() -> void:
	get_tree().set_meta("load_on_start", false)
	get_tree().change_scene_to_file(GAME_SCENE)


func _on_load_1_pressed() -> void:
	start_loading(1)


func _on_load_2_pressed() -> void:
	start_loading(2)


func _on_load_3_pressed() -> void:
	start_loading(3)


func start_loading(slot: int) -> void:
	var save_path = "user://save_%d.json" % slot

	if not FileAccess.file_exists(save_path):
		print("No save file in Slot ", slot)
		return

	get_tree().set_meta("selected_save_slot", slot)
	get_tree().set_meta("load_on_start", true)
	get_tree().change_scene_to_file(GAME_SCENE)


func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_load_pressed() -> void:
	$LoadSlots.visible = true
	$Buttons.visible = false
	$Title.visible = false


func _on_slot_1_pressed() -> void:
	start_loading(1)


func _on_slot_2_pressed() -> void:
	start_loading(2)


func _on_slot_3_pressed() -> void:
	start_loading(3)


func _on_back_pressed() -> void:
	$LoadSlots.visible = false
	$Buttons.visible = true
	$Title.visible = true
