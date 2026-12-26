class_name TestFlightMath
extends RefCounted

## Velocity, boost cap, braking, reverse, and drift damping.


static func run(t: TestAssert) -> void:
	var stats := EffectiveFlightStats.new()
	stats.max_speed = 80.0
	stats.boost_speed = 140.0
	stats.acceleration = 40.0
	stats.brake_deceleration = 50.0
	stats.maneuverability = 1.0
	stats.drift_damping = 1.6
	stats.mass = 5.0

	var basis := Basis.IDENTITY
	var dt := 1.0 / 60.0
	var reverse_factor := 0.45
	var boost_mul := 1.35

	var velocity := Vector3.ZERO
	for _i in 30:
		velocity = FlightMath.step_velocity(velocity, basis, 1.0, false, false, stats, reverse_factor, boost_mul, dt)
	t.greater(velocity.length(), 1.0, "forward throttle builds speed from rest")
	t.less(velocity.z, 0.0, "forward flight follows camera -Z")

	for _i in 600:
		velocity = FlightMath.step_velocity(velocity, basis, 1.0, false, false, stats, reverse_factor, boost_mul, dt)
	t.less_eq(velocity.length(), stats.max_speed, "cruise speed stays at or below max speed")
	t.greater(velocity.length(), stats.max_speed * 0.7, "sustained throttle approaches cruise speed")

	var cruise_speed := velocity.length()
	for _i in 240:
		velocity = FlightMath.step_velocity(velocity, basis, 1.0, false, true, stats, reverse_factor, boost_mul, dt)
	t.greater(velocity.length(), cruise_speed, "boost raises speed above cruise")
	t.less_eq(velocity.length(), stats.boost_speed, "boost speed stays at or below boost cap")

	var released := FlightMath.step_velocity(velocity, basis, 1.0, false, false, stats, reverse_factor, boost_mul, dt)
	t.greater(released.length(), stats.max_speed + 1.0, "releasing boost eases down instead of instant cruise clamp")

	var boosted_speed := velocity.length()
	for _i in 45:
		velocity = FlightMath.step_velocity(velocity, basis, 0.0, true, false, stats, reverse_factor, boost_mul, dt)
	t.less(velocity.length(), boosted_speed, "brake reduces speed")

	velocity = Vector3.ZERO
	for _i in 90:
		velocity = FlightMath.step_velocity(velocity, basis, -1.0, false, false, stats, reverse_factor, boost_mul, dt)
	t.greater(velocity.z, 0.0, "reverse throttle flies backward along +Z")
	t.less_eq(velocity.length(), stats.max_speed * reverse_factor + 0.05, "reverse speed respects reverse factor")

	velocity = Vector3(0.0, 0.0, -70.0)
	var reverse_step := FlightMath.step_velocity(velocity, basis, -1.0, false, false, stats, reverse_factor, boost_mul, dt)
	t.greater(reverse_step.length(), stats.max_speed * reverse_factor + 5.0, "reverse decelerates from cruise instead of instant clamping")

	velocity = Vector3(0.0, 0.0, -50.0)
	var coast_start := velocity.length()
	for _i in 90:
		velocity = FlightMath.step_velocity(velocity, basis, 0.0, false, false, stats, reverse_factor, boost_mul, dt)
	t.less(velocity.length(), coast_start, "idle drift damping bleeds speed")

	var heavy := stats.duplicate_stats()
	heavy.mass = 20.0
	var light_vel := Vector3.ZERO
	var heavy_vel := Vector3.ZERO
	for _i in 30:
		light_vel = FlightMath.step_velocity(light_vel, basis, 1.0, false, false, stats, reverse_factor, boost_mul, dt)
		heavy_vel = FlightMath.step_velocity(heavy_vel, basis, 1.0, false, false, heavy, reverse_factor, boost_mul, dt)
	t.greater(light_vel.length(), heavy_vel.length(), "heavier mass accelerates more slowly")

	var slippery := stats.duplicate_stats()
	slippery.drift_damping = 0.2
	var grippy := stats.duplicate_stats()
	grippy.drift_damping = 4.0
	var slip_vel := Vector3(0.0, 0.0, -40.0)
	var grip_vel := Vector3(0.0, 0.0, -40.0)
	for _i in 60:
		slip_vel = FlightMath.step_velocity(slip_vel, basis, 0.0, false, false, slippery, reverse_factor, boost_mul, dt)
		grip_vel = FlightMath.step_velocity(grip_vel, basis, 0.0, false, false, grippy, reverse_factor, boost_mul, dt)
	t.greater(slip_vel.length(), grip_vel.length(), "higher drift damping sheds coasting speed faster")
