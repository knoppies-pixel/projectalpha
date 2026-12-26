class_name Asteroid
extends AnimatableBody3D

## Drifting, tumbling rock. Subclasses decide what it is made of by overriding _build_body(),
## so AsteroidField and the motion below never need to know about cubes or voxels.

var drift_velocity: Vector3 = Vector3.ZERO
var tumble_axis: Vector3 = Vector3.UP
var tumble_speed: float = 0.0


## Call after the asteroid is in the tree.
func setup(spawn: AsteroidSpawn) -> void:
	# Motion is script-driven. With sync_to_physics on, reading a transform back lags the write.
	sync_to_physics = false
	global_position = spawn.position
	drift_velocity = spawn.drift_velocity
	tumble_axis = spawn.tumble_axis.normalized() if spawn.tumble_axis.length_squared() > 0.0001 else Vector3.UP
	tumble_speed = spawn.tumble_speed
	_build_body(spawn)
	# Without this, interpolation would draw the first frame sliding out from the field origin.
	reset_physics_interpolation()


## Build the mesh and collision. Everything must fit inside spawn.bounding_radius(),
## because placement uses that radius for spacing and the ship safe zone.
func _build_body(_spawn: AsteroidSpawn) -> void:
	pass


func _physics_process(delta: float) -> void:
	var next_transform := global_transform
	next_transform.origin += drift_velocity * delta
	if tumble_speed != 0.0:
		next_transform.basis = next_transform.basis.rotated(tumble_axis, tumble_speed * delta).orthonormalized()
	global_transform = next_transform
