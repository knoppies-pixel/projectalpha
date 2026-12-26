class_name PilotInput
extends Node

## Reads the keyboard and mouse into PilotControls. Owns mouse capture; Esc toggles it.

var _steer_pixels: Vector2 = Vector2.ZERO


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_steer_pixels += event.relative
	elif event.is_action_pressed("ui_cancel"):
		var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if captured else Input.MOUSE_MODE_CAPTURED


## Returns the current controls and clears the mouse travel, so call it once per physics tick.
func take_controls() -> PilotControls:
	var controls := PilotControls.new()
	controls.steer_pixels = _steer_pixels
	_steer_pixels = Vector2.ZERO
	controls.throttle = Input.get_axis("throttle_reverse", "throttle_forward")
	controls.roll = Input.get_axis("roll_left", "roll_right")
	controls.braking = Input.is_action_pressed("brake")
	controls.boosting = Input.is_action_pressed("boost")
	return controls
