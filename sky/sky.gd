extends Node3D

func _ready() -> void:
	var material := PanoramaSkyMaterial.new()
	material.panorama = load("res://sky/my_sky.png")

	var sky := Sky.new()
	sky.sky_material = material

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky

	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)

	# A light that comes from the same place as the sun in the picture.
	var sun_height := 24.0
	var sun_direction := 25.0
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-sun_height, -sun_direction, 0.0)
	light.shadow_enabled = true
	add_child(light)
