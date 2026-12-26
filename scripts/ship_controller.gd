class_name ShipController
extends CharacterBody3D

## Flies the equipped loadout from pilot controls. The cockpit, HUD and dust read this node's
## public state; the ship does not know they exist.

signal loadout_applied

@export var loadout: ShipLoadout
@export var pilot: PilotInput

var stats: EffectiveFlightStats = EffectiveFlightStats.new()
var feel: FlightFeel = FlightFeel.new()
var turn: TurnMath.State = TurnMath.State.new()
## 1.0 is full cruise thrust, negative is reverse, and boost goes above 1.0.
var engine_output: float = 0.0
var is_boosting: bool = false


func _ready() -> void:
	# Space flight has no floor; grounded mode would treat asteroid tops as walkable surfaces.
	motion_mode = MOTION_MODE_FLOATING
	apply_loadout(loadout)


func _physics_process(delta: float) -> void:
	fly(pilot.take_controls(), delta)


func apply_loadout(next_loadout: ShipLoadout) -> void:
	loadout = next_loadout
	stats = ShipStatsCalculator.compute(loadout)
	feel = FlightFeel.new()
	if loadout and loadout.ship_class and loadout.ship_class.flight_feel:
		feel = loadout.ship_class.flight_feel
	loadout_applied.emit()


func fly(controls: PilotControls, delta: float) -> void:
	if loadout == null or loadout.ship_class == null:
		return

	global_basis = TurnMath.step(
		turn,
		global_basis,
		controls.steer_pixels,
		loadout.mouse_sensitivity,
		controls.roll,
		stats,
		feel,
		delta
	)

	is_boosting = controls.boosting and controls.throttle > 0.0 and not controls.braking
	var engine_throttle := 0.0 if controls.braking else controls.throttle
	engine_output = FlightMath.step_engine(engine_output, engine_throttle, is_boosting, feel, delta)
	velocity = FlightMath.step_velocity(
		velocity,
		global_basis,
		controls.throttle,
		engine_output,
		controls.braking,
		is_boosting,
		stats,
		feel,
		delta
	)

	# move_and_slide strips the inward speed on contact, so bounce from the speed before it.
	var incoming_velocity := velocity
	move_and_slide()
	var normals: Array[Vector3] = []
	for i in get_slide_collision_count():
		normals.append(get_slide_collision(i).get_normal())
	if not normals.is_empty():
		velocity = FlightMath.bounce(incoming_velocity, normals, feel.bounce_restitution)
