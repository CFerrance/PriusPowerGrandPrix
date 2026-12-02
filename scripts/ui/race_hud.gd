class_name RaceHud extends Control

@export var speedometer: Speedometer
@export var lap_display: LapDisplay
#@export var place_display: PlaceDisplay


func setup(race_manager: RaceManager, race_type: RaceContext.RaceType, 
		standings_manager: StandingsManager, player: PlayerCarController, laps: int) -> void:
	
	speedometer.bind_dependencies(player)
	
	if race_type == RaceContext.RaceType.PRACTICE:
		push_error("IMPLEMENT HUD SETUP")
	
	lap_display.bind_dependencies(race_manager, standings_manager.get_tracker(player))
	lap_display.setup(laps)
