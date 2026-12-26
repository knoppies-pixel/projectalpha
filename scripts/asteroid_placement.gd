class_name AsteroidPlacement
extends RefCounted

## Seeded asteroid layout. No scene tree required.

const MAX_ATTEMPTS_PER_ASTEROID := 96


static func generate(config: AsteroidFieldConfig, origin: Vector3 = Vector3.ZERO) -> Array[AsteroidSpawn]:
	var spawns: Array[AsteroidSpawn] = []
	if config == null or config.count <= 0:
		return spawns

	var rng := RandomNumberGenerator.new()
	rng.seed = config.rng_seed

	var min_size := minf(config.min_size, config.max_size)
	var max_size := maxf(config.min_size, config.max_size)
	var min_drift := minf(config.min_drift_speed, config.max_drift_speed)
	var max_drift := maxf(config.min_drift_speed, config.max_drift_speed)
	var min_tumble := minf(config.min_tumble_speed, config.max_tumble_speed)
	var max_tumble := maxf(config.min_tumble_speed, config.max_tumble_speed)
	var spawn_radius := maxf(config.spawn_radius, 0.0)
	var safe_zone := maxf(config.ship_safe_zone, 0.0)
	var min_spacing := maxf(config.min_spacing, 0.0)

	for _i in config.count:
		var spawn := AsteroidSpawn.new()
		spawn.size = rng.randf_range(min_size, max_size)
		spawn.position = _pick_position(
			rng,
			origin,
			spawn_radius,
			safe_zone,
			spawn.bounding_radius(),
			min_spacing,
			spawns
		)
		spawn.drift_velocity = _random_unit_vector(rng) * rng.randf_range(min_drift, max_drift)
		spawn.tumble_axis = _random_unit_vector(rng)
		spawn.tumble_speed = rng.randf_range(min_tumble, max_tumble)
		spawns.append(spawn)

	return spawns


static func is_outside_safe_zone(spawn: AsteroidSpawn, origin: Vector3, safe_zone: float) -> bool:
	if spawn == null:
		return false
	return spawn.position.distance_to(origin) >= safe_zone + spawn.bounding_radius()


static func surface_gap(a: AsteroidSpawn, b: AsteroidSpawn) -> float:
	if a == null or b == null:
		return 0.0
	return a.position.distance_to(b.position) - a.bounding_radius() - b.bounding_radius()


static func _pick_position(
	rng: RandomNumberGenerator,
	origin: Vector3,
	spawn_radius: float,
	safe_zone: float,
	bounding_radius: float,
	min_spacing: float,
	existing: Array[AsteroidSpawn]
) -> Vector3:
	var min_distance := safe_zone + bounding_radius
	var max_distance := maxf(spawn_radius, min_distance)
	var best := origin + Vector3.RIGHT * min_distance
	var best_gap := -INF

	for _attempt in MAX_ATTEMPTS_PER_ASTEROID:
		var radius := _uniform_shell_radius(rng, min_distance, max_distance)
		var candidate := origin + _random_unit_vector(rng) * radius
		if candidate.distance_to(origin) < min_distance:
			continue
		var gap := _nearest_surface_gap(candidate, bounding_radius, existing)
		if gap >= min_spacing:
			return candidate
		if gap > best_gap:
			best_gap = gap
			best = candidate

	return best


static func _uniform_shell_radius(rng: RandomNumberGenerator, min_distance: float, max_distance: float) -> float:
	# Cube-root sampling fills the spherical shell by volume instead of crowding the inner radius.
	var u := rng.randf()
	var min_cubed := min_distance * min_distance * min_distance
	var max_cubed := max_distance * max_distance * max_distance
	return pow(lerpf(min_cubed, max_cubed, u), 1.0 / 3.0)


static func _nearest_surface_gap(candidate: Vector3, bounding_radius: float, existing: Array[AsteroidSpawn]) -> float:
	if existing.is_empty():
		return INF
	var nearest := INF
	for other in existing:
		var gap := candidate.distance_to(other.position) - bounding_radius - other.bounding_radius()
		nearest = minf(nearest, gap)
	return nearest


static func _random_unit_vector(rng: RandomNumberGenerator) -> Vector3:
	# Spherical sampling avoids the clustering a naive cube-normalized vector would cause.
	var z := rng.randf_range(-1.0, 1.0)
	var theta := rng.randf_range(0.0, TAU)
	var r := sqrt(maxf(0.0, 1.0 - z * z))
	return Vector3(r * cos(theta), r * sin(theta), z)
