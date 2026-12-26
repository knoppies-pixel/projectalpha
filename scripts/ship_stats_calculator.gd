class_name ShipStatsCalculator
extends RefCounted

## Pure loadout math. Safe to call from headless tests with no scene tree.

const MIN_SPEED := 0.1
const MIN_ACCEL := 0.01
const MIN_MANEUVER := 0.01
const MIN_MASS := 0.1


static func compute(loadout: ShipLoadout) -> EffectiveFlightStats:
	var stats := EffectiveFlightStats.new()
	if loadout == null or loadout.ship_class == null:
		return stats

	var spec := loadout.ship_class
	stats.max_speed = spec.max_speed
	stats.boost_speed = spec.boost_speed
	stats.acceleration = spec.acceleration
	stats.brake_deceleration = spec.brake_deceleration
	stats.maneuverability = spec.maneuverability
	stats.drift_damping = spec.drift_damping
	stats.mass = spec.mass
	stats.upgrade_slot_count = spec.upgrade_slot_count

	var equipped := equipped_modules(loadout)
	for module in equipped:
		_apply_additive(stats, module)
	for module in equipped:
		_apply_multiplicative(stats, module)

	_clamp_stats(stats)
	# Boost should never be slower than cruise, even if a module only buffs max speed.
	stats.boost_speed = maxf(stats.boost_speed, stats.max_speed)
	return stats


static func equipped_modules(loadout: ShipLoadout) -> Array[ShipUpgradeModule]:
	var equipped: Array[ShipUpgradeModule] = []
	if loadout == null or loadout.ship_class == null:
		return equipped
	var slots := maxi(loadout.ship_class.upgrade_slot_count, 0)
	for module in loadout.upgrades:
		if module == null:
			continue
		if equipped.size() >= slots:
			break
		equipped.append(module)
	return equipped


static func _apply_additive(stats: EffectiveFlightStats, module: ShipUpgradeModule) -> void:
	stats.max_speed += module.max_speed_add
	stats.boost_speed += module.boost_speed_add
	stats.acceleration += module.acceleration_add
	stats.brake_deceleration += module.brake_deceleration_add
	stats.maneuverability += module.maneuverability_add
	stats.drift_damping += module.drift_damping_add
	stats.mass += module.mass_add


static func _apply_multiplicative(stats: EffectiveFlightStats, module: ShipUpgradeModule) -> void:
	stats.max_speed *= module.max_speed_mul
	stats.boost_speed *= module.boost_speed_mul
	stats.acceleration *= module.acceleration_mul
	stats.brake_deceleration *= module.brake_deceleration_mul
	stats.maneuverability *= module.maneuverability_mul
	stats.drift_damping *= module.drift_damping_mul
	stats.mass *= module.mass_mul


static func _clamp_stats(stats: EffectiveFlightStats) -> void:
	stats.max_speed = maxf(stats.max_speed, MIN_SPEED)
	stats.boost_speed = maxf(stats.boost_speed, MIN_SPEED)
	stats.acceleration = maxf(stats.acceleration, MIN_ACCEL)
	stats.brake_deceleration = maxf(stats.brake_deceleration, MIN_ACCEL)
	stats.maneuverability = maxf(stats.maneuverability, MIN_MANEUVER)
	stats.drift_damping = maxf(stats.drift_damping, 0.0)
	stats.mass = maxf(stats.mass, MIN_MASS)
