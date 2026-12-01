class_name TutorialUI extends Node

@export var hud: TutorialHUD


func setup(player: PlayerCarController) -> void:
	hud.setup(player)


func toggle_hud(toggle: bool) -> void:
	if toggle:
		hud.show()
	else:
		hud.hide()
