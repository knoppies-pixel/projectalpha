class_name TestTurnMath
extends RefCounted

## Steering signs, turn-rate cap, settling, and unconstrained rotation.

const DT := 1.0 / 60.0
const SENSITIVITY := 0.001


static func run(t: TestAssert) -> void:
	var stats := EffectiveFlightStats.new()
	stats.maneuverability = 1.0
	var feel := FlightFeel.new()

	_test_directions(t, stats, feel)
	_test_settles_on_heading(t, stats, feel)
	_test_turn_cap(t, stats, feel)
	_test_full_loop(t, stats, feel)
	_test_local_axes(t)


static func _test_directions(t: TestAssert, stats: EffectiveFlightStats, feel: FlightFeel) -> void:
	var right := -_steer(Vector2(200.0, 0.0), 0.0, 60, stats, feel).z
	t.greater(right.x, 0.05, "mouse right turns the nose right")
	t.almost_eq(right.y, 0.0, "pure horizontal mouse motion does not pitch")
	var down := -_steer(Vector2(0.0, 200.0), 0.0, 60, stats, feel).z
	t.less(down.y, -0.05, "mouse down lowers the nose")
	t.almost_eq(down.x, 0.0, "pure vertical mouse motion does not yaw")
	var rolled := _steer(Vector2.ZERO, 1.0, 20, stats, feel)
	t.less(rolled.x.y, -0.05, "roll right drops the right wing")
	t.almost_eq((-rolled.z).dot(Vector3.FORWARD), 1.0, "rolling keeps the nose on target")


static func _test_settles_on_heading(t: TestAssert, stats: EffectiveFlightStats, feel: FlightFeel) -> void:
	var state := TurnMath.State.new()
	var basis := Basis.IDENTITY
	var asked := 100.0 * SENSITIVITY
	var turned_furthest := 0.0
	for i in 180:
		var pixels := Vector2(100.0, 0.0) if i == 0 else Vector2.ZERO
		basis = TurnMath.step(state, basis, pixels, SENSITIVITY, 0.0, stats, feel, DT)
		var turned := (-basis.z).angle_to(Vector3.FORWARD)
		if i == 0:
			t.less(turned, asked * 0.25, "a mouse flick does not snap the ship round in one tick")
		turned_furthest = maxf(turned_furthest, turned)
	t.almost_eq((-basis.z).angle_to(Vector3.FORWARD), asked, "the ship ends up exactly where the mouse asked", 0.0005)
	t.less_eq(turned_furthest, asked * 1.02, "the nose does not swing past the heading and back")
	t.almost_eq(state.turn_velocity.length(), 0.0, "turning stops once the heading is reached")


static func _test_turn_cap(t: TestAssert, stats: EffectiveFlightStats, feel: FlightFeel) -> void:
	var state := TurnMath.State.new()
	var basis := Basis.IDENTITY
	var cap := TurnMath.max_turn_rate(stats, feel)
	var fastest := 0.0
	for _i in 60:
		basis = TurnMath.step(state, basis, Vector2(900.0, 900.0), SENSITIVITY, 0.0, stats, feel, DT)
		fastest = maxf(fastest, state.turn_velocity.length())
	t.less_eq(fastest, cap, "wild diagonal mouse motion cannot beat the turn rate")
	t.greater(fastest, cap * 0.95, "a sustained pull reaches the full turn rate")

	var before := basis
	for _i in 180:
		basis = TurnMath.step(state, basis, Vector2.ZERO, SENSITIVITY, 0.0, stats, feel, DT)
	t.less_eq(
		(-basis.z).angle_to(-before.z),
		cap * feel.steer_lead_seconds,
		"after the mouse stops, the ship turns no further than the lead allows"
	)


static func _test_full_loop(t: TestAssert, stats: EffectiveFlightStats, feel: FlightFeel) -> void:
	var state := TurnMath.State.new()
	var basis := Basis.IDENTITY
	var pitched := 0.0
	var went_inverted := false
	for _i in 900:
		var previous := basis
		basis = TurnMath.step(state, basis, Vector2(0.0, -30.0), SENSITIVITY, 0.0, stats, feel, DT)
		pitched += (-basis.z).angle_to(-previous.z)
		went_inverted = went_inverted or basis.y.y < -0.9
	t.greater(pitched, TAU, "holding pitch flies a full loop with no ceiling")
	t.is_true(went_inverted, "the ship can fly upside down")
	t.almost_eq(basis.x.dot(Vector3.RIGHT), 1.0, "a pure loop does not twist the wings")


static func _test_local_axes(t: TestAssert) -> void:
	var banked := Basis.IDENTITY.rotated(Vector3.FORWARD, 0.7)
	var yawed := TurnMath.rotate_local(banked, 0.0, -0.2, 0.0)
	t.greater(yawed.y.dot(banked.y), 0.9999, "yaw turns about the ship's own up axis when banked")
	t.is_true(TurnMath.rotate_local(banked, 0.0, 0.0, 0.0).is_equal_approx(banked), "no input leaves the ship alone")


static func _steer(
	first_pixels: Vector2, roll: float, ticks: int, stats: EffectiveFlightStats, feel: FlightFeel
) -> Basis:
	var state := TurnMath.State.new()
	var basis := Basis.IDENTITY
	for i in ticks:
		basis = TurnMath.step(state, basis, first_pixels if i == 0 else Vector2.ZERO, SENSITIVITY, roll, stats, feel, DT)
	return basis
