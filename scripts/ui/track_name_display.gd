class_name TrackNameDisplay extends Control

@export var track_name_text: Label
@export var race_type_text: Label


func setup(track_data: TrackData, race_type: RaceContext.RaceType) -> void:
	track_name_text.text = track_data.name.capitalize()
	
	if race_type == RaceContext.RaceType.PRACTICE:
		race_type_text.text = "Practice"
	elif race_type == RaceContext.RaceType.SINGLE:
		race_type_text.text = "Single"
	elif race_type == RaceContext.RaceType.CUP:
		race_type_text.text = "Cup"
