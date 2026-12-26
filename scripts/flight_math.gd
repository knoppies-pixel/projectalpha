class_name FlightMath
extends RefCounted

## Arcade velocity step used by the ship and by headless flight tests.

const IDLE_THROTTLE_EPSILON := 0.001


static func step_velocity(
	velocity: Vector3,
	ship_basis: Basis,
	throttle: float,
	braking: bool,
	boosting: bool,
	stats: EffectiveFlightStats,
	reverse_speed_factor: float,
	boost_acceleration_multiplier: float,
	delta: float
) -> Vector3:
	if stats == null or delta <= 0.0:
		return velocity

	var forward := -ship_basis.z
	if forward.length_squared() < 0.000001:
		forward = Vector3.FORWARD
	else:
		forward = forward.normalized()

	var inertia := sqrt(maxf(stats.mass, ShipStatsCalculator.MIN_MASS))
	var throttle_clamped := clampf(throttle, -1.0, 1.0)
	var thrusting := absf(throttle_clamped) > IDLE_THROTTLE_EPSILON
	var next := velocity

	if braking:
		next = _brake(next, stats.brake_deceleration / inertia, delta)
	elif thrusting:
		next = _thrust(
			next,
			forward,
			throttle_clamped,
			boosting,
			stats,
			reverse_speed_factor,
			boost_acceleration_multiplier,
			inertia,
			delta
		)

	# Coasting uses full damping; thrusting only kills sideways slip so cruise can reach the cap.
	var damping := stats.drift_damping / inertia
	if thrusting and not braking:
		next = _damp_lateral(next, forward, damping, delta)
	else:
		next = _apply_drift_damping(next, forward, damping, delta)
	# Reverse top speed is enforced by the thrust target, not a hard clamp, so
	# holding reverse while cruising decelerates instead of snapping to the reverse cap.
	return _clamp_speed(next, _speed_cap(throttle_clamped, boosting, stats))


static func _thrust(
	velocity: Vector3,
	forward: Vector3,
	throttle: float,
	boosting: bool,
	stats: EffectiveFlightStats,
	reverse_speed_factor: float,
	boost_acceleration_multiplier: float,
	inertia: float,
	delta: float
) -> Vector3:
	var cap := stats.max_speed
	if throttle > 0.0 and boosting:
		cap = stats.boost_speed
	elif throttle < 0.0:
		cap = stats.max_speed * clampf(reverse_speed_factor, 0.0, 1.0)

	var desired := forward * cap * throttle
	var accel := stats.acceleration / inertia
	if throttle > 0.0 and boosting:
		accel *= maxf(boost_acceleration_multiplier, 1.0)
	return velocity.move_toward(desired, accel * delta)


static func _brake(velocity: Vector3, brake_accel: float, delta: float) -> Vector3:
	return velocity.move_toward(Vector3.ZERO, brake_accel * delta)


static func _apply_drift_damping(
	velocity: Vector3,
	forward: Vector3,
	damping: float,
	delta: float
) -> Vector3:
	if damping <= 0.0:
		return velocity

	# Lateral slip dies faster than forward coast so the ship still feels like it is in space.
	var forward_speed := velocity.dot(forward)
	var aligned := forward * forward_speed
	var lateral := velocity - aligned
	var keep_forward := exp(-damping * 0.35 * delta)
	var keep_lateral := exp(-damping * delta)
	return aligned * keep_forward + lateral * keep_lateral


static func _damp_lateral(velocity: Vector3, forward: Vector3, damping: float, delta: float) -> Vector3:
	if damping <= 0.0:
		return velocity
	var aligned := forward * velocity.dot(forward)
	var lateral := velocity - aligned
	return aligned + lateral * exp(-damping * delta)


static func _speed_cap(
	throttle: float,
	boosting: bool,
	stats: EffectiveFlightStats
) -> float:
	if boosting and throttle > IDLE_THROTTLE_EPSILON:
		return stats.boost_speed
	return stats.max_speed


static func _clamp_speed(velocity: Vector3, cap: float) -> Vector3:
	var speed := velocity.length()
	if speed <= cap or speed <= 0.000001:
		return velocity
	return velocity * (cap / speed)
