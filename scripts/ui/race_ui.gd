class_name RaceUI extends Node

@export var track_name_display: TrackNameDisplay
@export var start_lights: StartLights
@export var hud: RaceHud
@export var qte_display: QTE_Display
@export var flyby_skip_prompt: Label


func setup(race_manager: RaceManager, track_data: TrackData, race_type: RaceContext.RaceType,
		standings_manager: StandingsManager, player: PlayerCarController, laps: int) -> void:
	track_name_display.setup(track_data, race_type)
	
	flyby_skip_prompt.hide()
	
	hud.setup(race_manager, race_type, standings_manager, player, laps)
	hud.hide()


func toggle_track_name_display(toggle: bool) -> void:
	if toggle:
		track_name_display.show()
	else:
		track_name_display.hide()


func handle_start_lights() -> void:
	start_lights.show()
	await start_lights.handle_start_lights()
	start_lights.hide()


func toggle_hud(toggle: bool) -> void:
	if toggle:
		hud.show()
	else:
		hud.hide()


func show_skip_prompt() -> void:
	flyby_skip_prompt.self_modulate.a = 0.0
	flyby_skip_prompt.show()
	var alpha_tween: Tween = create_tween()
	alpha_tween.tween_property(flyby_skip_prompt, "self_modulate:a", 1.0, 0.2)


func hide_skip_prompt() -> void:
	flyby_skip_prompt.hide()
