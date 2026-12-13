extends Area2D

@export var push_direction: Vector2 = Vector2.LEFT
@export var push_speed: float = 310.0


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is CharacterBody2D:
			body.conveyor_velocity = push_direction.normalized() * push_speed


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		body.conveyor_velocity = Vector2.ZERO


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		body.conveyor_velocity = Vector2.ZERO
