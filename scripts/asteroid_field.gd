class_name AsteroidField
extends Node3D

## Builds the placeholder cube field from an Inspector config.

@export var config: AsteroidFieldConfig
@export var ship: Node3D

var last_spawns: Array[AsteroidSpawn] = []


func spawn_field(field_config: AsteroidFieldConfig, origin: Vector3) -> void:
	config = field_config
	_clear_asteroids()
	last_spawns = AsteroidPlacement.generate(config, origin)
	for spawn in last_spawns:
		_spawn_asteroid(spawn)


func _clear_asteroids() -> void:
	for child in get_children():
		remove_child(child)
		child.free()


func _spawn_asteroid(spawn: AsteroidSpawn) -> void:
	var asteroid := CubeAsteroid.new()
	asteroid.name = "CubeAsteroid"
	asteroid.sync_to_physics = false

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.45, 0.47, 0.5)
	material.roughness = 0.9
	mesh_instance.material_override = material

	var collision_shape := CollisionShape3D.new()
	collision_shape.name = "Collision"

	asteroid.add_child(mesh_instance)
	asteroid.add_child(collision_shape)
	add_child(asteroid)
	asteroid.setup(spawn, mesh_instance, collision_shape)
