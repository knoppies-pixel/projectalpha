class_name FlightFeel
extends Resource

## How one hull class handles: the character of its controls, not its shop-visible stats.
## Upgrades never change these values. They change ShipClassSpec stats, which scale them.

@export_group("Turning")
## Top pitch/yaw speed at maneuverability 1.0. The class maneuverability stat scales it.
@export_range(5.0, 360.0, 1.0, "or_greater") var turn_rate_degrees: float = 70.0
## Top roll speed at maneuverability 1.0.
@export_range(5.0, 360.0, 1.0, "or_greater") var roll_rate_degrees: float = 110.0
## How eagerly the nose chases the mouse. High snaps into a turn; low heaves in and out of it.
@export_range(1.0, 30.0, 0.1) var turn_response: float = 10.0
## How quickly roll starts and stops.
@export_range(0.5, 30.0, 0.1) var roll_response: float = 6.0
## Longest the ship keeps turning at full rate after the mouse stops.
## Below 2 / turn_response the ship can no longer reach its full turn rate.
@export_range(0.05, 2.0, 0.01) var steer_lead_seconds: float = 0.4

@export_group("Thrust")
## How quickly the engine spools up and down. Low values make boost build instead of kick.
@export_range(0.5, 30.0, 0.1) var engine_response: float = 6.0
## Extra acceleration while boosting.
@export_range(1.0, 5.0, 0.01) var boost_acceleration_multiplier: float = 1.8
## Reverse top speed as a fraction of max speed.
@export_range(0.05, 1.0, 0.01) var reverse_speed_factor: float = 0.4
## Share of drift damping applied to forward speed when coasting. 0 glides forever.
@export_range(0.0, 1.0, 0.01) var coast_damping_factor: float = 0.1

@export_group("Impact")
## Speed kept after bouncing off something. Low values land as a heavy thud.
@export_range(0.0, 1.0, 0.01) var bounce_restitution: float = 0.45

@export_group("Cockpit View")
## Extra field of view at full boost speed.
@export_range(0.0, 40.0, 0.5) var boost_fov_degrees: float = 9.0
## How far the cockpit frame trails behind a turn, in seconds of turn speed.
@export_range(0.0, 0.3, 0.005) var cockpit_lag_seconds: float = 0.03
## How far the cockpit frame shifts at full cruise thrust, in metres.
@export_range(0.0, 0.2, 0.005) var cockpit_thrust_shift: float = 0.02
