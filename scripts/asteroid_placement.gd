class_name AsteroidPlacement
extends RefCounted

## Seeded cube-field layout. No scene tree required.

const MAX_ATTEMPTS_PER_ASTEROID := 48


static func generate(config: AsteroidFieldConfig, origin: Vector3 = Vector3.ZERO) -> Array[AsteroidSpawn]:
	var spawns: Array[AsteroidSpawn] = []
	if config == null or config.count <= 0:
		return spawns

	var rng := RandomNumberGenerator.new()
	rng.seed = config.rng_seed

	var min_size := minf(config.min_cube_size, config.max_cube_size)
	var max_size := maxf(config.min_cube_size, config.max_cube_size)
	var min_drift := minf(config.min_drift_speed, config.max_drift_speed)
	var max_drift := maxf(config.min_drift_speed, config.max_drift_speed)
	var min_tumble := minf(config.min_tumble_speed, config.max_tumble_speed)
	var max_tumble := maxf(config.min_tumble_speed, config.max_tumble_speed)
	var spawn_radius := maxf(config.spawn_radius, 0.0)
	var safe_zone := maxf(config.ship_safe_zone, 0.0)

	for _i in config.count:
		var spawn := AsteroidSpawn.new()
		spawn.size = rng.randf_range(min_size, max_size)
		spawn.position = _pick_position(rng, origin, spawn_radius, safe_zone, spawn.cube_radius())
		spawn.drift_velocity = _random_unit_vector(rng) * rng.randf_range(min_drift, max_drift)
		spawn.tumble_axis = _random_unit_vector(rng)
		spawn.tumble_speed = rng.randf_range(min_tumble, max_tumble)
		spawns.append(spawn)

	return spawns


static func is_outside_safe_zone(spawn: AsteroidSpawn, origin: Vector3, safe_zone: float) -> bool:
	if spawn == null:
		return false
	return spawn.position.distance_to(origin) >= safe_zone + spawn.cube_radius()


static func _pick_position(
	rng: RandomNumberGenerator,
	origin: Vector3,
	spawn_radius: float,
	safe_zone: float,
	cube_radius: float
) -> Vector3:
	var min_distance := safe_zone + cube_radius
	var max_distance := maxf(spawn_radius, min_distance)

	for _attempt in MAX_ATTEMPTS_PER_ASTEROID:
		var candidate := origin + _random_unit_vector(rng) * rng.randf_range(min_distance, max_distance)
		if candidate.distance_to(origin) >= min_distance:
			return candidate

	# Fallback keeps the cube on the safe-zone shell if rejection sampling fails.
	return origin + Vector3.RIGHT * min_distance


static func _random_unit_vector(rng: RandomNumberGenerator) -> Vector3:
	# Spherical sampling avoids the clustering a naive cube-normalized vector would cause.
	var z := rng.randf_range(-1.0, 1.0)
	var theta := rng.randf_range(0.0, TAU)
	var r := sqrt(maxf(0.0, 1.0 - z * z))
	return Vector3(r * cos(theta), r * sin(theta), z)
