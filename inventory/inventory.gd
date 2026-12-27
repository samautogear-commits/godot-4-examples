extends Control

@export var icons: Array[Texture2D]
@export var columns := 6
@export var rows := 4
@export var slot_size := 96

var slots: Array[Slot] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var middle := CenterContainer.new()
	add_child(middle)
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var grid := GridContainer.new()
	grid.columns = columns
	middle.add_child(grid)
	for i in columns * rows:
		var slot := Slot.new()
		slot.custom_minimum_size = Vector2(slot_size, slot_size)
		grid.add_child(slot)
		slots.append(slot)
	# Something to play with. Your game calls add_item() itself.
	for icon in icons:
		add_item(icon, 3)


# Adds to a pile of the same item, or uses the first empty slot.
# Returns false when the bag is full.
func add_item(icon: Texture2D, amount := 1) -> bool:
	for slot in slots:
		if slot.amount > 0 and slot.icon == icon:
			slot.fill(icon, slot.amount + amount)
			return true
	for slot in slots:
		if slot.amount == 0:
			slot.fill(icon, amount)
			return true
	return false


class Slot extends Panel:
	var icon: Texture2D
	var amount := 0
	var picture := TextureRect.new()
	var number := Label.new()

	func _ready() -> void:
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		number.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		number.add_theme_constant_override("outline_size", 8)
		number.add_theme_color_override("font_outline_color", Color.BLACK)
		add_child(number)
		number.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)

	func fill(new_icon: Texture2D, new_amount: int) -> void:
		icon = new_icon if new_amount > 0 else null
		amount = new_amount
		picture.texture = icon
		number.text = str(amount) if amount > 1 else ""

	# Godot calls this when the player starts to drag.
	func _get_drag_data(_at: Vector2) -> Variant:
		if amount == 0:
			return null
		var ghost := TextureRect.new()
		ghost.texture = icon
		ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ghost.size = size
		ghost.position = -size / 2.0
		var holder := Control.new()
		holder.add_child(ghost)
		set_drag_preview(holder)
		return self

	func _can_drop_data(_at: Vector2, data: Variant) -> bool:
		return data is Slot and data != self

	# Same item: make one pile. Anything else: the two slots swap.
	func _drop_data(_at: Vector2, data: Variant) -> void:
		var from: Slot = data
		if from.icon == icon:
			fill(icon, amount + from.amount)
			from.fill(null, 0)
		else:
			var old_icon := icon
			var old_amount := amount
			fill(from.icon, from.amount)
			from.fill(old_icon, old_amount)
