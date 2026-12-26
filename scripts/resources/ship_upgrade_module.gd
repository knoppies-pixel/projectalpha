class_name ShipUpgradeModule
extends Resource

## One installable module. Additive modifiers apply first, then multiplicative ones.

@export_group("Identity")
@export var display_name: String = "Upgrade"
@export_range(1, 5, 1) var tier: int = 1

@export_group("Additive Modifiers")
@export var max_speed_add: float = 0.0
@export var boost_speed_add: float = 0.0
@export var acceleration_add: float = 0.0
@export var brake_deceleration_add: float = 0.0
@export var maneuverability_add: float = 0.0
@export var drift_damping_add: float = 0.0
@export var mass_add: float = 0.0

@export_group("Multiplicative Modifiers")
@export_range(0.1, 4.0, 0.01, "or_greater") var max_speed_mul: float = 1.0
@export_range(0.1, 4.0, 0.01, "or_greater") var boost_speed_mul: float = 1.0
@export_range(0.1, 4.0, 0.01, "or_greater") var acceleration_mul: float = 1.0
@export_range(0.1, 4.0, 0.01, "or_greater") var brake_deceleration_mul: float = 1.0
@export_range(0.1, 4.0, 0.01, "or_greater") var maneuverability_mul: float = 1.0
@export_range(0.1, 4.0, 0.01, "or_greater") var drift_damping_mul: float = 1.0
@export_range(0.1, 4.0, 0.01, "or_greater") var mass_mul: float = 1.0
