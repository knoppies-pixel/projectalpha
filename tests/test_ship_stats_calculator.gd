class_name TestShipStatsCalculator
extends RefCounted

## Craft stats from starter classes and upgrade modules.


static func run(t: TestAssert) -> void:
	var fighter := load("res://data/fighter.tres") as ShipClassSpec
	var hauler := load("res://data/hauler.tres") as ShipClassSpec
	var pulse := load("res://data/pulse_drive.tres") as ShipUpgradeModule
	var gyro := load("res://data/gyro_array.tres") as ShipUpgradeModule

	t.is_true(fighter != null, "fighter.tres loads as ShipClassSpec")
	t.is_true(hauler != null, "hauler.tres loads as ShipClassSpec")
	t.is_true(pulse != null, "pulse_drive.tres loads as ShipUpgradeModule")
	t.is_true(gyro != null, "gyro_array.tres loads as ShipUpgradeModule")
	if fighter == null or hauler == null or pulse == null or gyro == null:
		return

	var fighter_loadout := ShipLoadout.new()
	fighter_loadout.ship_class = fighter
	var hauler_loadout := ShipLoadout.new()
	hauler_loadout.ship_class = hauler

	var fighter_stats := ShipStatsCalculator.compute(fighter_loadout)
	var hauler_stats := ShipStatsCalculator.compute(hauler_loadout)

	t.almost_eq(fighter_stats.max_speed, fighter.max_speed, "fighter max speed matches class spec")
	t.almost_eq(hauler_stats.max_speed, hauler.max_speed, "hauler max speed matches class spec")
	t.greater(fighter_stats.max_speed, hauler_stats.max_speed, "fighter cruises faster than hauler")
	t.greater(fighter_stats.boost_speed, hauler_stats.boost_speed, "fighter boosts faster than hauler")
	t.greater(fighter_stats.acceleration, hauler_stats.acceleration, "fighter accelerates harder than hauler")
	t.greater(fighter_stats.maneuverability, hauler_stats.maneuverability, "fighter turns harder than hauler")
	t.greater(hauler_stats.mass, fighter_stats.mass, "hauler is heavier than fighter")
	t.greater(float(hauler.upgrade_slot_count), float(fighter.upgrade_slot_count), "hauler has more upgrade slots")

	var upgraded := ShipLoadout.new()
	upgraded.ship_class = fighter
	upgraded.upgrades = [pulse]
	var upgraded_stats := ShipStatsCalculator.compute(upgraded)
	t.greater(upgraded_stats.max_speed, fighter_stats.max_speed, "pulse drive raises fighter max speed")
	t.greater(upgraded_stats.boost_speed, fighter_stats.boost_speed, "pulse drive raises fighter boost speed")
	t.greater(upgraded_stats.acceleration, fighter_stats.acceleration, "pulse drive raises fighter acceleration")

	var expected_max := (fighter.max_speed + pulse.max_speed_add) * pulse.max_speed_mul
	t.almost_eq(upgraded_stats.max_speed, expected_max, "additive then multiplicative max speed matches formula")

	var gyro_loadout := ShipLoadout.new()
	gyro_loadout.ship_class = fighter
	gyro_loadout.upgrades = [gyro]
	var gyro_stats := ShipStatsCalculator.compute(gyro_loadout)
	t.greater(gyro_stats.maneuverability, fighter_stats.maneuverability, "gyro array raises maneuverability")
	t.greater(gyro_stats.drift_damping, fighter_stats.drift_damping, "gyro array raises drift damping")

	var stacked := ShipLoadout.new()
	stacked.ship_class = fighter
	stacked.upgrades = [pulse, gyro]
	var stacked_stats := ShipStatsCalculator.compute(stacked)
	t.greater(stacked_stats.max_speed, fighter_stats.max_speed, "stacked upgrades keep pulse speed gain")
	t.greater(stacked_stats.maneuverability, fighter_stats.maneuverability, "stacked upgrades keep gyro handling gain")

	var overflow := ShipLoadout.new()
	overflow.ship_class = fighter
	overflow.upgrades = [pulse, pulse, pulse, pulse]
	var overflow_stats := ShipStatsCalculator.compute(overflow)
	var three_pulse := ShipLoadout.new()
	three_pulse.ship_class = fighter
	three_pulse.upgrades = [pulse, pulse, pulse]
	var three_stats := ShipStatsCalculator.compute(three_pulse)
	t.almost_eq(overflow_stats.max_speed, three_stats.max_speed, "modules beyond slot count are ignored")
	t.eq(ShipStatsCalculator.equipped_modules(overflow).size(), fighter.upgrade_slot_count, "equipped module count respects slot limit")

	var sparse := ShipLoadout.new()
	sparse.ship_class = fighter
	sparse.upgrades = [null, pulse]
	t.eq(ShipStatsCalculator.equipped_modules(sparse).size(), 1, "null upgrade slots are not counted as equipped")

	var empty := ShipStatsCalculator.compute(null)
	t.almost_eq(empty.max_speed, 0.0, "null loadout returns empty stats")

	var fighter_asset := load("res://data/fighter_loadout.tres") as ShipLoadout
	var hauler_asset := load("res://data/hauler_loadout.tres") as ShipLoadout
	t.is_true(fighter_asset != null and fighter_asset.ship_class != null, "fighter_loadout.tres loads with a class")
	t.is_true(hauler_asset != null and hauler_asset.ship_class != null, "hauler_loadout.tres loads with a class")
	if fighter_asset and hauler_asset:
		var fighter_asset_stats := ShipStatsCalculator.compute(fighter_asset)
		var hauler_asset_stats := ShipStatsCalculator.compute(hauler_asset)
		t.greater(fighter_asset_stats.max_speed, hauler_asset_stats.max_speed, "starter loadouts keep fighter faster than hauler")

	_test_every_stat(t, fighter)


## Walks STAT_MINIMUMS so a stat added later is covered, and a missing property fails here.
static func _test_every_stat(t: TestAssert, fighter: ShipClassSpec) -> void:
	for stat: StringName in ShipStatsCalculator.STAT_MINIMUMS:
		var module := ShipUpgradeModule.new()
		module.set("%s_add" % stat, 2.0)
		module.set("%s_mul" % stat, 1.5)
		var loadout := ShipLoadout.new()
		loadout.ship_class = fighter
		loadout.upgrades = [module]
		var expected: float = (fighter.get(stat) + 2.0) * 1.5
		# Boost may be raised to match cruise, so its floor is part of the rule.
		if stat == &"boost_speed":
			expected = maxf(expected, fighter.max_speed)
		t.almost_eq(ShipStatsCalculator.compute(loadout).get(stat), expected, "a module changes %s" % stat)

		module.set("%s_add" % stat, -1000.0)
		var floored: float = ShipStatsCalculator.compute(loadout).get(stat)
		var minimum: float = ShipStatsCalculator.STAT_MINIMUMS[stat]
		if stat == &"boost_speed":
			minimum = fighter.max_speed
		t.almost_eq(floored, minimum, "%s cannot fall below its minimum" % stat)
