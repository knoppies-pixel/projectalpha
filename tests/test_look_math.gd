class_name TestLookMath
extends RefCounted

## Mouse look signs, sensitivity scaling, and local-axis rotation.


static func run(t: TestAssert) -> void:
	var fighter_loadout := load("res://data/fighter_loadout.tres") as ShipLoadout
	var hauler_loadout := load("res://data/hauler_loadout.tres") as ShipLoadout
	t.is_true(fighter_loadout != null, "fighter_loadout.tres loads for sensitivity checks")
	t.is_true(hauler_loadout != null, "hauler_loadout.tres loads for sensitivity checks")
	if fighter_loadout:
		t.less(fighter_loadout.mouse_sensitivity, 0.0012, "fighter mouse sensitivity stays low enough for playtest")
	if hauler_loadout:
		t.less(hauler_loadout.mouse_sensitivity, 0.0012, "hauler mouse sensitivity stays low enough for playtest")

	var look_right := LookMath.mouse_yaw_pitch(Vector2(10.0, 0.0), 0.001)
	t.less(look_right.x, 0.0, "moving the mouse right produces a rightward yaw")
	t.almost_eq(look_right.y, 0.0, "pure horizontal mouse motion does not pitch")

	var look_down := LookMath.mouse_yaw_pitch(Vector2(0.0, 10.0), 0.001)
	t.less(look_down.y, 0.0, "moving the mouse down produces a downward pitch")
	t.almost_eq(look_down.x, 0.0, "pure vertical mouse motion does not yaw")

	var low := LookMath.mouse_yaw_pitch(Vector2(20.0, 0.0), 0.0008)
	var high := LookMath.mouse_yaw_pitch(Vector2(20.0, 0.0), 0.0025)
	t.greater(absf(low.x), 0.0, "lowered sensitivity still turns the ship")
	t.less(absf(low.x), absf(high.x), "lowering mouse sensitivity reduces yaw per pixel")

	var fighter_look := LookMath.mouse_yaw_pitch(Vector2(20.0, 0.0), 0.0008, 1.45)
	var hauler_look := LookMath.mouse_yaw_pitch(Vector2(20.0, 0.0), 0.0007, 0.68)
	t.greater(absf(fighter_look.x), absf(hauler_look.x), "higher maneuverability yaws farther for the same mouse delta")
	t.less(absf(fighter_look.x), absf(high.x), "maneuverability scaling stays below the old high sensitivity")

	var rolled := Basis.IDENTITY.rotated(Vector3.FORWARD, 0.7)
	var yawed := LookMath.apply_local_look(rolled, -0.2, 0.0, 0.0)
	var local_up_before := rolled.y.normalized()
	var yaw_axis := local_up_before
	# A local yaw should keep the ship's up axis unchanged.
	t.greater(yawed.y.normalized().dot(yaw_axis), 0.999, "yaw rotates around the ship local up axis")

	var pitched := LookMath.apply_local_look(Basis.IDENTITY, 0.0, -0.25, 0.0)
	t.greater(pitched.z.y, 0.0, "negative pitch looks downward along local right")

	var over_pitched := Basis.IDENTITY
	for _i in 40:
		over_pitched = LookMath.apply_look_with_pitch_limit(over_pitched, 0.0, 0.2, 0.0, 85.0)
	t.less_eq(LookMath.world_pitch_radians(over_pitched), deg_to_rad(85.0) + 0.001, "pitch limit stops the nose at the loadout limit")
	t.greater(LookMath.world_pitch_radians(over_pitched), deg_to_rad(84.0), "pitch limit still allows looking near the configured limit")
	t.less((-over_pitched.z).z, 0.0, "pitch limit keeps the ship from flipping over the top")

	# Rolled local yaw changes world elevation; the cap must shrink yaw, not only pitch.
	var rolled_level := Basis.IDENTITY.rotated(Vector3.FORWARD, PI * 0.5)
	var yawed_past_limit := LookMath.apply_look_with_pitch_limit(rolled_level, -1.6, 0.0, 0.0, 85.0)
	t.less_eq(absf(LookMath.world_pitch_radians(yawed_past_limit)), deg_to_rad(85.0) + 0.001, "pitch limit clamps elevation when yawing while rolled")

	# A fast pitch flick can land inverted at a legal asin elevation; reject that flip.
	var near_cap := LookMath.apply_look_with_pitch_limit(Basis.IDENTITY, 0.0, deg_to_rad(80.0), 0.0, 85.0)
	var flicked := LookMath.apply_look_with_pitch_limit(near_cap, 0.0, deg_to_rad(30.0), 0.0, 85.0)
	t.less_eq(absf(LookMath.world_pitch_radians(flicked)), deg_to_rad(85.0) + 0.001, "fast pitch flick stops at the pitch cap")
	t.less((-flicked.z).z, 0.0, "fast pitch flick does not invert over the world vertical")
	t.greater(flicked.y.y, 0.0, "fast pitch flick keeps the ship from landing upside down")
