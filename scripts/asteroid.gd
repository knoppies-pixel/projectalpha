class_name CubeAsteroid
extends AnimatableBody3D

## Placeholder cube that drifts and tumbles. Collision is physical only; nothing is destroyed.

var drift_velocity: Vector3 = Vector3.ZERO
var tumble_axis: Vector3 = Vector3.UP
var tumble_speed: float = 0.0


func setup(spawn: AsteroidSpawn, mesh_instance: MeshInstance3D, collision_shape: CollisionShape3D) -> void:
	# Script-driven motion in _physics_process; sync_to_physics would drop one of the two writes.
	sync_to_physics = false
	global_position = spawn.position
	drift_velocity = spawn.drift_velocity
	tumble_axis = spawn.tumble_axis.normalized() if spawn.tumble_axis.length_squared() > 0.0001 else Vector3.UP
	tumble_speed = spawn.tumble_speed

	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3.ONE * spawn.size
	mesh_instance.mesh = box_mesh

	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3.ONE * spawn.size
	collision_shape.shape = box_shape


func _physics_process(delta: float) -> void:
	var next_transform := global_transform
	next_transform.origin += drift_velocity * delta
	if tumble_speed != 0.0:
		next_transform.basis = next_transform.basis.rotated(tumble_axis, tumble_speed * delta)
	global_transform = next_transform
