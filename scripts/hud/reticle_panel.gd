class_name ReticlePanel
extends HudPanel

## Crosshair plus two flight cues: a dot for the heading the ship is still turning toward, and
## a ring for the direction it is actually travelling. They make hauler lag and drift readable
## instead of feeling like bad controls.

@export var reticle_color: Color = Color(0.88, 0.94, 1.0, 0.9)
@export var heading_color: Color = Color(1.0, 0.72, 0.32, 0.9)
@export var travel_color: Color = Color(0.45, 0.95, 0.75, 0.8)
@export_range(4.0, 60.0, 1.0) var reticle_radius: float = 12.0
## The travel ring hides below this speed, where direction is just noise.
@export_range(0.0, 50.0, 0.5) var travel_min_speed: float = 4.0


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, 1.5, reticle_color)
	for direction: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		draw_line(center + direction * reticle_radius * 0.5, center + direction * reticle_radius, reticle_color, 1.5, true)
	if ship == null:
		return

	var lead := ship.turn.steer_lead
	var heading := _to_screen(TurnMath.rotate_local(Basis.IDENTITY, lead.x, lead.y, 0.0) * Vector3.FORWARD)
	if heading.distance_to(center) > reticle_radius:
		draw_line(center + center.direction_to(heading) * reticle_radius, heading, Color(heading_color, 0.35), 1.0, true)
		draw_circle(heading, 3.5, heading_color)

	if ship.velocity.length() > travel_min_speed:
		var travel := ship.global_basis.inverse() * ship.velocity
		# Behind the camera there is no on-screen point to mark.
		if travel.z < 0.0:
			draw_arc(_to_screen(travel), 7.0, 0.0, TAU, 24, travel_color, 1.5, true)


## Projects a ship-local direction. The camera is locked to the nose, so its field of view
## is all that is needed.
func _to_screen(direction: Vector3) -> Vector2:
	var camera := get_viewport().get_camera_3d()
	if camera == null or direction.z >= 0.0:
		return size * 0.5
	var pixels_per_unit := size.y * 0.5 / tan(deg_to_rad(camera.fov) * 0.5)
	return size * 0.5 + Vector2(direction.x, -direction.y) / -direction.z * pixels_per_unit
