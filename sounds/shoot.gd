extends Node3D

var shot := AudioStreamPlayer.new()

func _ready() -> void:
	var sound := AudioStreamRandomizer.new()
	sound.add_stream(-1, load("res://sounds/laser.wav"))
	sound.random_pitch = 1.1
	sound.random_volume_offset_db = 2.0

	shot.stream = sound
	shot.max_polyphony = 8
	shot.volume_db = -6.0
	add_child(shot)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		shot.play()
