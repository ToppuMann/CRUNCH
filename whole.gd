extends Node2D


@onready var player: CharacterBody2D = $Player
@onready var label: Label = $Label


func _on_save_button_pressed() -> void:
	var save_data = player.get_save_data()
	var json_string = JSON.stringify(save_data)
	var file = FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(json_string)
	file.close()
	label.text = "Game Saved!"


func _on_load_button_pressed() -> void:
	if not FileAccess.file_exists("user://save.json"):
		label.text = "No Save File Found"
		print("No Save File Found")
		return

	var file = FileAccess.open("user://save.json", FileAccess.READ)
	var content = file.get_as_text()
	file.close()
	print("Raw Save Content:", content)
	var data = JSON.parse_string(content)

	if data == null:
		label.text = "Failed To Load Save Data"
		print("JSON parse failed")
		return
