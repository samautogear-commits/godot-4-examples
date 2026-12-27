extends Node3D

const SHEET := preload("res://explosion/Explosion.png")

func explode(place: Vector3, size := 4.0) -> void:
	var sprite := Sprite3D.new()
	sprite.texture = SHEET
	sprite.hframes = 8
	sprite.vframes = 8
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.pixel_size = size / 256.0
	add_child(sprite)
	sprite.global_position = place
	var tween := create_tween()
	tween.tween_property(sprite, "frame", 63, 1.8).from(0)
	tween.tween_callback(sprite.queue_free)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		explode(Vector3(randf_range(-3, 3), 1.5, randf_range(-3, 3)))
