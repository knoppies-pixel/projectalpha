class_name TestSpaceFlightScene
extends RefCounted

## Runs the real scene: wiring, HUD updates, asteroid motion, and flying into a rock.

const DT := 1.0 / 60.0


static func run(t: TestAssert, tree: SceneTree) -> void:
	var scene := (load("res://scenes/space_flight.tscn") as PackedScene).instantiate()
	tree.root.add_child(scene)
	await tree.physics_frame
	await tree.process_frame

	var ship: ShipController = scene.ship
	var field: AsteroidField = scene.asteroid_field
	t.is_true(ship != null and ship.pilot != null, "ship and pilot input are wired")
	t.is_true(field != null and field.config != null, "asteroid field and its config are wired")
	if ship == null or ship.pilot == null or field == null or field.config == null:
		return

	_test_view_and_hud(t, scene, ship)
	await _test_asteroids(t, tree, field)
	_test_flying(t, ship)
	await _test_impact(t, tree, ship, field)
	_test_missing_loadout(t, ship)

	scene.queue_free()
	await tree.process_frame


static func _test_view_and_hud(t: TestAssert, scene: Node, ship: ShipController) -> void:
	var view := ship.get_node("ShipView") as ShipView
	t.is_true(view.ship == ship and view.cockpit != null, "cockpit view is wired to the ship")
	t.is_true((scene.get_node("SpaceDust") as SpaceDust).ship == ship, "space dust is wired to the ship")

	var hud := scene.get_node("FlightHud") as FlightHud
	var panels := 0
	for child in hud.get_children():
		if child is HudPanel:
			panels += 1
			t.is_true(child.ship == ship, "%s is bound to the ship" % child.name)
	t.eq(panels, 2, "the HUD has a reticle and a speed panel")

	var speed_panel := hud.get_node("SpeedPanel") as SpeedPanel
	var upgraded := (load("res://data/hauler_loadout.tres") as ShipLoadout).duplicate() as ShipLoadout
	upgraded.upgrades = [load("res://data/pulse_drive.tres") as ShipUpgradeModule]
	var original := ship.loadout
	ship.apply_loadout(upgraded)
	t.eq(speed_panel.craft_label.text, "HAULER +1", "swapping the loadout updates the HUD craft name")
	t.almost_eq(speed_panel.speed_bar.max_value, ship.stats.boost_speed, "the speed gauge rescales to the new craft", 0.01)
	t.is_true(ship.feel == upgraded.ship_class.flight_feel, "swapping the loadout swaps how the ship handles")
	ship.apply_loadout(original)
	ship.velocity = Vector3.FORWARD * 42.0
	speed_panel._process(DT)
	t.eq(speed_panel.speed_label.text, "042", "the speed readout follows the ship")
	ship.velocity = Vector3.ZERO


static func _test_asteroids(t: TestAssert, tree: SceneTree, field: AsteroidField) -> void:
	t.eq(field.get_child_count(), field.config.count, "every placed asteroid is spawned")
	var asteroid := field.get_child(0) as CubeAsteroid
	t.is_true(asteroid != null, "the starter field spawns cube asteroids")
	var size := field.last_spawns[0].size
	t.almost_eq((asteroid.mesh_instance.mesh as BoxMesh).size.x, size, "cube mesh matches its placed size")
	t.almost_eq((asteroid.collision_shape.shape as BoxShape3D).size.x, size, "cube collision matches its mesh")
	t.is_true(asteroid.mesh_instance.material_override != null, "cube uses the rock material resource")

	var start := asteroid.global_transform
	for _i in 10:
		await tree.physics_frame
	var moved := asteroid.global_position - start.origin
	t.greater(moved.dot(asteroid.drift_velocity), 0.0, "asteroids drift along their drift velocity")
	t.is_true(not asteroid.global_basis.is_equal_approx(start.basis), "asteroids tumble while they drift")

	# Any Asteroid scene must work here, because this is how Milestone 2 adds voxel rocks.
	var original := field.config
	var bare := PackedScene.new()
	var root := AnimatableBody3D.new()
	root.set_script(load("res://scripts/asteroid.gd"))
	bare.pack(root)
	root.free()
	field.config = original.duplicate() as AsteroidFieldConfig
	field.config.asteroid_scene = bare
	field.config.count = 3
	field.spawn_field(Vector3.ZERO)
	t.eq(field.get_child_count(), 3, "respawning replaces the old field")
	t.is_true(not field.get_child(0) is CubeAsteroid, "the field spawns whatever asteroid scene its config names")
	field.config = original
	field.spawn_field(Vector3.ZERO)


static func _test_flying(t: TestAssert, ship: ShipController) -> void:
	ship.set_physics_process(false)
	var controls := PilotControls.new()
	controls.throttle = 1.0
	controls.boosting = true
	controls.braking = true
	ship.fly(controls, DT)
	t.is_true(not ship.is_boosting, "braking cancels boost")
	controls.braking = false
	ship.fly(controls, DT)
	t.is_true(ship.is_boosting, "boost engages with forward throttle")
	t.less(ship.velocity.z, 0.0, "throttle pushes the ship along its nose")
	controls.throttle = -1.0
	ship.fly(controls, DT)
	t.is_true(not ship.is_boosting, "boost does nothing in reverse")


static func _test_impact(t: TestAssert, tree: SceneTree, ship: ShipController, field: AsteroidField) -> void:
	var asteroid := field.get_child(0) as CubeAsteroid
	asteroid.set_physics_process(false)
	asteroid.global_transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 5000.0, -60.0))
	ship.global_transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 5000.0, 0.0))
	await tree.physics_frame
	await tree.physics_frame
	ship.velocity = Vector3.FORWARD * 60.0
	var bounced := false
	for _i in 120:
		await tree.physics_frame
		ship.fly(PilotControls.new(), DT)
		if ship.velocity.z > 0.0:
			bounced = true
			break
	t.is_true(bounced, "flying into an asteroid bounces the ship back")
	t.less(ship.velocity.length(), 60.0 * ship.feel.bounce_restitution + 0.1, "an impact costs speed")
	t.greater(ship.velocity.length(), 5.0, "an impact is a bounce, not a dead stop")


static func _test_missing_loadout(t: TestAssert, ship: ShipController) -> void:
	ship.velocity = Vector3.ZERO
	ship.apply_loadout(null)
	var controls := PilotControls.new()
	controls.throttle = 1.0
	ship.fly(controls, DT)
	t.almost_eq(ship.velocity.length(), 0.0, "a ship with no loadout stays put without errors")
