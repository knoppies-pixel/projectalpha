class_name TestAsteroidPlacement
extends RefCounted

## Deterministic asteroid placement that stays outside the ship safe zone.


static func run(t: TestAssert) -> void:
	var config := load("res://data/asteroid_field.tres") as AsteroidFieldConfig
	t.is_true(config != null, "asteroid_field.tres loads as AsteroidFieldConfig")
	if config == null:
		return

	var origin := Vector3.ZERO
	var first := AsteroidPlacement.generate(config, origin)
	var second := AsteroidPlacement.generate(config, origin)

	t.eq(first.size(), config.count, "placement count matches config")
	t.eq(second.size(), first.size(), "same seed produces the same asteroid count")

	var all_outside := true
	var all_inside_radius := true
	var sizes_in_range := true
	var min_gap := INF
	var farthest := 0.0
	var median_samples: Array[float] = []
	for i in first.size():
		var spawn := first[i]
		if not AsteroidPlacement.is_outside_safe_zone(spawn, origin, config.ship_safe_zone):
			all_outside = false
		if spawn.position.distance_to(origin) > config.spawn_radius + 0.001:
			all_inside_radius = false
		if spawn.size < config.min_size - 0.001 or spawn.size > config.max_size + 0.001:
			sizes_in_range = false
		var origin_distance := spawn.position.distance_to(origin)
		farthest = maxf(farthest, origin_distance)
		median_samples.append(origin_distance)
		for j in range(i + 1, first.size()):
			min_gap = minf(min_gap, AsteroidPlacement.surface_gap(spawn, first[j]))
		t.almost_eq(spawn.position.x, second[i].position.x, "seed reproduces asteroid %d x" % i)
		t.almost_eq(spawn.position.y, second[i].position.y, "seed reproduces asteroid %d y" % i)
		t.almost_eq(spawn.position.z, second[i].position.z, "seed reproduces asteroid %d z" % i)
		t.almost_eq(spawn.size, second[i].size, "seed reproduces asteroid %d size" % i)
		t.almost_eq(spawn.drift_velocity.x, second[i].drift_velocity.x, "seed reproduces asteroid %d drift x" % i)
		t.almost_eq(spawn.tumble_speed, second[i].tumble_speed, "seed reproduces asteroid %d tumble" % i)

	t.is_true(all_outside, "every asteroid stays outside the ship safe zone")
	t.is_true(all_inside_radius, "every asteroid stays within spawn radius")
	t.is_true(sizes_in_range, "every asteroid size stays inside the configured range")
	t.greater(min_gap, config.min_spacing - 0.05, "asteroids keep the configured minimum surface spacing")
	t.greater(farthest, config.spawn_radius * 0.7, "the field reaches the outer belt instead of clumping near spawn")
	median_samples.sort()
	var median_distance := median_samples[median_samples.size() / 2]
	t.greater(median_distance, config.spawn_radius * 0.45, "volume sampling keeps the median asteroid well outside the safe zone")

	var other := config.duplicate() as AsteroidFieldConfig
	other.rng_seed = config.rng_seed + 99
	var different := AsteroidPlacement.generate(other, origin)
	var differed := false
	for i in mini(first.size(), different.size()):
		if first[i].position.distance_to(different[i].position) > 0.01:
			differed = true
			break
	t.is_true(differed, "a different seed produces a different field layout")

	var offset_origin := Vector3(25.0, -10.0, 8.0)
	var offset_field := AsteroidPlacement.generate(config, offset_origin)
	var offset_outside := true
	for spawn in offset_field:
		if not AsteroidPlacement.is_outside_safe_zone(spawn, offset_origin, config.ship_safe_zone):
			offset_outside = false
			break
	t.is_true(offset_outside, "safe zone is respected around a non-zero ship origin")

	var crowded := config.duplicate() as AsteroidFieldConfig
	crowded.count = 60
	crowded.spawn_radius = 120.0
	crowded.min_spacing = 100.0
	var crowded_field := AsteroidPlacement.generate(crowded, origin)
	t.eq(crowded_field.size(), 60, "a field too dense for its spacing still spawns every asteroid")
	var crowded_outside := true
	for spawn in crowded_field:
		crowded_outside = crowded_outside and AsteroidPlacement.is_outside_safe_zone(spawn, origin, crowded.ship_safe_zone)
	t.is_true(crowded_outside, "an overfull field still keeps the ship safe zone clear")
	t.eq(AsteroidPlacement.generate(null).size(), 0, "a missing config places nothing")
