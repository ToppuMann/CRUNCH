extends Node

signal score_changed(new_score)

var score: int = 0

const SCORE_SOUND = preload("res://Sounds/Score.WAV")


# ADD SCORE
func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)
	print("Score: ", score)


# PLAY SCORE SOUND
func play_score_sound() -> void:
	var sound = AudioStreamPlayer.new()
	sound.stream = SCORE_SOUND
	get_tree().root.add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()


# RESET SCORE
func reset_score() -> void:
	score = 0
	score_changed.emit(score)
