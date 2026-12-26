class_name EffectiveFlightStats
extends RefCounted

## Computed flight numbers after class stats and upgrades. Not an Inspector resource.

var max_speed: float = 0.0
var boost_speed: float = 0.0
var acceleration: float = 0.0
var brake_deceleration: float = 0.0
var maneuverability: float = 0.0
var drift_damping: float = 0.0
var mass: float = 1.0
var upgrade_slot_count: int = 0


func duplicate_stats() -> EffectiveFlightStats:
	var copy := EffectiveFlightStats.new()
	copy.max_speed = max_speed
	copy.boost_speed = boost_speed
	copy.acceleration = acceleration
	copy.brake_deceleration = brake_deceleration
	copy.maneuverability = maneuverability
	copy.drift_damping = drift_damping
	copy.mass = mass
	copy.upgrade_slot_count = upgrade_slot_count
	return copy
