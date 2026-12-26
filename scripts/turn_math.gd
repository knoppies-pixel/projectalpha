class_name TurnMath
extends RefCounted

## Turns mouse motion into weighty ship rotation.
##
## The mouse never rotates the ship directly. It moves a heading the ship then chases, limited
## by the class turn rate. Small corrections land exactly where the mouse asked, while a hard
## flick makes a fighter snap round and a hauler heave.


## Turning state carried between physics ticks. Angles are radians in the ship's local axes.
class State:
	extends RefCounted

	## Rotation the pilot has asked for that the ship has not made yet: x = pitch up, y = yaw left.
	var steer_lead: Vector2 = Vector2.ZERO
	## Current turn speed, same axes as steer_lead.
	var turn_velocity: Vector2 = Vector2.ZERO
	## Current roll speed; positive drops the right wing.
	var roll_velocity: float = 0.0


static func max_turn_rate(stats: EffectiveFlightStats, feel: FlightFeel) -> float:
	return deg_to_rad(feel.turn_rate_degrees) * stats.maneuverability


static func max_roll_rate(stats: EffectiveFlightStats, feel: FlightFeel) -> float:
	return deg_to_rad(feel.roll_rate_degrees) * stats.maneuverability


## Advances the state and returns the ship's new basis.
## mouse_pixels is the motion since the last tick, so it must not be scaled by delta.
static func step(
	state: State,
	basis: Basis,
	mouse_pixels: Vector2,
	mouse_sensitivity: float,
	roll_input: float,
	stats: EffectiveFlightStats,
	feel: FlightFeel,
	delta: float
) -> Basis:
	if delta <= 0.0:
		return basis

	var turn_cap := max_turn_rate(stats, feel)
	# Mouse right is a negative yaw and mouse down is a negative pitch in Godot's axes.
	state.steer_lead += Vector2(-mouse_pixels.y, -mouse_pixels.x) * mouse_sensitivity
	# Capping the lead stops one wild flick from queueing seconds of turning.
	state.steer_lead = state.steer_lead.limit_length(turn_cap * feel.steer_lead_seconds)

	# These two gains (R/2 and 2R) make the chase critically damped: as quick as possible
	# for the class response R without swinging past the heading and back.
	var wanted := (state.steer_lead * feel.turn_response * 0.5).limit_length(turn_cap)
	state.turn_velocity = state.turn_velocity.lerp(wanted, 1.0 - exp(-2.0 * feel.turn_response * delta))
	var turn := state.turn_velocity * delta
	state.steer_lead -= turn

	var wanted_roll := clampf(roll_input, -1.0, 1.0) * max_roll_rate(stats, feel)
	state.roll_velocity = lerpf(state.roll_velocity, wanted_roll, 1.0 - exp(-feel.roll_response * delta))

	return rotate_local(basis, turn.x, turn.y, state.roll_velocity * delta)


## Rotates about the ship's own axes, in any orientation. Positive roll drops the right wing.
static func rotate_local(basis: Basis, pitch: float, yaw: float, roll: float) -> Basis:
	# One combined axis avoids the drift that applying the three turns in sequence causes.
	var rotation := Vector3(pitch, yaw, -roll)
	var angle := rotation.length()
	if angle < 0.0000001:
		return basis
	return (basis * Basis(rotation / angle, angle)).orthonormalized()
