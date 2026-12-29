extends Area3D
# A coin that turns, floats and can be picked up once.
# Put it on an Area3D. It needs a CollisionShape3D, a Node3D "Model" and an AudioStreamPlayer "Sound".

signal picked_up(value: int)

@export var value := 1
@export var turn_speed := 180.0  # degrees in a second
@export var float_height := 0.08  # in meters

var taken := false
var time := 0.0

@onready var model: Node3D = $Model
@onready var sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	add_to_group("coins")
	body_entered.connect(_on_body_entered)
	time = position.x + position.z  # so that not all coins move the same way


func _process(delta: float) -> void:
	time += delta
	model.rotation_degrees.y += turn_speed * delta
	if not taken:
		model.position.y = sin(time * 3.0) * float_height


func _on_body_entered(body: Node3D) -> void:
	if taken or not body.is_in_group("player"):
		return
	taken = true  # so that a coin never counts twice
	picked_up.emit(value)
	sound.pitch_scale = randf_range(0.95, 1.08)
	sound.play()

	# Jump up, turn fast and get small. Then the coin is gone.
	turn_speed = 900.0
	var tween := create_tween().set_parallel()
	tween.tween_property(model, "position:y", 1.1, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(model, "scale", Vector3.ONE * 0.01, 0.35).set_ease(Tween.EASE_IN)
	await sound.finished  # wait, or the sound stops in the middle
	queue_free()
