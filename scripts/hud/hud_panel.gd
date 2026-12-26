class_name HudPanel
extends Control

## One self-contained HUD readout. Extend it, override _on_ship_bound(), and add the node
## under FlightHud.

var ship: ShipController


func bind_ship(next_ship: ShipController) -> void:
	ship = next_ship
	_on_ship_bound()


func _on_ship_bound() -> void:
	pass
