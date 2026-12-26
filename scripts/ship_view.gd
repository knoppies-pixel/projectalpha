class_name ShipView
extends Camera3D

## Makes the ship's motion readable from the seat: the cockpit frame trails turns and thrust,
## and the view widens at boost speed. The camera itself stays locked to the nose so aim is exact.

@export var ship: ShipController
@export var cockpit: Node3D

@onready var _base_fov: float = fov
@onready var _cockpit_rest: Transform3D = cockpit.transform


func _physics_process(_delta: float) -> void:
	var stats := ship.stats
	var feel := ship.feel

	var over_cruise := 0.0
	if stats.boost_speed > stats.max_speed:
		over_cruise = clampf(inverse_lerp(stats.max_speed, stats.boost_speed, ship.velocity.length()), 0.0, 1.0)
	fov = _base_fov + feel.boost_fov_degrees * smoothstep(0.0, 1.0, over_cruise)

	var trail := Vector3(-ship.turn.turn_velocity.x, -ship.turn.turn_velocity.y, ship.turn.roll_velocity)
	var lag := Basis.from_euler(trail * feel.cockpit_lag_seconds)
	var shift := Vector3.FORWARD * ship.engine_output * feel.cockpit_thrust_shift
	cockpit.transform = Transform3D(lag, shift) * _cockpit_rest
