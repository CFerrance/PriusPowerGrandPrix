class_name TutorialUI extends Node

@export var hud: Control
@export var speedometer: HudSpeedometer


func setup(player_controller: PlayerCarController) -> void:
	speedometer.bind_dependencies(player_controller)


func _process(_delta: float) -> void:
	if speedometer:
		speedometer.set_speed_text()


func toggle_hud(toggle: bool) -> void:
	if toggle:
		hud.show()
	else:
		hud.hide()
