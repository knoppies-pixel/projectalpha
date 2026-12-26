class_name ShipStatsCalculator
extends RefCounted

## Pure loadout math. Safe to call from headless tests with no scene tree.

const MIN_MASS := 0.1

## Every upgradeable stat and its lowest legal value. To add one, list it here and declare it as
## `stat` on ShipClassSpec and EffectiveFlightStats, and as `stat_add` / `stat_mul` on
## ShipUpgradeModule.
const STAT_MINIMUMS := {
	&"max_speed": 0.1,
	&"boost_speed": 0.1,
	&"acceleration": 0.01,
	&"brake_deceleration": 0.01,
	&"maneuverability": 0.01,
	&"drift_damping": 0.0,
	&"mass": MIN_MASS,
}


static func compute(loadout: ShipLoadout) -> EffectiveFlightStats:
	var stats := EffectiveFlightStats.new()
	if loadout == null or loadout.ship_class == null:
		return stats

	var equipped := equipped_modules(loadout)
	for stat: StringName in STAT_MINIMUMS:
		var value: float = loadout.ship_class.get(stat)
		# All additions land before any multiplier, so module order never matters.
		for module in equipped:
			value += module.get("%s_add" % stat)
		for module in equipped:
			value *= module.get("%s_mul" % stat)
		stats.set(stat, maxf(value, STAT_MINIMUMS[stat]))

	# Boost should never be slower than cruise, even if a module only buffs max speed.
	stats.boost_speed = maxf(stats.boost_speed, stats.max_speed)
	return stats


## Installed modules that fit the class's slots. Empty slots are skipped, extras ignored.
static func equipped_modules(loadout: ShipLoadout) -> Array[ShipUpgradeModule]:
	var equipped: Array[ShipUpgradeModule] = []
	if loadout == null or loadout.ship_class == null:
		return equipped
	for module in loadout.upgrades:
		if equipped.size() >= loadout.ship_class.upgrade_slot_count:
			break
		if module != null:
			equipped.append(module)
	return equipped
