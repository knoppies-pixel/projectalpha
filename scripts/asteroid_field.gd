class_name AsteroidField
extends Node3D

## Places asteroids from its config. What an asteroid is made of is up to config.asteroid_scene.

@export var config: AsteroidFieldConfig

var last_spawns: Array[AsteroidSpawn] = []


## Rebuilds the field with its safe zone centred on origin (global space).
func spawn_field(origin: Vector3) -> void:
	_clear_asteroids()
	last_spawns.clear()
	if config == null or config.asteroid_scene == null:
		push_error("AsteroidField needs a config with an asteroid_scene.")
		return

	last_spawns = AsteroidPlacement.generate(config, origin)
	for spawn in last_spawns:
		var asteroid := config.asteroid_scene.instantiate() as Asteroid
		if asteroid == null:
			push_error("asteroid_scene must have an Asteroid script on its root node.")
			return
		add_child(asteroid)
		asteroid.setup(spawn)


func _clear_asteroids() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
