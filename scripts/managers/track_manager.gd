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


func setup(race_manager: RaceManager, laps: int, mirror: bool) -> void:
	standings_manager.bind_dependencies(race_manager)
	standings_manager.setup(laps, mirror)


func get_first_waypoint() -> Waypoint:
	if track_processor == null:
		push_warning("NO TRACK PROCESSOR")
		return
	return track_processor.get_first_waypoint()


func assign_starts(cars: Array[CarController]) -> void:
	standings_manager.assign_starts(cars)


func flyby() -> void:
	await pan_handler.handle_flyby()


func get_standings_manager() -> StandingsManager:
	return standings_manager
