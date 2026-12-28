class_name HealthBar
extends Control
# A health bar for the screen, or above the head of an enemy: set Follow for that.

signal died

@export var max_health := 100.0
@export var follow: Node3D
@export var height := 2.0  # how far above Follow, in meters

var health := 0.0
var shown := 0.0  # the bright part, moves fast
var trail := 0.0  # the white part, comes after it
var wait := 0.0
var box := StyleBoxFlat.new()


func _ready() -> void:
	health = max_health
	shown = max_health
	trail = max_health
	mouse_filter = Control.MOUSE_FILTER_IGNORE  # clicks go through to the game


func damage(amount: float) -> void:
	if health <= 0.0:
		return  # already dead, so died is sent only once
	health = clampf(health - amount, 0.0, max_health)
	wait = 0.4
	if health <= 0.0:
		died.emit()


func heal(amount: float) -> void:
	if health > 0.0:
		health = clampf(health + amount, 0.0, max_health)


func _process(delta: float) -> void:
	shown = move_toward(shown, health, max_health * 3.0 * delta)
	wait -= delta
	if trail < shown:
		trail = shown
	elif wait <= 0.0:
		trail = move_toward(trail, shown, max_health * 0.6 * delta)
	if follow:
		stay_above()
	queue_redraw()


func stay_above() -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	var point := follow.global_position + Vector3.UP * height
	visible = health > 0.0 and not camera.is_position_behind(point)
	position = camera.unproject_position(point) - size / 2.0


func _draw() -> void:
	draw_part(1.0, Color(0.05, 0.07, 0.12, 0.85), 0.0)
	draw_part(trail / max_health, Color(1, 1, 1, 0.8), 3.0)
	var part := shown / max_health
	draw_part(part, Color.from_hsv(part * 0.35, 0.8, 0.95), 3.0)  # green, yellow, red


func draw_part(part: float, color: Color, edge: float) -> void:
	if part <= 0.0:
		return
	var rect := Rect2(Vector2.ZERO, size).grow(-edge)
	rect.size.x *= part
	box.bg_color = color
	box.set_corner_radius_all(int(rect.size.y / 2.0))
	draw_style_box(box, rect)
