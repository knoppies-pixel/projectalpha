class_name FlightHud
extends CanvasLayer

## Minimal speed/boost readout. Labels are wired in the starter scene.

@export var speed_label: Label
@export var boost_label: Label
@export var craft_label: Label


func set_readout(speed: float, boosting: bool, stats: EffectiveFlightStats, craft_name: String) -> void:
	if speed_label:
		var cap := stats.boost_speed if boosting else stats.max_speed
		speed_label.text = "SPD %03d / %03d" % [int(round(speed)), int(round(cap))]
	if boost_label:
		boost_label.text = "BOOST ON" if boosting else "BOOST OFF"
	if craft_label:
		craft_label.text = craft_name
