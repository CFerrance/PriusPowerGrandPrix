class_name RaceManager extends Node

#signals
signal race_completed

#constants
const SKIP_FLYBY: bool = false

#vars
var race_type: RaceContext.RaceType
var racing_enabled: bool
var race_time_elapsed: float
var player_camera: Camera2D
var cars: Array[CarController] = []
var bots: Array[BotCarController] = []
var player_car: PlayerCarController

#children
var track_manager: TrackManager
var race_ui: RaceUI

#dependencies
var race_context: RaceContext


func bind_dependencies(context: RaceContext) -> void:
	race_context = context


func setup(track: TrackData, race_type_: RaceContext.RaceType, laps: int, mirror: bool) -> void:
	race_type = race_type_
	
	track_manager = track.scene.instantiate()
	add_child(track_manager)
	track_manager.setup(laps, mirror)
	
	_load_cars()
	
	#attach player cam
	var player_camera_packed: PackedScene = load("res://scenes/misc/player_camera.tscn")
	player_camera = player_camera_packed.instantiate()
	player_camera.enabled = false
	add_child(player_camera)
	player_car.mount_camera(player_camera)
	
	var race_ui_packed: PackedScene = load("res://scenes/ui/race_ui.tscn")
	race_ui = race_ui_packed.instantiate()
	add_child(race_ui)
	race_ui.bind_dependencies(self)
	race_ui.setup(track, race_type, player_car, laps)


func _process(delta: float) -> void:
	if racing_enabled:
		race_time_elapsed += delta


func handle_race() -> void:
	#flyby
	if not SKIP_FLYBY:
		race_ui.toggle_track_name_display(true)
		await track_manager.flyby()
		race_ui.toggle_track_name_display(false)
	
	#start sequence
	player_camera.enabled = true
	race_ui.toggle_hud(true)
	await race_ui.handle_start_lights()
	racing_enabled = true
	race_time_elapsed = 0.0
	player_car.toggle_driving_enabled(true)
	
	return
	
	for bot: BotCarController in bots:
		bot.set_driving_state(BotCarController.DrivingState.DRIVING)
		bot.set_next_waypoint(track_manager.get_first_waypoint())
	
	#podium + standings + next race
	await player_car.race_completed
	racing_enabled = false
	#hud.toggle_hud(false)
	#if race_type != RaceContext.RaceType.PRACTICE:
		#hud.populate_podium(standings_tracker)
		#hud.toggle_podium(true)
		#await hud.continue_pressed
		#hud.toggle_podium(false)
		#if race_type == RaceContext.RaceType.CUP:
			#hud.toggle_standings(true)
			#await  hud.continue_pressed
	#else:
		#hud.toggle_practice_stats(true)
		#await hud.continue_pressed
	
	race_completed.emit()


func _load_cars() -> void:
	#instantiate + configure cars
	cars = []
	bots.clear()
	var player_team: String = race_context.get_player_team()
	var car_dict: Dictionary[String, CarData] = race_context.get_car_dict()
	var palette_dict: Dictionary[String, CarPalette] = race_context.get_palette_dict()
	
	var bot_car_packed: PackedScene = load("res://scenes/cars/bot_car.tscn")
	for id: String in race_context.get_start_order():
		var car: CarController
		if id == player_team:
			var player_car_packed: PackedScene = load("res://scenes/cars/player_car.tscn")
			car = player_car_packed.instantiate()
			player_car = car
		else:
			car = bot_car_packed.instantiate()
			bots.append(car)
		add_child(car)
		car.configure_car(car_dict[id], palette_dict[id])
		cars.append(car)
	
	#position cars
	track_manager.assign_starts(cars)


func handle_level() -> void:
	race_completed.emit()


func is_racing_enabled() -> bool:
	return racing_enabled


func get_race_time_elapsed() -> float:
	return race_time_elapsed
