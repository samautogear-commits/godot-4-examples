extends Area3D
# A key that lies in the level. Whoever picks it up can open every door with the same key name.

@export var key_name := "gold key"


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	rotate_y(2.0 * delta)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		body.add_to_group(key_name)
		queue_free()
