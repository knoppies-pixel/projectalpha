class_name CubeAsteroid
extends Asteroid

## Milestone 1 placeholder body: one box. The rock material lives on the scene's mesh node.

@export var mesh_instance: MeshInstance3D
@export var collision_shape: CollisionShape3D


func _build_body(spawn: AsteroidSpawn) -> void:
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3.ONE * spawn.size
	mesh_instance.mesh = box_mesh

	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3.ONE * spawn.size
	collision_shape.shape = box_shape
