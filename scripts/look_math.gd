class_name LookMath
extends RefCounted

## Mouse look helpers. Pixel deltas are already frame-rate independent.

static func mouse_yaw_pitch(mouse_delta: Vector2, sensitivity: float, maneuverability: float = 1.0) -> Vector2:
	# Pixel deltas stay independent of frame time. Maneuverability scales class handling
	# without putting mouse gain back on a per-frame multiplier.
	var sens := maxf(sensitivity, 0.0) * maxf(maneuverability, 0.0)
	# Mouse right yaws right; mouse down pitches down.
	return Vector2(-mouse_delta.x * sens, -mouse_delta.y * sens)


static func world_pitch_radians(basis: Basis) -> float:
	var forward := -basis.z
	if forward.length_squared() < 0.000001:
		return 0.0
	return asin(clampf(forward.normalized().y, -1.0, 1.0))


static func apply_look_with_pitch_limit(
	basis: Basis,
	yaw: float,
	pitch: float,
	roll: float,
	limit_degrees: float
) -> Basis:
	var limit := deg_to_rad(clampf(limit_degrees, 1.0, 89.0))
	var current_pitch := world_pitch_radians(basis)
	var candidate := apply_local_look(basis, yaw, pitch, roll)
	var candidate_pitch := world_pitch_radians(candidate)
	if absf(candidate_pitch) <= limit:
		return candidate
	if absf(candidate_pitch) <= absf(current_pitch):
		return candidate

	# Keep as much of the pitch step as the limit allows so a fast flick stops at the cap.
	var low := 0.0
	var high := pitch
	for _i in 10:
		var mid := (low + high) * 0.5
		var trial := apply_local_look(basis, yaw, mid, roll)
		if absf(world_pitch_radians(trial)) <= limit:
			low = mid
		else:
			high = mid
	return apply_local_look(basis, yaw, low, roll)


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
