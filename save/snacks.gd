extends Node3D
# Click on the table to put food there. F5 saves, F9 loads, Delete clears the table.

const FOOD := {
	"apple": preload("res://save/Apple_Red.glb"),
	"burger": preload("res://save/Burger.glb"),
	"carrots": preload("res://save/Crate_Carrots.glb"),
	"donut": preload("res://save/Donut_Pink.glb"),
	"pizza": preload("res://save/Pizza_Slice.glb"),
}
const TABLE := Vector2(0.58, 0.26)  # half of its length and depth, in meters

var coins := 40

@onready var words: Label = $Screen/Words


func _ready() -> void:
	load_game()


func save_game() -> void:
	var food := []
	for one: Node3D in $Food.get_children():
		food.append({"kind": one.get_meta("kind"), "x": one.position.x, "z": one.position.z, "turn": one.rotation.y})
	var good := SaveGame.write({"coins": coins, "food": food})
	show_words("Saved" if good else "Could not save")


func load_game() -> void:
	var data := SaveGame.read()
	if data.is_empty():
		show_words("No save yet")
		return
	clear()
	coins = int(data.get("coins", 40))
	for one: Dictionary in data.get("food", []):
		put(one.get("kind", ""), Vector3(one.get("x", 0.0), 0, one.get("z", 0.0)), one.get("turn", 0.0))
	show_words("Loaded")


func put(kind: String, place: Vector3, turn: float) -> void:
	if not FOOD.has(kind):
		return
	var one: Node3D = FOOD[kind].instantiate()
	one.set_meta("kind", kind)
	one.position = place
	one.rotation.y = turn
	$Food.add_child(one)


func clear() -> void:
	for one in $Food.get_children():
		$Food.remove_child(one)
		one.queue_free()


func show_words(text: String) -> void:
	words.text = "%s\nCoins: %d" % [text, coins]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var camera := get_viewport().get_camera_3d()
		var top := Plane(Vector3.UP, $Food.global_position.y)
		var hit = top.intersects_ray(camera.project_ray_origin(event.position), camera.project_ray_normal(event.position))
		if hit == null or coins < 2:
			return
		var place: Vector3 = $Food.to_local(hit)
		if absf(place.x) < TABLE.x and absf(place.z) < TABLE.y:
			coins -= 2
			put(FOOD.keys().pick_random(), place, randf() * TAU)
			show_words("Not saved yet")
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F5:
				save_game()
			KEY_F9:
				load_game()
			KEY_DELETE:
				clear()
				show_words("Empty table")
