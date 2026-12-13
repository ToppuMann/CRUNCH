extends Path2D

@export var speed_scale = 1.5

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	animation_player.speed_scale = speed_scale
	animation_player.play("spin")
