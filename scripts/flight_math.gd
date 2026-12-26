class_name FlightMath
extends RefCounted

## Arcade velocity step used by the ship and by headless flight tests.

const IDLE_THROTTLE_EPSILON := 0.001


## Heavy hulls respond more slowly. The square root keeps a loaded hauler flyable.
static func inertia(stats: EffectiveFlightStats) -> float:
	return sqrt(maxf(stats.mass, ShipStatsCalculator.MIN_MASS))


## Eases engine output toward the throttle. 1.0 is full cruise thrust; boost goes above it.
static func step_engine(output: float, throttle: float, boosting: bool, feel: FlightFeel, delta: float) -> float:
	var target := clampf(throttle, -1.0, 1.0)
	if boosting and target > 0.0:
		target *= feel.boost_acceleration_multiplier
	return lerpf(output, target, 1.0 - exp(-feel.engine_response * delta))


static func step_velocity(
	velocity: Vector3,
	ship_basis: Basis,
	throttle: float,
	engine_output: float,
	braking: bool,
	boosting: bool,
	stats: EffectiveFlightStats,
	feel: FlightFeel,
	delta: float
) -> Vector3:
	if delta <= 0.0:
		return velocity

	var forward := -ship_basis.z.normalized()
	var ship_inertia := inertia(stats)
	var brake_step := stats.brake_deceleration / ship_inertia * delta
	var throttle_clamped := clampf(throttle, -1.0, 1.0)
	var thrusting := absf(throttle_clamped) > IDLE_THROTTLE_EPSILON and not braking
	var next := velocity

	if braking:
		next = next.move_toward(Vector3.ZERO, brake_step)
	elif thrusting:
		var desired := forward * throttle_clamped * _speed_cap(throttle_clamped, boosting, stats, feel)
		# Output still spooling down from the opposite direction must not push this way.
		var thrust := maxf(engine_output * signf(throttle_clamped), 0.0)
		next = next.move_toward(desired, stats.acceleration / ship_inertia * thrust * delta)

	# Sideways slip always bleeds off. Forward speed only does when coasting, because damping
	# it under thrust would stop the ship ever reaching its top speed.
	var damping := stats.drift_damping / ship_inertia
	var aligned := forward * next.dot(forward)
	var slip := (next - aligned) * exp(-damping * delta)
	if not thrusting:
		aligned *= exp(-damping * feel.coast_damping_factor * delta)
	next = aligned + slip

	if not boosting and next.length() > stats.max_speed:
		# Ease leftover boost speed back to cruise instead of snapping to the cap.
		next = next.move_toward(next.normalized() * stats.max_speed, brake_step)
	return next.limit_length(stats.boost_speed)


## Reflects velocity off every contact it is moving into, keeping `restitution` of the speed.
## Reflecting in sequence stops a corner hit from only honouring the last contact.
static func bounce(velocity: Vector3, normals: Array[Vector3], restitution: float) -> Vector3:
	var bounced := velocity
	var hit := false
	for normal in normals:
		if bounced.dot(normal) < 0.0:
			bounced = bounced.bounce(normal)
			hit = true
	return bounced * restitution if hit else velocity


static func _speed_cap(throttle: float, boosting: bool, stats: EffectiveFlightStats, feel: FlightFeel) -> float:
	if throttle < 0.0:
		return stats.max_speed * feel.reverse_speed_factor
	return stats.boost_speed if boosting else stats.max_speed
