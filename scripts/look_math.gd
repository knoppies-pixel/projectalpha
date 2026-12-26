class_name LookMath
extends RefCounted

## Mouse look helpers. Pixel deltas are already frame-rate independent.

static func mouse_yaw_pitch(mouse_delta: Vector2, sensitivity: float) -> Vector2:
	var sens := maxf(sensitivity, 0.0)
	# Mouse right yaws right; mouse down pitches down.
	return Vector2(-mouse_delta.x * sens, -mouse_delta.y * sens)


static func apply_local_look(
	basis: Basis,
	yaw: float,
	pitch: float,
	roll: float,
	pitch_limit_rad: float = deg_to_rad(89.0)
) -> Basis:
	var next := basis.orthonormalized()
	# Rotate around the ship's current local axes so roll does not leak into world yaw/pitch.
	next = next.rotated(_safe_axis(next.y, Vector3.UP), yaw)
	next = next.rotated(_safe_axis(next.x, Vector3.RIGHT), _clamped_pitch_delta(next, pitch, pitch_limit_rad))
	if absf(roll) > 0.0:
		next = next.rotated(_safe_axis(-next.z, Vector3.FORWARD), roll)
	return next.orthonormalized()


## Nose elevation above the world horizon. Godot forward is -Z.
static func elevation(basis: Basis) -> float:
	return asin(clampf((-basis.z).y, -1.0, 1.0))


static func _clamped_pitch_delta(basis: Basis, pitch: float, pitch_limit_rad: float) -> float:
	if absf(pitch) <= 0.0000001:
		return 0.0
	var limit := maxf(pitch_limit_rad, 0.0)
	var elev_before := elevation(basis)
	var axis := _safe_axis(basis.x, Vector3.RIGHT)
	var elev_after := elevation(basis.rotated(axis, pitch))
	if elev_after > limit:
		if elev_before >= limit:
			return 0.0
		var elev_delta := elev_after - elev_before
		if absf(elev_delta) <= 0.0000001:
			return 0.0
		return pitch * ((limit - elev_before) / elev_delta)
	if elev_after < -limit:
		if elev_before <= -limit:
			return 0.0
		var elev_delta := elev_after - elev_before
		if absf(elev_delta) <= 0.0000001:
			return 0.0
		return pitch * ((-limit - elev_before) / elev_delta)
	return pitch


static func _safe_axis(axis: Vector3, fallback: Vector3) -> Vector3:
	if axis.length_squared() < 0.000001:
		return fallback
	return axis.normalized()
