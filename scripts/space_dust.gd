class_name SpaceDust
extends MeshInstance3D

## Motes streaking past the canopy. In open space nothing else shows speed or sideways drift.
## The shader wraps a fixed cloud around the camera, so the cloud never needs respawning.

@export var ship: ShipController
@export_range(0, 4000, 10) var mote_count: int = 700


func _ready() -> void:
	mesh = _build_motes()
	# The shader moves every vertex next to the camera, so the mesh's own bounds mean nothing.
	custom_aabb = AABB(Vector3.ONE * -100000.0, Vector3.ONE * 200000.0)


func _process(_delta: float) -> void:
	set_instance_shader_parameter(&"ship_velocity", ship.velocity)


func _build_motes() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	for _i in mote_count:
		var mote := Vector3(rng.randf(), rng.randf(), rng.randf())
		# Both ends share a position; the shader stretches the UV.x = 1 end along the velocity.
		vertices.append_array([mote, mote])
		uvs.append_array([Vector2.ZERO, Vector2.RIGHT])

	var motes := ArrayMesh.new()
	if vertices.is_empty():
		return motes
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	motes.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
	return motes
