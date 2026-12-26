class_name TestClassHandling
extends RefCounted

## Flies the shipped fighter and hauler data and checks that they feel like different ships.
## Thresholds are ratios, so ordinary balancing will not break them.

const DT := 1.0 / 60.0


## Handling measured by flying the numbers, not by reading them.
class Handling:
	extends RefCounted

	var quarter_turn_seconds: float
	## Time to reach 90% of the ship's own turn rate, so this is responsiveness and not top speed.
	var turn_lag_seconds: float
	## Time for the engine to reach 90% thrust.
	var spool_seconds: float
	var cruise_seconds: float
	var boost_seconds: float
	var brake_seconds: float
	## Sideways speed left one second after a hard turn, as a share of what it started with.
	var drift_left: float


static func run(t: TestAssert) -> void:
	var fighter_loadout := load("res://data/fighter_loadout.tres") as ShipLoadout
	var hauler_loadout := load("res://data/hauler_loadout.tres") as ShipLoadout
	for loadout: ShipLoadout in [fighter_loadout, hauler_loadout]:
		var feel := loadout.ship_class.flight_feel
		t.is_true(feel != null, "%s has a FlightFeel" % loadout.ship_class.display_name)
		t.less(loadout.mouse_sensitivity, 0.0012, "mouse sensitivity stays low enough for playtest")
		t.greater(
			feel.steer_lead_seconds,
			2.0 / feel.turn_response,
			"%s can reach its full turn rate" % loadout.ship_class.display_name
		)

	var fighter := measure(fighter_loadout)
	var hauler := measure(hauler_loadout)
	t.greater(hauler.quarter_turn_seconds, fighter.quarter_turn_seconds * 2.0, "hauler takes far longer to come about")
	t.greater(hauler.turn_lag_seconds, fighter.turn_lag_seconds * 2.0, "hauler heaves into a turn while fighter snaps")
	t.greater(hauler.spool_seconds, fighter.spool_seconds * 2.0, "hauler engines spool up lazily")
	t.greater(hauler.cruise_seconds, fighter.cruise_seconds * 1.5, "hauler builds speed slowly")
	t.greater(hauler.boost_seconds, fighter.boost_seconds * 1.5, "fighter boost kicks while hauler boost builds")
	t.greater(hauler.brake_seconds, fighter.brake_seconds * 1.5, "hauler takes longer to stop")
	t.greater(hauler.drift_left, fighter.drift_left * 3.0, "hauler slides wide while fighter grips")

	var gyro_loadout := fighter_loadout.duplicate() as ShipLoadout
	gyro_loadout.upgrades = [load("res://data/gyro_array.tres") as ShipUpgradeModule]
	t.less(measure(gyro_loadout).quarter_turn_seconds, fighter.quarter_turn_seconds, "gyro array turns the ship faster")


static func measure(loadout: ShipLoadout) -> Handling:
	var stats := ShipStatsCalculator.compute(loadout)
	var feel := loadout.ship_class.flight_feel
	var result := Handling.new()

	var state := TurnMath.State.new()
	var basis := Basis.IDENTITY
	while (-basis.z).angle_to(Vector3.FORWARD) < PI * 0.5 and result.quarter_turn_seconds < 30.0:
		basis = TurnMath.step(state, basis, Vector2(80.0, 0.0), loadout.mouse_sensitivity, 0.0, stats, feel, DT)
		result.quarter_turn_seconds += DT

	state = TurnMath.State.new()
	while state.turn_velocity.length() < TurnMath.max_turn_rate(stats, feel) * 0.9 and result.turn_lag_seconds < 30.0:
		TurnMath.step(state, Basis.IDENTITY, Vector2(400.0, 0.0), loadout.mouse_sensitivity, 0.0, stats, feel, DT)
		result.turn_lag_seconds += DT

	var velocity := Vector3.ZERO
	var engine := 0.0
	while engine < 0.9 and result.spool_seconds < 30.0:
		engine = FlightMath.step_engine(engine, 1.0, false, feel, DT)
		result.spool_seconds += DT
	engine = 0.0
	while velocity.length() < stats.max_speed * 0.98 and result.cruise_seconds < 30.0:
		engine = FlightMath.step_engine(engine, 1.0, false, feel, DT)
		velocity = FlightMath.step_velocity(velocity, Basis.IDENTITY, 1.0, engine, false, false, stats, feel, DT)
		result.cruise_seconds += DT
	while velocity.length() < stats.boost_speed * 0.98 and result.boost_seconds < 30.0:
		engine = FlightMath.step_engine(engine, 1.0, true, feel, DT)
		velocity = FlightMath.step_velocity(velocity, Basis.IDENTITY, 1.0, engine, false, true, stats, feel, DT)
		result.boost_seconds += DT

	velocity = Vector3.FORWARD * stats.max_speed
	while velocity.length() > 0.5 and result.brake_seconds < 30.0:
		velocity = FlightMath.step_velocity(velocity, Basis.IDENTITY, 0.0, 0.0, true, false, stats, feel, DT)
		result.brake_seconds += DT

	velocity = Vector3.RIGHT * stats.max_speed
	for _i in 60:
		velocity = FlightMath.step_velocity(velocity, Basis.IDENTITY, 0.0, 0.0, false, false, stats, feel, DT)
	result.drift_left = absf(velocity.x) / stats.max_speed
	return result
