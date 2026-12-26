class_name SpeedPanel
extends HudPanel

## Craft name, speed gauge with a cruise mark, and boost state.

@export var craft_label: Label
@export var speed_label: Label
@export var boost_label: Label
@export var speed_bar: ProgressBar
## Sits on the gauge where cruise ends and boost begins.
@export var cruise_mark: Control

@export_group("Colors")
@export var cruise_color: Color = Color(0.62, 0.86, 1.0)
@export var boost_color: Color = Color(1.0, 0.72, 0.32)
@export var idle_color: Color = Color(0.5, 0.56, 0.66)


func _on_ship_bound() -> void:
	ship.loadout_applied.connect(_show_craft)
	_show_craft()


func _process(_delta: float) -> void:
	if ship == null:
		return
	var speed := ship.velocity.length()
	speed_label.text = "%03d" % roundi(speed)
	speed_bar.value = speed
	speed_bar.modulate = boost_color if speed > ship.stats.max_speed + 0.5 else cruise_color
	boost_label.text = "BOOST ON" if ship.is_boosting else "BOOST OFF"
	boost_label.modulate = boost_color if ship.is_boosting else idle_color


func _show_craft() -> void:
	craft_label.text = ship.loadout.craft_name().to_upper() if ship.loadout else "NO LOADOUT"
	speed_bar.max_value = maxf(ship.stats.boost_speed, 1.0)
	var cruise_ratio := ship.stats.max_speed / speed_bar.max_value
	cruise_mark.anchor_left = cruise_ratio
	cruise_mark.anchor_right = cruise_ratio
