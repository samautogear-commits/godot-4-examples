extends Node3D
# Day and night: moves the sun and the moon, colors the sky, shows stars, turns on lamps.

signal night_started
signal day_started

@export var hour := 9.0  # 0 to 24
@export var minutes_per_day := 4.0  # real minutes for one whole day
@export var direction := 30.0  # turns the path of the sun, in degrees

const NIGHT_TOP := Color(0.01, 0.015, 0.05)
const NIGHT_HORIZON := Color(0.05, 0.07, 0.16)
const DAY_TOP := Color(0.18, 0.42, 0.8)
const DAY_HORIZON := Color(0.62, 0.76, 0.9)
const SUNSET := Color(1.0, 0.45, 0.2)

var sun := DirectionalLight3D.new()
var moon := DirectionalLight3D.new()
var environment := Environment.new()
var colors := ProceduralSkyMaterial.new()
var night := false


func _ready() -> void:
	var sky := Sky.new()
	sky.sky_material = colors
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	sky.process_mode = Sky.PROCESS_MODE_REALTIME  # the sky changes all the time
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.ambient_light_sky_contribution = 0.5  # half from the sky, half from the horizon color
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)

	colors.sky_cover = make_stars()
	colors.sun_angle_max = 7.0  # a smaller glow around the sun and the moon
	sun.shadow_enabled = true
	moon.shadow_enabled = true
	moon.light_color = Color(0.6, 0.72, 1.0)
	add_child(sun)
	add_child(moon)
	show_hour()
	set_lamps()


func _process(delta: float) -> void:
	hour = fposmod(hour + delta * 24.0 / (minutes_per_day * 60.0), 24.0)
	show_hour()


func show_hour() -> void:
	# 6 o'clock: the sun comes up. 12: it is at the top. 18: it goes down.
	var angle := (hour - 6.0) / 24.0 * TAU
	var path := Basis(Vector3.UP, deg_to_rad(direction)) * Basis(Vector3.BACK, 0.5)
	sun.basis = path * Basis(Vector3.RIGHT, -angle)
	moon.basis = path * Basis(Vector3.RIGHT, PI - angle)
	var height := sun.basis.z.y  # 1 is high in the sky, below 0 is under the ground

	sun.light_energy = smoothstep(-0.05, 0.2, height) * 1.4
	sun.light_color = SUNSET.lerp(Color(1.0, 0.97, 0.9), smoothstep(0.0, 0.4, height))
	sun.visible = sun.light_energy > 0.0
	moon.light_energy = smoothstep(0.05, 0.3, -height) * 0.25
	moon.visible = moon.light_energy > 0.0

	var day := smoothstep(-0.15, 0.3, height)
	var red := 1.0 - smoothstep(0.0, 0.3, absf(height))
	var horizon := NIGHT_HORIZON.lerp(DAY_HORIZON, day).lerp(SUNSET, red * 0.7)
	colors.sky_top_color = NIGHT_TOP.lerp(DAY_TOP, day)
	colors.sky_horizon_color = horizon
	colors.ground_horizon_color = horizon
	colors.ground_bottom_color = horizon.darkened(0.6)
	colors.sky_cover_modulate = Color(1, 1, 1, 1.0 - smoothstep(-0.25, 0.0, height))
	environment.ambient_light_color = horizon

	if night != (height < 0.05):
		night = not night
		set_lamps()
		if night:
			night_started.emit()
		else:
			day_started.emit()


func set_lamps() -> void:
	for lamp in get_tree().get_nodes_in_group("lamps"):
		lamp.visible = night


func clock() -> String:
	return "%02d:%02d" % [int(hour), int(fmod(hour, 1.0) * 60.0)]


func make_stars() -> ImageTexture:
	var image := Image.create_empty(2048, 1024, false, Image.FORMAT_RGBA8)
	for i in 1800:
		# asin spreads the stars evenly, or too many would sit at the top.
		var y := int((asin(randf_range(-1.0, 1.0)) / PI + 0.5) * 1023.0)
		image.set_pixel(randi() % 2048, y, Color(1, 1, 1, randf_range(0.2, 1.0)))
	return ImageTexture.create_from_image(image)
