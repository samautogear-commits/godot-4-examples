extends Control
# A main menu with options. The same script is also a pause menu: tick Is Pause Menu.

@export var title := "My Game"
@export_file("*.tscn") var game_scene := ""
@export var is_pause_menu := false
@export_group("Pictures")
@export var button_normal: Texture2D
@export var button_hover: Texture2D
@export var button_pressed: Texture2D
@export var panel_picture: Texture2D

const SAVE := "user://options.cfg"

var main_page: VBoxContainer
var options_page: VBoxContainer
var volume := HSlider.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # works while the game is paused
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if is_pause_menu:
		var shade := ColorRect.new()
		shade.color = Color(0, 0, 0, 0.5)
		add_child(shade)
		shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var middle := CenterContainer.new()
	add_child(middle)
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	if panel_picture:
		panel.add_theme_stylebox_override("panel", picture_box(panel_picture, 64, 56))
	middle.add_child(panel)

	main_page = new_page(panel, title)
	add_button(main_page, "Go on" if is_pause_menu else "Play", play)
	add_button(main_page, "Options", show_page.bind(true))
	if not OS.has_feature("web"):  # a web page cannot close itself
		add_button(main_page, "Quit", get_tree().quit)

	options_page = new_page(panel, "Options")
	options_page.add_child(new_label("Volume", 26))
	volume.max_value = 1.0
	volume.step = 0.05
	volume.custom_minimum_size = Vector2(340, 40)
	volume.add_theme_stylebox_override("slider", bar(Color(0.1, 0.14, 0.3)))
	volume.add_theme_stylebox_override("grabber_area", bar(Color(0.2, 0.6, 1.0)))
	volume.add_theme_stylebox_override("grabber_area_highlight", bar(Color(0.4, 0.75, 1.0)))
	volume.value_changed.connect(set_volume)
	options_page.add_child(volume)
	add_button(options_page, "Back", show_page.bind(false))

	load_options()
	show_page(false)
	visible = not is_pause_menu


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):  # the Esc key
		return
	if visible and options_page.visible:
		show_page(false)
	elif is_pause_menu:
		pause(not visible)


func play() -> void:
	if is_pause_menu:
		pause(false)
	elif game_scene != "":
		get_tree().change_scene_to_file(game_scene)


func pause(on: bool) -> void:
	get_tree().paused = on
	visible = on
	if on:
		show_page(false)


func show_page(options: bool) -> void:
	main_page.visible = not options
	options_page.visible = options
	# Pick the first button, so arrow keys and gamepads work at once.
	var page := options_page if options else main_page
	for child in page.get_children():
		if child is Button and is_visible_in_tree():
			child.grab_focus()
			break


func set_volume(value: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(value))
	var file := ConfigFile.new()
	file.set_value("sound", "volume", value)
	file.save(SAVE)


func load_options() -> void:
	var file := ConfigFile.new()
	file.load(SAVE)  # a missing file is fine, then the volume is 1
	volume.set_value_no_signal(file.get_value("sound", "volume", 1.0))
	AudioServer.set_bus_volume_db(0, linear_to_db(volume.value))


func new_page(parent: Control, words: String) -> VBoxContainer:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 22)
	parent.add_child(page)
	page.add_child(new_label(words, 48))
	return page


func new_label(words: String, size_of_text: int) -> Label:
	var label := Label.new()
	label.text = words
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size_of_text)
	label.add_theme_constant_override("outline_size", 10)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.2))
	return label


func add_button(page: VBoxContainer, words: String, action: Callable) -> void:
	var button := Button.new()
	button.text = words
	button.custom_minimum_size = Vector2(340, 92)
	button.add_theme_font_size_override("font_size", 32)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_constant_override("outline_size", 8)
	button.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.2))
	if button_normal:
		button.add_theme_stylebox_override("normal", picture_box(button_normal, 48, 0))
		button.add_theme_stylebox_override("hover", picture_box(button_hover, 48, 0))
		button.add_theme_stylebox_override("pressed", picture_box(button_pressed, 48, 0))
		# The frame around the picked button, for keyboard and gamepad.
		var frame := StyleBoxFlat.new()
		frame.draw_center = false
		frame.set_border_width_all(4)
		frame.set_corner_radius_all(30)
		button.add_theme_stylebox_override("focus", frame)
	button.pressed.connect(action)
	page.add_child(button)


func bar(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(9)
	box.content_margin_top = 9
	box.content_margin_bottom = 9
	return box


# The corners keep their shape, only the middle gets wider (9-slice).
func picture_box(picture: Texture2D, corner: float, inside: float) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = picture
	box.set_texture_margin_all(corner)
	box.set_content_margin_all(inside)
	box.set_expand_margin_all(16)  # room for the shadow
	return box
