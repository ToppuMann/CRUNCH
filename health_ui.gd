extends Control

# UI NODES
@onready var health_bar = $HealthBar
@onready var status_label = $StatusLabel
@onready var percentage_label = $PercentageLabel
@onready var chip_icon = $ChipIcon

# CHIP ICON TEXTURES
const FRESH_ICON = preload("res://Sprites/Health/Fresh.png")
const STALE_ICON = preload("res://Sprites/Health/Stale.png")
const DAMAGED_ICON = preload("res://Sprites/Health/Damaged.png")
const EXPIRED_ICON = preload("res://Sprites/Health/Expired.png")

# HEALTH BAR COLOURS
const FRESH_COLOR = Color("#75d82c")
const STALE_COLOR = Color("#ffae32")
const DAMAGED_COLOR = Color("#e64b43")

var player


func _ready() -> void:
	player = get_parent().get_parent()
	player.health_changed.connect(_on_player_health_changed)
	update_health(player.health)


func _on_player_health_changed(new_health) -> void:
	update_health(new_health)


func update_health(current_health: float) -> void:
	var percentage = clampf(current_health / float(player.max_health) * 100.0, 0.0, 100.0)

	# UPDATE HEALTH BAR
	health_bar.max_value = 100
	health_bar.value = percentage
	percentage_label.text = str(roundi(percentage))

	# UPDATE STATUS AND ICON
	if percentage >= 70:
		status_label.text = "FRESH"
		chip_icon.texture = FRESH_ICON

	elif percentage >= 31:
		status_label.text = "STALE"
		chip_icon.texture = STALE_ICON

	elif percentage > 0:
		status_label.text = "DAMAGED"
		chip_icon.texture = DAMAGED_ICON

	else:
		status_label.text = "EXPIRED"
		chip_icon.texture = EXPIRED_ICON

	# UPDATE BAR COLOUR
	var bar_color = DAMAGED_COLOR

	if percentage >= 70:
		bar_color = FRESH_COLOR.lerp(STALE_COLOR, (100.0 - percentage) / 30.0)

	elif percentage >= 30:
		bar_color = STALE_COLOR.lerp(DAMAGED_COLOR, (70.0 - percentage) / 40.0)

	health_bar.tint_progress = bar_color
