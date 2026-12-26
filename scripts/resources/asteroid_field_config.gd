class_name AsteroidFieldConfig
extends Resource

## Tunables for one asteroid field. The same seed must rebuild the same layout.

@export_group("Asteroid")
## Scene spawned for each rock. Its root must extend Asteroid.
@export var asteroid_scene: PackedScene
## Smallest and largest edge length. The rock always fits inside a cube of this size.
@export_range(0.5, 80.0, 0.1, "or_greater") var min_size: float = 6.0
@export_range(0.5, 120.0, 0.1, "or_greater") var max_size: float = 42.0

@export_group("Population")
@export_range(0, 400, 1, "or_greater") var count: int = 160
@export_range(10.0, 4000.0, 1.0, "or_greater") var spawn_radius: float = 1000.0
## Asteroids keep their full volume outside this radius around the ship start.
@export_range(0.0, 400.0, 0.5, "or_greater") var ship_safe_zone: float = 70.0
## Empty gap wanted between asteroid surfaces. Best effort: a field too dense to honour it
## still spawns every asteroid, using the roomiest spots it can find.
@export_range(0.0, 200.0, 0.5, "or_greater") var min_spacing: float = 32.0

@export_group("Motion")
@export_range(0.0, 40.0, 0.05, "or_greater") var min_drift_speed: float = 0.5
@export_range(0.0, 60.0, 0.05, "or_greater") var max_drift_speed: float = 4.0
@export_range(0.0, 8.0, 0.01, "or_greater") var min_tumble_speed: float = 0.05
@export_range(0.0, 12.0, 0.01, "or_greater") var max_tumble_speed: float = 0.5

@export_group("Random")
@export var rng_seed: int = 1337
