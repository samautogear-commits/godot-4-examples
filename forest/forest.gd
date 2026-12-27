extends Node3D

@export var model: PackedScene
@export var count := 2000
@export var area := 120.0

func _ready() -> void:
	var example := model.instantiate()
	var tree := example as MeshInstance3D
	if tree == null:  # the mesh is not at the top, so look for it
		tree = example.find_children("*", "MeshInstance3D", true, false)[0]

	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = tree.mesh
	many.instance_count = count

	for i in count:
		var turn := Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.7, 1.4))
		var place := Vector3(randf() - 0.5, 0, randf() - 0.5) * area
		many.set_instance_transform(i, Transform3D(turn, place))

	var forest := MultiMeshInstance3D.new()
	forest.multimesh = many
	add_child(forest)
	example.free()
