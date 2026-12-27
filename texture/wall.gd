extends MeshInstance3D

func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_texture = load("res://texture/bricks_color.jpg")

	material.normal_enabled = true
	material.normal_texture = load("res://texture/bricks_normal.jpg")
	material.normal_scale = 1.0

	material.roughness = 0.9
	material.uv1_scale = Vector3(3, 3, 3)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	material_override = material
