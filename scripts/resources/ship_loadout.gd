class_name ShipLoadout
extends Resource

## Equipped class, installed modules, and the input-feel tunables that sit beside flight stats.

@export_group("Craft")
@export var ship_class: ShipClassSpec
@export var upgrades: Array[ShipUpgradeModule] = []

@export_group("Control Feel")
@export_range(0.00005, 0.01, 0.00005, "or_greater") var mouse_sensitivity: float = 0.0008
@export_range(10.0, 89.0, 0.5) var pitch_limit_degrees: float = 85.0
@export_range(0.1, 8.0, 0.05, "or_greater") var roll_rate: float = 1.8
## Reverse top speed as a fraction of max speed.
@export_range(0.05, 1.0, 0.01) var reverse_speed_factor: float = 0.45
## Extra acceleration while boosting so the higher cap is reachable quickly.
@export_range(1.0, 3.0, 0.01) var boost_acceleration_multiplier: float = 1.35
