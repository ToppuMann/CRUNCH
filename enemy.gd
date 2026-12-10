extends CharacterBody2D

# MOVEMENT
const SPEED = 200.0
const GRAVITY = 980.0

# ATTACK
const ATTACK_DAMAGE = 20
const ATTACK_COOLDOWN = 0.5

# ENEMY STATUS
var health = 100
var direction = 1
var player: CharacterBody2D
var attack_player: CharacterBody2D
var attack_timer = 0.0
var starting_position: Vector2
var is_dead = false


func _ready() -> void:
	add_to_group("Enemies")
	starting_position = global_position


# MOVEMENT
func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta

	if is_instance_valid(player):
		var distance_x = player.global_position.x - global_position.x

		if abs(distance_x) > 10:
			direction = sign(distance_x)

		velocity.x = direction * SPEED
	else:
		velocity.x = SPEED * direction

	move_and_slide()

	if is_on_wall() and not is_instance_valid(player):
		direction *= -1

	$Sprite2D.flip_h = direction < 0

	# ATTACK
	if is_instance_valid(attack_player):
		attack_timer -= delta

		if attack_timer <= 0:
			attack_player.take_damage(ATTACK_DAMAGE)
			attack_timer = ATTACK_COOLDOWN


# PLAYER DETECTION
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		player = body


func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == player:
		player = null


# ATTACK DETECTION
func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		attack_player = body


func _on_attack_area_body_exited(body: Node2D) -> void:
	if body == attack_player:
		attack_player = null
		attack_timer = 0.0


# DAMAGE
func take_damage(amount: int) -> void:
	if is_dead:
		return

	health -= amount
	print("Enemy Health: ", max(health, 0))

	if health <= 0:
		is_dead = true
		ScoreManager.add_score(100)
		ScoreManager.play_score_sound()

		visible = false
		set_physics_process(false)

		for shape in find_children("*", "CollisionShape2D"):
			shape.set_deferred("disabled", true)


# RESPAWN
func respawn_enemy() -> void:
	health = 100
	global_position = starting_position
	velocity = Vector2.ZERO
	direction = 1
	player = null
	attack_player = null
	attack_timer = 0.0
	is_dead = false
	visible = true

	set_physics_process(true)

	for shape in find_children("*", "CollisionShape2D"):
		shape.set_deferred("disabled", false)
