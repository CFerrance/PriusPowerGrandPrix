class_name TutorialHUD extends Control

@export var speedometer: Speedometer


func setup(player: PlayerCarController) -> void:
	speedometer.bind_dependencies(player)
