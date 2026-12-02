class_name RaceUI extends Node

@export var track_name_display: TrackNameDisplay
@export var start_lights: StartLights
@export var hud: RaceHud


func setup(race_manager: RaceManager, track_data: TrackData, race_type: RaceContext.RaceType,
		standings_manager: StandingsManager, player: PlayerCarController, laps: int) -> void:
	track_name_display.setup(track_data, race_type)
	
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
