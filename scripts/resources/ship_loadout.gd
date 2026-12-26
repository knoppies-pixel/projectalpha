class_name ShipLoadout
extends Resource

## What the pilot flies: a hull class, its installed modules, and personal mouse sensitivity.

@export_group("Craft")
@export var ship_class: ShipClassSpec
@export var upgrades: Array[ShipUpgradeModule] = []

@export_group("Controls")
## Radians of steering per pixel of mouse travel. How fast the ship answers is up to its class.
@export_range(0.00005, 0.01, 0.00005, "or_greater") var mouse_sensitivity: float = 0.0008


func craft_name() -> String:
	if ship_class == null:
		return "No Loadout"
	var equipped_count := ShipStatsCalculator.equipped_modules(self).size()
	if equipped_count == 0:
		return ship_class.display_name
	return "%s +%d" % [ship_class.display_name, equipped_count]
