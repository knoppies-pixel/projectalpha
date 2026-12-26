class_name AsteroidSpawn
extends RefCounted

## One deterministic asteroid placement produced from an AsteroidFieldConfig.

var position: Vector3 = Vector3.ZERO
var size: float = 1.0
var drift_velocity: Vector3 = Vector3.ZERO
var tumble_axis: Vector3 = Vector3.UP
var tumble_speed: float = 0.0


func bounding_radius() -> float:
	# Half the space diagonal of a size-wide cube, so any body built inside that cube fits.
	return size * 0.5 * sqrt(3.0)
