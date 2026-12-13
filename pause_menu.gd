extends CanvasLayer

var saving = true

@onready var main_buttons = $Panel/MainButtons
@onready var save_slots = $Panel/SaveSlots
@onready var hud = get_parent().get_node("Player/HUD")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	save_slots.visible = false


# ESC KEY
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if get_tree().paused:
			resume_game()
		else:
			pause_game()

		get_viewport().set_input_as_handled()


# PAUSE
func pause_game() -> void:
	visible = true
	main_buttons.visible = true
	save_slots.visible = false

	hud.visible = false

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true


# RESUME
func resume_game() -> void:
	get_tree().paused = false
	visible = false

	hud.visible = true

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# RESUME BUTTON
func _on_resume_pressed() -> void:
	resume_game()


# SAVE MENU
func _on_save_pressed() -> void:
	saving = true
	main_buttons.visible = false
	save_slots.visible = true
	$Panel/SaveSlots/Title.text = "SELECT"


# LOAD MENU
func _on_load_pressed() -> void:
	saving = false
	main_buttons.visible = false
	save_slots.visible = true
	$Panel/SaveSlots/Title.text = "SELECT"


# SLOT 1
func _on_slot_1_pressed() -> void:
	use_slot(1)


# SLOT 2
func _on_slot_2_pressed() -> void:
	use_slot(2)


# SLOT 3
func _on_slot_3_pressed() -> void:
	use_slot(3)


# SAVE OR LOAD SELECTED SLOT
func use_slot(slot: int) -> void:
	var game = get_parent()
	var save_path = "user://save_%d.json" % slot

	if saving:
		game.save_game(slot)
	else:
		if not FileAccess.file_exists(save_path):
			print("No save file in Slot ", slot)
			return

		game.load_game(slot)

	resume_game()


# BACK BUTTON
func _on_back_pressed() -> void:
	save_slots.visible = false
	main_buttons.visible = true


# EXIT TO MENU
func _on_exit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
