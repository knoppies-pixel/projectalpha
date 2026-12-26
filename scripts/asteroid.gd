class_name CubeAsteroid
extends AnimatableBody3D

## Placeholder cube that drifts and tumbles. Collision is physical only; nothing is destroyed.

var drift_velocity: Vector3 = Vector3.ZERO
var tumble_axis: Vector3 = Vector3.UP
var tumble_speed: float = 0.0


func setup(spawn: AsteroidSpawn, mesh_instance: MeshInstance3D, collision_shape: CollisionShape3D) -> void:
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
	# One transform write: with sync_to_physics, separate position/rotate updates discard earlier ones.
	var next := global_transform
	next.origin += drift_velocity * delta
	if tumble_speed != 0.0:
		next.basis = Basis(tumble_axis, tumble_speed * delta) * next.basis
	global_transform = next
