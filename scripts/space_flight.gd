extends Node3D

## Starter space scene root. Swap loadout or field config here in the Inspector.

@export var ship: ShipController
@export var asteroid_field: AsteroidField
@export var loadout: ShipLoadout
@export var asteroid_config: AsteroidFieldConfig


func _ready() -> void:
	if ship and loadout:
		ship.apply_loadout(loadout)
	if asteroid_field and asteroid_config:
		var origin := ship.global_position if ship else Vector3.ZERO
		asteroid_field.spawn_field(asteroid_config, origin)
