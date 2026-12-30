extends Node
# Shows the examples one after the other. Tab shows the next one. The keys 1 to 9, 0, - and = open the first twelve.
# Every example also runs alone: open its scene and press F6.

const EXAMPLES := [
	["sky", "360 sky with matching sun"],
	["water", "Water with waves and foam"],
	["texture", "Texture with a normal map"],
	["sounds", "Fast sounds that overlap. Press Space many times"],
	["animal", "Animations. Hold Up to walk, Shift and Up to run"],
	["explosion", "Explosion from a picture sheet. Press Space"],
	["forest", "A forest of 2000 trees"],
	["inventory", "Bag with drag and drop"],
	["menu", "Main menu with options and volume"],
	["health", "Health bars. Space hits the robot, H hits you, J heals you"],
	["save", "Save and load. Click on the table, then F5 saves and F9 loads"],
	["daynight", "Day and night. Hold the right arrow key to run the time"],
	["enemy", "A robot that sees you. Walk with the arrow keys and hide behind the walls"],
	["camera", "Third person camera. Click, then turn with the mouse. W A S D walk, Shift runs, Space jumps, Escape frees the mouse"],
	["coins", "Pick up all ten coins. Click, then turn with the mouse. W A S D walk, Shift runs, Space jumps"],
	["doors", "Doors. Walk near and press E. The right one needs the key from the left room"],
	["platform", "Lift and moving platforms. Walk onto the orange lift. W A S D walk, Shift runs, Space jumps"],
]

var current: Node
var number := 0
var words := Label.new()


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	words.position = Vector2(24, 18)
	words.add_theme_font_size_override("font_size", 26)
	words.add_theme_constant_override("outline_size", 8)
	words.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	layer.add_child(words)
	open(0)


func open(which: int) -> void:
	number = which
	if current:
		current.queue_free()
	var folder: String = EXAMPLES[which][0]
	current = load("res://%s/%s.tscn" % [folder, folder]).instantiate()
	add_child(current)
	words.text = "%d. %s\nTab: next example" % [which + 1, EXAMPLES[which][1]]


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			open((number + 1) % EXAMPLES.size())
			get_viewport().set_input_as_handled()
		elif event.keycode >= KEY_1 and event.keycode <= KEY_9:
			open(event.keycode - KEY_1)
		elif event.keycode == KEY_0:
			open(9)
		elif event.keycode == KEY_MINUS:
			open(10)
		elif event.keycode == KEY_EQUAL:
			open(11)
