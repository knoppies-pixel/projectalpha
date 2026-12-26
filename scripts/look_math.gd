class_name LookMath
extends RefCounted

## Mouse look helpers. Pixel deltas are already frame-rate independent.

static func mouse_yaw_pitch(mouse_delta: Vector2, sensitivity: float) -> Vector2:
	var sens := maxf(sensitivity, 0.0)
	# Mouse right yaws right; mouse down pitches down.
	return Vector2(-mouse_delta.x * sens, -mouse_delta.y * sens)


static func apply_local_look(basis: Basis, yaw: float, pitch: float, roll: float) -> Basis:
	var next := basis.orthonormalized()
	# Rotate around the ship's current local axes so roll does not leak into world yaw/pitch.
	next = next.rotated(_safe_axis(next.y, Vector3.UP), yaw)
	next = next.rotated(_safe_axis(next.x, Vector3.RIGHT), pitch)
	if absf(roll) > 0.0:
		next = next.rotated(_safe_axis(-next.z, Vector3.FORWARD), roll)
	return next.orthonormalized()


static func _safe_axis(axis: Vector3, fallback: Vector3) -> Vector3:
	if axis.length_squared() < 0.000001:
		return fallback
	return axis.normalized()
