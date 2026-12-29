extends Node3D
# A door that opens and closes with E, away from the player. It can be locked with a key.
# Node tree: Door (this script) > Hinge (AnimatableBody3D) > the door itself and its CollisionShape3D
#                               > Reach (Area3D), Sound (AudioStreamPlayer3D), Words (Label3D)

signal opened
signal closed

@export var open_angle := 100.0  # in degrees
@export var seconds := 0.7
@export var key_name := ""  # empty means that the door is not locked

var is_open := false
var player: Node3D  # the player, while they stand near enough
var tween: Tween

@onready var hinge: AnimatableBody3D = $Hinge
@onready var reach: Area3D = $Reach
@onready var sound: AudioStreamPlayer3D = $Sound
@onready var words: Label3D = $Words


func _ready() -> void:
	words.hide()
	reach.body_entered.connect(_on_reach_entered)
	reach.body_exited.connect(_on_reach_exited)


func _on_reach_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player = body
		show_words()


func _on_reach_exited(body: Node3D) -> void:
	if body == player:
		player = null
		words.hide()


func _unhandled_input(event: InputEvent) -> void:
	# E on the keyboard, or the X button of a gamepad.
	var pressed: bool = event is InputEventKey and event.physical_keycode == KEY_E and not event.is_echo()
	pressed = pressed or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_X)
	if player and pressed and event.is_pressed():
		use()
		get_viewport().set_input_as_handled()


func use() -> void:
	if is_locked():
		words.text = "Locked. Find the %s" % key_name
		return
	is_open = not is_open

	# Open away from the player: look on which side of the door they stand.
	var angle := 0.0
	if is_open:
		angle = open_angle if to_local(player.global_position).z > 0.0 else -open_angle

	if tween:
		tween.kill()  # E in the middle of the move turns the door around
	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(hinge, "rotation_degrees:y", angle, seconds)
	tween.tween_callback(opened.emit if is_open else closed.emit)
	sound.pitch_scale = randf_range(0.92, 1.05)
	sound.play()
	show_words()


# The player has the key when they are in a group with the name of the key.
func is_locked() -> bool:
	return key_name != "" and not player.is_in_group(key_name)


func show_words() -> void:
	words.text = "E: close" if is_open else "E: open"
	words.show()
