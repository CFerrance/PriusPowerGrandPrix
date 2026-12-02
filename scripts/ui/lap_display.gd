class_name LapDisplay extends Control

@export var lap_text: Label
@export var race_timer_text: Label
@export var lap_timer_text: Label

var race_manager: RaceManager
var player_lap_tracker: LapTracker
var lap_count: int


func bind_dependencies(race_manager_: RaceManager, player_lap_tracker_: LapTracker) -> void:
	race_manager = race_manager_
	player_lap_tracker = player_lap_tracker_
	
	player_lap_tracker.lap_completed.connect(_on_lap_completed)


func setup(laps: int) -> void:
	lap_count = laps
	lap_text.text = str(1) + "/" + str(lap_count)


func _process(_delta: float) -> void:
	race_timer_text.text = Utils.sec_to_time_string(race_manager.get_race_time_elapsed())
	lap_timer_text.text = Utils.sec_to_time_string(player_lap_tracker.get_lap_time_sec())


func _on_lap_completed(laps: int) -> void:
	lap_text.text = str(laps + 1) + "/" + str(lap_count)
