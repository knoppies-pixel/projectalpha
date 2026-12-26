extends Node3D

## Starter space scene root. Swap the ship loadout on the Ship node and the field config here.

@export var ship: ShipController
@export var asteroid_field: AsteroidField
@export var asteroid_config: AsteroidFieldConfig


func _ready() -> void:
	if asteroid_field and asteroid_config:
		var origin := ship.global_position if ship else Vector3.ZERO
		asteroid_field.spawn_field(asteroid_config, origin)
