extends CharacterBody2D

signal health_changed(new_health)

# MOVEMENT
const SPEED = 600
const JUMP_VELOCITY = -1200.0
const CLIMB_SPEED = 450.0

# SHOOTING
@export var projectile_scene: PackedScene
const FIRE_RATE = 0.12
var attack_cooldown = 0.0

# HEALTH
const max_health = 100
var health = max_health
var invulnerable = false

# PLAYER STATUS
var spawn_position: Vector2
var is_dead = false
var jumps_left = 2
var facing_direction = 1
var can_climb = false
var is_climbing = false
var conveyor_velocity = Vector2.ZERO
var displayed_score = 0

# DAMAGE POWER-UP
var damage_multiplier: float = 1.0
var damage_boost_timer: Timer

# SCENE REFERENCES
@export var death_screen: CanvasLayer
@onready var animated_sprite = $PlayerSprite
@onready var collision_shape = $PlayerColision
@onready var score_text = $HUD/Score
@onready var gun_sound = $Audio/Fire
@onready var jump_sound = $Audio/Jump
@onready var hit_sound = $Audio/Hurt
@onready var climb_sound = $Audio/Climb
@onready var walk_sound = $Audio/Walk
@onready var respawn_sound = $Audio/RespawnButton


func _ready() -> void:
	spawn_position = global_position
	ScoreManager.score_changed.connect(_on_score_changed)
	score_text.text = str(displayed_score)
	damage_boost_timer = Timer.new()
	damage_boost_timer.one_shot = true
	damage_boost_timer.wait_time = 8.0
	damage_boost_timer.timeout.connect(_on_damage_boost_timeout)
	add_child(damage_boost_timer)

# SAVE DATA
func get_save_data() -> Dictionary:
	return {
		"position": [global_position.x, global_position.y],
		"health": health
	}


# LOAD DATA
func load_save_data(data: Dictionary) -> void:
	# Restore position
	var pos_array = data.get("position", [])

	if pos_array.size() == 2:
		global_position = Vector2(pos_array[0], pos_array[1])

	# Restore exact saved health
	health = clampi(data.get("health", max_health), 0, max_health)
	health_changed.emit(health)

	# Reset player status
	reset_player_state()

	# Hide death screen
	death_screen.visible = false


# RESET PLAYER
func reset_player_state() -> void:
	velocity = Vector2.ZERO
	conveyor_velocity = Vector2.ZERO

	is_dead = false
	invulnerable = false
	is_climbing = false
	jumps_left = 2
	facing_direction = 1

	visible = true
	collision_shape.set_deferred("disabled", false)

	walk_sound.stop()
	climb_sound.stop()

	animated_sprite.flip_h = false
	animated_sprite.play("idle")


# SCORE
func _on_score_changed(new_score: int) -> void:
	var tween = create_tween()
	tween.tween_method(update_score_display, displayed_score, new_score, 0.4)
	displayed_score = new_score


func update_score_display(value: float) -> void:
	score_text.text = str(int(value))


# MOVEMENT
func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# LADDER
	var climbing_input = Input.is_action_pressed("ui_up") or Input.is_action_pressed("ui_down")

	if not can_climb:
		is_climbing = false
	elif Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_down"):
		is_climbing = true

	# GRAVITY AND CLIMBING
	if is_climbing:
		velocity.y = 0

		if Input.is_action_pressed("ui_up"):
			velocity.y = -CLIMB_SPEED
		elif Input.is_action_pressed("ui_down"):
			velocity.y = CLIMB_SPEED
	else:
		velocity.y += get_gravity().y * 3.0 * delta if not is_on_floor() else 0.0

	# HORIZONTAL MOVEMENT
	var direction = Input.get_axis("ui_left", "ui_right")

	velocity.x = direction * SPEED + conveyor_velocity.x

	if direction != 0:
		facing_direction = int(direction)
		animated_sprite.flip_h = direction < 0

	# JUMP
	if is_on_floor():
		jumps_left = 2

	if Input.is_action_just_pressed("ui_accept") and jumps_left > 0 and not is_climbing:
		velocity.y = JUMP_VELOCITY
		jumps_left -= 1
		jump_sound.play()

	# ANIMATIONS
	if is_climbing:
		if climbing_input:
			if animated_sprite.animation != "climb" or not animated_sprite.is_playing():
				animated_sprite.play("climb")
		else:
			animated_sprite.pause()

	elif not is_on_floor():
		var air_animation = "jump" if velocity.y < 0 else "fall"

		if animated_sprite.animation != air_animation:
			animated_sprite.play(air_animation)

	elif direction != 0:
		if animated_sprite.animation != "walk":
			animated_sprite.play("walk")
			animated_sprite.frame = 0

	else:
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")

	# SOUNDS
	if is_climbing and climbing_input:
		if not climb_sound.playing:
			climb_sound.play()
	else:
		climb_sound.stop()

	if is_on_floor() and direction != 0 and not is_climbing:
		if not walk_sound.playing:
			walk_sound.play()
	else:
		walk_sound.stop()

	# SHOOTING
	attack_cooldown -= delta

	if Input.is_action_pressed("attack") and attack_cooldown <= 0 and projectile_scene:
		var projectile = projectile_scene.instantiate()
		get_tree().current_scene.add_child(projectile)

		projectile.global_position = global_position
		projectile.direction = Vector2(facing_direction, 0)
		projectile.rotation = projectile.direction.angle()

		gun_sound.play()
		attack_cooldown = FIRE_RATE

	move_and_slide()


# DAMAGE
func take_damage(amount: int) -> void:
	if is_dead or invulnerable:
		return

	health = maxi(health - amount, 0)
	hit_sound.play()
	health_changed.emit(health)
	print("Health: ", health)

	if health <= 0:
		die()
		return

	invulnerable = true
	await get_tree().create_timer(0.5).timeout
	invulnerable = false


# DEATH
func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	conveyor_velocity = Vector2.ZERO

	walk_sound.stop()
	climb_sound.stop()

	visible = false
	collision_shape.set_deferred("disabled", true)
	death_screen.visible = true


# RESPAWN
func respawn() -> void:
	global_position = spawn_position

	reset_player_state()

	ScoreManager.reset_score()
	get_tree().call_group("Enemies", "respawn_enemy")

	health = max_health
	health_changed.emit(health)

	death_screen.visible = false

	invulnerable = true
	await get_tree().create_timer(1.5).timeout
	invulnerable = false


func _on_respawn_button_pressed() -> void:
	respawn_sound.play()
	respawn()


# ACTIVATE DAMAGE BOOST
func activate_damage_boost() -> void:
	damage_multiplier = 2.0
	damage_boost_timer.start()
	$PlayerSprite.modulate = Color(0.0, 0.645, 0.151, 1.0)
	print("Damage Boost Activated!")


# DAMAGE BOOST ENDS
func _on_damage_boost_timeout() -> void:
	damage_multiplier = 1.0
	$PlayerSprite.modulate = Color.WHITE
	print("Damage Boost Ended!")
