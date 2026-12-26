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
	# Roll spins around forward and cannot change world elevation, so it stays unscaled.
	if _look_within_pitch_limit(basis, yaw, pitch, limit):
		return apply_local_look(basis, yaw, pitch, roll)

	# Scale yaw and pitch together: local yaw also changes elevation once the ship is
	# rolled or already pitched, and a large pitch can pass the pole then land inverted
	# with the same asin elevation.
	var low := 0.0
	var high := 1.0
	for _i in 12:
		var mid := (low + high) * 0.5
		if _look_within_pitch_limit(basis, yaw * mid, pitch * mid, limit):
			low = mid
		else:
			high = mid
	return apply_local_look(basis, yaw * low, pitch * low, roll)


static func _look_within_pitch_limit(basis: Basis, yaw: float, pitch: float, limit: float) -> bool:
	# Endpoint asin alone is not enough: the nose can travel past vertical and land at a
	# legal elevation while inverted. Sample the yaw/pitch path and reject pole crosses.
	const STEPS := 16
	var start_abs := absf(world_pitch_radians(basis))
	var prev_forward := -basis.z
	if prev_forward.length_squared() > 0.000001:
		prev_forward = prev_forward.normalized()
	var prev_horiz := Vector3(prev_forward.x, 0.0, prev_forward.z)
	for i in range(1, STEPS + 1):
		var s := float(i) / float(STEPS)
		var trial := apply_local_look(basis, yaw * s, pitch * s, 0.0)
		var forward := -trial.z
		if forward.length_squared() < 0.000001:
			continue
		forward = forward.normalized()
		var trial_abs := absf(asin(clampf(forward.y, -1.0, 1.0)))
		# Allow motion that reduces elevation when already outside the cap (recovery).
		if trial_abs > limit and trial_abs > start_abs + 0.000001:
			return false
		var horiz := Vector3(forward.x, 0.0, forward.z)
		# Consecutive horizontal facing reversing near vertical means the path went over the pole.
		# Step-wise checks avoid flagging a large level yaw, which only reverses end-to-end.
		if prev_horiz.length_squared() > 0.00000001 and horiz.length_squared() > 0.00000001:
			if prev_horiz.dot(horiz) < 0.0 and (absf(prev_forward.y) > 0.5 or absf(forward.y) > 0.5):
				return false
		prev_forward = forward
		prev_horiz = horiz
	return true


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
