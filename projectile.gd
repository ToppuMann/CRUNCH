extends Area2D

@export var speed: float = 2500.0
@export var damage: int = 10
var direction: Vector2 = Vector2.RIGHT


func _ready() -> void:
	add_to_group("Projectiles")


# PROJECTILE MOVEMENT
func _physics_process(delta: float) -> void:
	global_position.x += direction.x * speed * delta


# COLLISION
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemies") and body.has_method("take_damage"):
		body.take_damage(damage)

	if body.name != "Player":
		queue_free()
