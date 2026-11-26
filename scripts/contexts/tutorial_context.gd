class_name TutorialContext extends GameContext

const TUTORIAL_TRACK_DATA: StringName = "res://resources/race_options/track_data/tutorial_track.tres" 
const TUTORIAL_CAR_DATA: StringName = "res://resources/car_data/prius.tres"
const TUTORIAL_CAR_PALETTE: StringName = "res://resources/palette_data/blue_palette.tres"


func setup() -> void:
	var driving_school_packed: PackedScene = load("res://scenes/tracks/driving_school.tscn")
	var tutorial_manager: TutorialManager = driving_school_packed.instantiate()
	add_child(tutorial_manager)
	tutorial_manager.bind_dependencies(self)
	tutorial_manager.setup()
	
	var pause_menu_packed: PackedScene = load("res://scenes/menus/pause_menu.tscn")
	var pause_menu: PauseMenu = pause_menu_packed.instantiate() as PauseMenu
	add_child(pause_menu)
	pause_menu.bind_dependencies(self)


func load_tutorial_race() -> void:
	var tutorial_track_data: TrackData = load(TUTORIAL_TRACK_DATA) as TrackData
	var tutorial_car_data: CarData = load(TUTORIAL_CAR_DATA) as CarData
	var tutorial_car_palette: CarPalette = load(TUTORIAL_CAR_PALETTE) as CarPalette
	
	print(tutorial_track_data)
	
	game_manager.mount_race_context(RaceContext.RaceType.SINGLE, tutorial_track_data, 
		"Player", tutorial_car_data, tutorial_car_palette, 5, false)


func request_restart() -> void:
	for child: Node in get_children():
		child.queue_free()
	setup()


func is_restartable() -> bool:
	return true
