class_name ShipClassSpec
extends Resource

## One hull class: the stats upgrades can change, plus how the hull handles.

@export_group("Identity")
@export var display_name: String = "Ship"

@export_group("Speed")
@export_range(1.0, 400.0, 0.5, "or_greater") var max_speed: float = 80.0
@export_range(1.0, 600.0, 0.5, "or_greater") var boost_speed: float = 140.0

@export_group("Acceleration")
## Engine force. Actual acceleration is this divided by the square root of mass.
@export_range(0.1, 200.0, 0.1, "or_greater") var acceleration: float = 40.0
## Brake force, divided by the square root of mass like acceleration.
@export_range(0.1, 200.0, 0.1, "or_greater") var brake_deceleration: float = 50.0

@export_group("Handling")
## Scales the turn and roll rates in flight_feel.
@export_range(0.05, 8.0, 0.01, "or_greater") var maneuverability: float = 1.0
## Pulls the direction of travel round to the nose. Low values drift wide through turns.
@export_range(0.0, 20.0, 0.01, "or_greater") var drift_damping: float = 4.0
## Heavier hulls accelerate, brake and stop drifting more slowly.
@export_range(0.1, 80.0, 0.1, "or_greater") var mass: float = 8.0
@export var flight_feel: FlightFeel

@export_group("Upgrades")
@export_range(0, 12, 1) var upgrade_slot_count: int = 3
