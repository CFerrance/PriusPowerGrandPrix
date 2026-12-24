class_name TrackManager extends Node

#exports
@export_category("Track Path")
@export var track_processor: TrackProcessor
@export var waypoints: Node

@export_category("Other")
@export var standings_manager: StandingsManager
@export var pit_manager: PitManager
@export var pan_handler: PanHandler


func _ready() -> void:
	if track_processor == null:
		push_warning("NO TRACK PROCESSOR")
		return
	track_processor.build_waypoints(waypoints)
	await track_processor.build_completed


func setup(race_manager: RaceManager, race_ui: RaceUI, laps: int, mirror: bool,
		player_team: String, player_palette: CarPalette, bot_teams: Array[Team]) -> void:
	pan_handler.bind_dependencies(race_ui)
	
	standings_manager.bind_dependencies(race_manager)
	standings_manager.setup(laps, mirror)
	
	pit_manager.bind_dependencies(race_ui.qte_display)
	pit_manager.setup(mirror, player_team, player_palette, bot_teams)


func get_first_waypoint() -> Waypoint:
	if track_processor == null:
		push_warning("NO TRACK PROCESSOR")
		return
	return track_processor.get_first_waypoint()


func assign_starts(cars: Dictionary[String, CarController], start_order: Array[String] ) -> void:
	standings_manager.assign_starts(cars, start_order)


func flyby() -> void:
	pan_handler.handle_flyby()
	await pan_handler.flyby_finished


func get_standings_manager() -> StandingsManager:
	return standings_manager
