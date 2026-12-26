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


func _ready() -> void:
	# Space flight has no floor; grounded mode would treat asteroid tops as walkable surfaces.
	motion_mode = MOTION_MODE_FLOATING
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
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
	if camera:
		return camera.global_transform.basis
	return global_transform.basis


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_mouse_delta += event.relative
	elif event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	_apply_look(delta)
	_apply_flight(delta)
	var incoming_velocity := velocity
	move_and_slide()
	_resolve_asteroid_bumps(incoming_velocity)
	_refresh_hud()


func _apply_look(delta: float) -> void:
	if loadout == null:
		return

	var maneuver := stats.maneuverability
	var yaw := -_mouse_delta.x * loadout.mouse_sensitivity * maneuver
	var pitch := -_mouse_delta.y * loadout.mouse_sensitivity * maneuver
	_mouse_delta = Vector2.ZERO

	rotate_object_local(Vector3.UP, yaw)
	if camera:
		camera.rotate_x(pitch)
		var pitch_limit := deg_to_rad(loadout.pitch_limit_degrees)
		camera.rotation.x = clampf(camera.rotation.x, -pitch_limit, pitch_limit)
		camera.rotation.y = 0.0
		camera.rotation.z = 0.0

	var roll_input := Input.get_axis("roll_left", "roll_right")
	# Positive roll_right around local -Z banks right from the pilot looking along -Z.
	rotate_object_local(Vector3(0.0, 0.0, -1.0), roll_input * loadout.roll_rate * maneuver * delta)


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
	# Combine approaching normals so multi-contact hits rebound away from every surface.
	var combined_normal := Vector3.ZERO
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var normal := collision.get_normal()
		if incoming_velocity.dot(normal) < 0.0:
			combined_normal += normal
	if combined_normal.length_squared() > 0.0001:
		velocity = incoming_velocity.bounce(combined_normal.normalized()) * 0.55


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
