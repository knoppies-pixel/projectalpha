class_name TestFlightMath
extends RefCounted

## Velocity, boost cap, braking, reverse, drift, engine spool, and bounce.


static func run(t: TestAssert) -> void:
	var stats := EffectiveFlightStats.new()
	stats.max_speed = 80.0
	stats.boost_speed = 140.0
	stats.acceleration = 40.0
	stats.brake_deceleration = 50.0
	stats.maneuverability = 1.0
	stats.drift_damping = 1.6
	stats.mass = 5.0
	var feel := FlightFeel.new()
	feel.coast_damping_factor = 0.35

	var basis := Basis.IDENTITY
	var dt := 1.0 / 60.0
	var reverse_factor := feel.reverse_speed_factor

	var velocity := Vector3.ZERO
	for _i in 30:
		velocity = FlightMath.step_velocity(velocity, basis, 1.0, 1.0, false, false, stats, feel, dt)
	t.greater(velocity.length(), 1.0, "forward throttle builds speed from rest")
	t.less(velocity.z, 0.0, "forward flight follows camera -Z")

	for _i in 600:
		velocity = FlightMath.step_velocity(velocity, basis, 1.0, 1.0, false, false, stats, feel, dt)
	t.less_eq(velocity.length(), stats.max_speed, "cruise speed stays at or below max speed")
	t.greater(velocity.length(), stats.max_speed * 0.7, "sustained throttle approaches cruise speed")

	var cruise_speed := velocity.length()
	for _i in 240:
		velocity = FlightMath.step_velocity(velocity, basis, 1.0, feel.boost_acceleration_multiplier, false, true, stats, feel, dt)
	t.greater(velocity.length(), cruise_speed, "boost raises speed above cruise")
	t.less_eq(velocity.length(), stats.boost_speed, "boost speed stays at or below boost cap")

	var released := FlightMath.step_velocity(velocity, basis, 1.0, 1.0, false, false, stats, feel, dt)
	t.greater(released.length(), stats.max_speed + 1.0, "releasing boost eases down instead of instant cruise clamp")

	var boosted_speed := velocity.length()
	for _i in 45:
		velocity = FlightMath.step_velocity(velocity, basis, 0.0, 0.0, true, false, stats, feel, dt)
	t.less(velocity.length(), boosted_speed, "brake reduces speed")

	velocity = Vector3.ZERO
	for _i in 90:
		velocity = FlightMath.step_velocity(velocity, basis, -1.0, -1.0, false, false, stats, feel, dt)
	t.greater(velocity.z, 0.0, "reverse throttle flies backward along +Z")
	t.less_eq(velocity.length(), stats.max_speed * reverse_factor + 0.05, "reverse speed respects reverse factor")

	velocity = Vector3(0.0, 0.0, -70.0)
	var reverse_step := FlightMath.step_velocity(velocity, basis, -1.0, -1.0, false, false, stats, feel, dt)
	t.greater(reverse_step.length(), stats.max_speed * reverse_factor + 5.0, "reverse decelerates from cruise instead of instant clamping")

	velocity = Vector3(0.0, 0.0, -50.0)
	var coast_start := velocity.length()
	for _i in 90:
		velocity = FlightMath.step_velocity(velocity, basis, 0.0, 0.0, false, false, stats, feel, dt)
	t.less(velocity.length(), coast_start, "idle drift damping bleeds speed")

	var heavy := _copy(stats)
	heavy.mass = 20.0
	var light_vel := Vector3.ZERO
	var heavy_vel := Vector3.ZERO
	for _i in 30:
		light_vel = FlightMath.step_velocity(light_vel, basis, 1.0, 1.0, false, false, stats, feel, dt)
		heavy_vel = FlightMath.step_velocity(heavy_vel, basis, 1.0, 1.0, false, false, heavy, feel, dt)
	t.greater(light_vel.length(), heavy_vel.length(), "heavier mass accelerates more slowly")

	var slippery := _copy(stats)
	slippery.drift_damping = 0.2
	var grippy := _copy(stats)
	grippy.drift_damping = 4.0
	var slip_vel := Vector3(0.0, 0.0, -40.0)
	var grip_vel := Vector3(0.0, 0.0, -40.0)
	for _i in 60:
		slip_vel = FlightMath.step_velocity(slip_vel, basis, 0.0, 0.0, false, false, slippery, feel, dt)
		grip_vel = FlightMath.step_velocity(grip_vel, basis, 0.0, 0.0, false, false, grippy, feel, dt)
	t.greater(slip_vel.length(), grip_vel.length(), "higher drift damping sheds coasting speed faster")

	_test_drift(t, stats, feel)
	_test_engine(t, stats, feel)
	_test_bounce(t)


static func _test_drift(t: TestAssert, stats: EffectiveFlightStats, feel: FlightFeel) -> void:
	var slip := Vector3(30.0, 0.0, -30.0)
	var coasting := FlightMath.step_velocity(slip, Basis.IDENTITY, 0.0, 0.0, false, false, stats, feel, 0.5)
	t.less(absf(coasting.x), absf(coasting.z), "sideways slip fades faster than forward coasting")

	var glide := feel.duplicate() as FlightFeel
	glide.coast_damping_factor = 0.0
	var gliding := FlightMath.step_velocity(Vector3.FORWARD * 30.0, Basis.IDENTITY, 0.0, 0.0, false, false, stats, glide, 0.5)
	t.almost_eq(gliding.length(), 30.0, "zero coast damping glides forever")


static func _test_engine(t: TestAssert, stats: EffectiveFlightStats, feel: FlightFeel) -> void:
	var lazy := feel.duplicate() as FlightFeel
	lazy.engine_response = 1.5
	var eager := feel.duplicate() as FlightFeel
	eager.engine_response = 10.0
	t.greater(
		FlightMath.step_engine(0.0, 1.0, false, eager, 0.1),
		FlightMath.step_engine(0.0, 1.0, false, lazy, 0.1),
		"higher engine response spools up faster"
	)
	var output := 0.0
	for _i in 600:
		output = FlightMath.step_engine(output, 1.0, true, feel, 1.0 / 60.0)
	t.almost_eq(output, feel.boost_acceleration_multiplier, "boost spools up to the boost multiplier")

	var reversing := FlightMath.step_velocity(Vector3.ZERO, Basis.IDENTITY, -1.0, 0.8, false, false, stats, feel, 0.1)
	t.almost_eq(reversing.length(), 0.0, "an engine still spinning forward does not push backward")


static func _test_bounce(t: TestAssert) -> void:
	var head_on := FlightMath.bounce(Vector3(0.0, 0.0, -40.0), [Vector3.BACK], 0.5)
	t.is_true(head_on.is_equal_approx(Vector3(0.0, 0.0, 20.0)), "a head-on hit reverses and loses speed")
	var corner := FlightMath.bounce(Vector3(-10.0, 0.0, -10.0), [Vector3.BACK, Vector3.RIGHT], 1.0)
	t.is_true(corner.is_equal_approx(Vector3(10.0, 0.0, 10.0)), "a corner hit bounces off both faces")
	var leaving := FlightMath.bounce(Vector3(0.0, 0.0, 15.0), [Vector3.BACK], 0.5)
	t.is_true(leaving.is_equal_approx(Vector3(0.0, 0.0, 15.0)), "moving away from a contact keeps full speed")


static func _copy(stats: EffectiveFlightStats) -> EffectiveFlightStats:
	var copy := EffectiveFlightStats.new()
	for stat: StringName in ShipStatsCalculator.STAT_MINIMUMS:
		copy.set(stat, stats.get(stat))
	return copy
