extends Area2D


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.can_climb = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.can_climb = false
		body.is_climbing = false
