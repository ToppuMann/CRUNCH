extends Area2D

const HEAL_AMOUNT = 20

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if body.health < body.max_health:
			body.health = min(body.health + HEAL_AMOUNT, body.max_health)
			body.health_changed.emit(body.health)

			print("Healed! Health: ", body.health)

			queue_free()
