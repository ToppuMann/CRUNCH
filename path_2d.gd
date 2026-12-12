extends Path2D
@export var loop = true
@export var speed = 2.0
@export var speed_scale = 1.0

@onready var path_follow_2d: PathFollow2D = $PathFollow2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
		animation_player.play("spin")
		animation_player.speed_scale = speed_scale
		set_process(false)
