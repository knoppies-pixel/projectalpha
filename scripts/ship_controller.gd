class_name ShipController
extends CharacterBody3D

## First-person arcade flight. Numbers come from the equipped loadout, not local constants.

signal loadout_applied(stats: EffectiveFlightStats)

@export var loadout: ShipLoadout
@export var camera: Camera3D
@export var hud: FlightHud

var stats: EffectiveFlightStats = EffectiveFlightStats.new()
var _mouse_delta: Vector2 = Vector2.ZERO
var _boosting: bool = false
var _roll_rate_current: float = 0.0


func _ready() -> void:
	# Space flight has no floor; grounded mode would treat asteroid tops as walkable surfaces.
	motion_mode = MOTION_MODE_FLOATING
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if camera:
		camera.transform = Transform3D.IDENTITY
	apply_loadout(loadout)


func apply_loadout(next_loadout: ShipLoadout) -> void:
	loadout = next_loadout
	stats = ShipStatsCalculator.compute(loadout)
	loadout_applied.emit(stats)
	_refresh_hud()


func current_speed() -> float:
	return velocity.length()


func is_boosting() -> bool:
	return _boosting


func look_basis() -> Basis:
	return global_transform.basis


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_mouse_delta += event.relative
	elif event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	_apply_look(delta)


func _physics_process(delta: float) -> void:
	_apply_flight(delta)
	var incoming_velocity := velocity
	move_and_slide()
	_resolve_asteroid_bumps(incoming_velocity)
	_refresh_hud()


func _apply_look(delta: float) -> void:
	if loadout == null:
		return

	# Maneuverability scales mouse pitch/yaw the same way it scales roll.
	var look := LookMath.mouse_yaw_pitch(_mouse_delta, loadout.mouse_sensitivity * stats.maneuverability)
	_mouse_delta = Vector2.ZERO

	var target_roll := Input.get_axis("roll_left", "roll_right") * loadout.roll_rate * stats.maneuverability
	# Ease roll so tapping Q/E does not snap the horizon.
	_roll_rate_current = move_toward(_roll_rate_current, target_roll, loadout.roll_rate * 8.0 * delta)
	var roll := _roll_rate_current * delta

	global_transform.basis = LookMath.apply_local_look(
		global_transform.basis,
		look.x,
		look.y,
		roll,
		deg_to_rad(loadout.pitch_limit_degrees)
	)
	if camera:
		camera.transform = Transform3D.IDENTITY


func _apply_flight(delta: float) -> void:
	if loadout == null:
		velocity = Vector3.ZERO
		return

	var throttle := Input.get_axis("throttle_reverse", "throttle_forward")
	var braking := Input.is_action_pressed("brake")
	_boosting = Input.is_action_pressed("boost") and throttle > 0.0 and not braking

	velocity = FlightMath.step_velocity(
		velocity,
		look_basis(),
		throttle,
		braking,
		_boosting,
		stats,
		loadout.reverse_speed_factor,
		loadout.boost_acceleration_multiplier,
		delta
	)


func _resolve_asteroid_bumps(incoming_velocity: Vector3) -> void:
	# move_and_slide already strips the inward component, so bounce from the pre-slide velocity.
	# Sequential reflects keep a corner hit from keeping only the last contact normal.
	var bounced := incoming_velocity
	var hit := false
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var normal := collision.get_normal()
		if bounced.dot(normal) < 0.0:
			bounced = bounced.bounce(normal)
			hit = true
	if hit:
		velocity = bounced * 0.55


func _refresh_hud() -> void:
	if hud == null:
		return
	var craft_name := "No Loadout"
	if loadout and loadout.ship_class:
		craft_name = loadout.ship_class.display_name
		var equipped_count := ShipStatsCalculator.equipped_modules(loadout).size()
		if equipped_count > 0:
			craft_name += " +%d" % equipped_count
	hud.set_readout(current_speed(), _boosting, stats, craft_name)
