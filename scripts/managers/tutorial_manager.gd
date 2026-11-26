class_name TutorialManager extends Node2D

@export var player_spawn: Node2D

#dependencies
var tutorial_context: TutorialContext


func bind_dependencies(tutorial_context_: TutorialContext) -> void:
	tutorial_context = tutorial_context_


func setup() -> void:
	var tutorial_car_data: CarData = load(tutorial_context.TUTORIAL_CAR_DATA) as CarData
	var tutorial_car_palette: CarPalette = load(tutorial_context.TUTORIAL_CAR_PALETTE) as CarPalette
	
	var player_car_packed: PackedScene = load("res://scenes/cars/player_car.tscn")
	var player_car: PlayerCarController = player_car_packed.instantiate()
	player_car.configure_car(tutorial_car_data, tutorial_car_palette)
	add_child(player_car)
	
	var player_camera_packed: PackedScene = load("res://scenes/misc/player_camera.tscn")
	var player_camera: Camera2D = player_camera_packed.instantiate()
	add_child(player_camera)
	player_camera.enabled = true
	player_car.mount_camera(player_camera)
	
	player_car.transform = player_spawn.transform
	player_car.rotation = player_spawn.rotation
	
	var tutorial_ui_packed: PackedScene = load("res://scenes/ui/tutorial_ui.tscn")
	var tutorial_ui: TutorialUI = tutorial_ui_packed.instantiate()
	tutorial_ui.toggle_hud(false)
	add_child(tutorial_ui)
	tutorial_ui.setup(player_car)
	
	player_car.toggle_driving_enabled(true)


func _on_tutorial_track_portal_body_entered(body: Node2D) -> void:
	if body is PlayerCarController:
		tutorial_context.load_tutorial_race()
