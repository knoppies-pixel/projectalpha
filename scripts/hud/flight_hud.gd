class_name FlightHud
extends CanvasLayer

## Hands the ship to every HudPanel child. A new readout is a new panel; nothing here changes.

@export var ship: ShipController


func _ready() -> void:
	for child in get_children():
		if child is HudPanel:
			child.bind_ship(ship)
