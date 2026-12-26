class_name AsteroidFieldConfig
extends Resource

## Tunables for the placeholder cube field. The same seed must rebuild the same layout.

@export_group("Population")
@export_range(0, 400, 1, "or_greater") var count: int = 48
@export_range(10.0, 4000.0, 1.0, "or_greater") var spawn_radius: float = 1200.0
## Asteroids keep their full cube volume outside this radius around the ship start.
@export_range(0.0, 400.0, 0.5, "or_greater") var ship_safe_zone: float = 55.0
## Empty gap kept between asteroid cube surfaces so the field stays navigable.
@export_range(0.0, 200.0, 0.5, "or_greater") var min_spacing: float = 32.0

@export_group("Cubes")
@export_range(0.5, 80.0, 0.1, "or_greater") var min_cube_size: float = 4.0
@export_range(0.5, 120.0, 0.1, "or_greater") var max_cube_size: float = 18.0

@export_group("Motion")
@export_range(0.0, 40.0, 0.05, "or_greater") var min_drift_speed: float = 1.0
@export_range(0.0, 60.0, 0.05, "or_greater") var max_drift_speed: float = 7.5
@export_range(0.0, 8.0, 0.01, "or_greater") var min_tumble_speed: float = 0.15
@export_range(0.0, 12.0, 0.01, "or_greater") var max_tumble_speed: float = 1.4

@export_group("Random")
@export var rng_seed: int = 1337
