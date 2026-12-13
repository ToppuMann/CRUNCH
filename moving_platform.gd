extends Path2D

@export var loop = true
@export var speed = 1.0
@export var speed_scale = 1.0

@onready var path_follow_2d: PathFollow2D = $PathFollow2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	if loop:
		set_process(true)
	else:
		path_follow_2d.progress = 0.0
		animation_player.speed_scale = speed_scale
		animation_player.play("move_platform")
		set_process(false)


func _process(delta: float) -> void:
	path_follow_2d.progress += speed * delta
