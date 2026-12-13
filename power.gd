extends Area2D


@onready var collect_sound = $CollectSound


# COLLECT POWER-UP
func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.activate_damage_boost()
		collect_sound.play()
		visible = false
		$CollisionShape2D.set_deferred("disabled", true)

		await collect_sound.finished
		queue_free()
