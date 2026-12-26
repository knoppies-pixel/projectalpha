class_name ShipClassSpec
extends Resource

## Archetype flight numbers for one ship class. Loadouts and upgrades start from these values.

@export_group("Identity")
@export var display_name: String = "Ship"

@export_group("Speed")
@export_range(1.0, 400.0, 0.5, "or_greater") var max_speed: float = 80.0
@export_range(1.0, 600.0, 0.5, "or_greater") var boost_speed: float = 140.0

@export_group("Acceleration")
@export_range(0.1, 200.0, 0.1, "or_greater") var acceleration: float = 40.0
@export_range(0.1, 200.0, 0.1, "or_greater") var brake_deceleration: float = 50.0

@export_group("Handling")
## Scales pitch, yaw, and roll so a fighter can turn harder than a hauler.
@export_range(0.05, 8.0, 0.01, "or_greater") var maneuverability: float = 1.0
## Pulls leftover velocity down when the pilot is not thrusting.
@export_range(0.0, 12.0, 0.01, "or_greater") var drift_damping: float = 1.5
## Higher mass slows acceleration, braking, and damping so heavy hulls feel sluggish.
@export_range(0.1, 80.0, 0.1, "or_greater") var mass: float = 8.0

@export_group("Upgrades")
@export_range(0, 12, 1) var upgrade_slot_count: int = 3
