extends Node2D

@onready var player = $Player

var selected_save_slot = 1


func _ready() -> void:
	if get_tree().get_meta("load_on_start", false):
		selected_save_slot = get_tree().get_meta("selected_save_slot", 1)
		get_tree().set_meta("load_on_start", false)
		load_game(selected_save_slot)


# SAVE GAME
func save_game(slot: int) -> void:
	var save_data = player.get_save_data()
	save_data["score"] = ScoreManager.score

	var json_string = JSON.stringify(save_data)
	var file = FileAccess.open("user://save_%d.json" % slot, FileAccess.WRITE)

	if file:
		file.store_string(json_string)
		file.close()
		print("Game Saved to Slot ", slot)
	else:
		print("Failed to save game.")


# LOAD GAME
func load_game(slot: int) -> void:
	var save_path = "user://save_%d.json" % slot

	if not FileAccess.file_exists(save_path):
		print("No save file in Slot ", slot)
		return

	var file = FileAccess.open(save_path, FileAccess.READ)

	if file == null:
		print("Failed to open save file.")
		return

	var content = file.get_as_text()
	file.close()

	var data = JSON.parse_string(content)

	if data == null or typeof(data) != TYPE_DICTIONARY:
		print("Failed to load save data.")
		return

	player.load_save_data(data)

	ScoreManager.score = data.get("score", 0)
	ScoreManager.score_changed.emit(ScoreManager.score)

	get_tree().call_group("Enemies", "respawn_enemy")

	print("Game Loaded from Slot ", slot)


# SAVE SLOT BUTTONS
func _on_save_1_pressed() -> void:
	save_game(1)


func _on_save_2_pressed() -> void:
	save_game(2)


func _on_save_3_pressed() -> void:
	save_game(3)


# LOAD SLOT BUTTONS
func _on_load_1_pressed() -> void:
	load_game(1)


func _on_load_2_pressed() -> void:
	load_game(2)


func _on_load_3_pressed() -> void:
	load_game(3)
