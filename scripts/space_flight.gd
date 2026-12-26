extends Node3D

## Space scene root. Swap the loadout on the Ship node and the field config on AsteroidField.

@export var ship: ShipController
@export var asteroid_field: AsteroidField


func _ready() -> void:
	asteroid_field.spawn_field(ship.global_position)
