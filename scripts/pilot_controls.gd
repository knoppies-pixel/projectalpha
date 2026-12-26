class_name PilotControls
extends RefCounted

## One physics tick of pilot intent. The ship only sees this, never the keyboard,
## so tests can fly it with scripted controls.

## Mouse travel since the last tick, in pixels.
var steer_pixels: Vector2 = Vector2.ZERO
var throttle: float = 0.0
## Positive drops the right wing.
var roll: float = 0.0
var braking: bool = false
var boosting: bool = false
