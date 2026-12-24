class_name PitManager extends Node2D

@export var pit_entrance: Area2D
@export var pit_path: Path2D
@export var pit_stations: Array[Sprite2D]

const PIT_SPEED: float = 250.0
const SLOW_PENALTY: float = 2.0
const INCORRECT_PENALTY: float = 2.0
const QTE_COUNT: int = 4
const QTE_TIME: float = 5.0
const BOT_PIT_MIN: float = 2.0
const BOT_PIT_MAX: float = 7.0

#dependencies
var qte_display: QTE_Display


func _ready() -> void:
	pit_entrance.body_entered.connect(_on_body_entered)


func bind_dependencies(display: QTE_Display) -> void:
	qte_display = display


func setup(mirror: bool, player_team_name: String, player_palette: CarPalette, bot_teams: Array[Team]) -> void:
	#set pit lane sprites
	var team_pits: Dictionary[String, Texture2D] = {}
	team_pits[player_team_name] = player_palette.pit_sprite
	for team: Team in bot_teams:
		if team_pits.has(team.team_name):
			push_error("TEAM NAMES NOT UNIQUE")
		team_pits[team.team_name] = team.preferred_palette.pit_sprite
	var team_names: Array[String] = team_pits.keys()
	team_names.sort()
	
	for i: int in range(len(pit_stations)):
		if i < len(team_names):
			pit_stations[i].show()
			pit_stations[i].texture = team_pits[team_names[i]]
		else:
			pit_stations[i].hide()


func _on_body_entered(body: Node2D) -> void:
	if body is not CarController:
		return
	
	var car_controller: CarController = body as CarController
	
	car_controller.toggle_driving_enabled(false)
	car_controller.freeze_mode = RigidBody2D.FREEZE_MODE_KINEMATIC
	car_controller.freeze = true
	car_controller.set_collision_layer_value(1, false)
	
	var speed: float = car_controller.get_speed()
	if speed > PIT_SPEED:
		car_controller.toggle_brake_light(true)
	
	var path_follow: PathFollow2D = PathFollow2D.new()
	pit_path.add_child(path_follow)
	path_follow.progress_ratio = 0.0
	
	var difference: Vector2 = car_controller.position - pit_entrance.position
	path_follow.h_offset = difference.dot(pit_entrance.transform.y)
	path_follow.v_offset = difference.dot(-pit_entrance.transform.x)
	
	var remote_transform: RemoteTransform2D = RemoteTransform2D.new()
	path_follow.add_child(remote_transform)
	remote_transform.rotation_degrees += 90
	remote_transform.update_rotation = false
	remote_transform.remote_path = car_controller.get_path()
	
	var offset_tween: Tween = create_tween()
	offset_tween.tween_property(path_follow, "v_offset", 0.0, 0.5)
	offset_tween.parallel().tween_property(path_follow, "h_offset", 0.0, 0.5)
	
	var speed_tween: Tween = create_tween()
	var path_length: float = pit_path.curve.get_baked_length()
	speed_tween.tween_method(
		func(value: float) -> void:
			path_follow.progress += value * get_process_delta_time(),
		speed,
		PIT_SPEED,
		0.5
	)
	speed_tween.tween_property(path_follow, "progress", path_length, 
			(path_length - path_follow.progress) / PIT_SPEED)
	
	await speed_tween.finished
	path_follow.queue_free()
	
	if car_controller is PlayerCarController:
		var qte: QuickTimeEvent = QuickTimeEvent.new(QTE_COUNT, QTE_TIME)
		add_child(qte)
		qte.bind_dependencies(qte_display)
		qte.handle_qte()
		
		var args: Array = await qte.quick_time_finished
		var result: QuickTimeEvent.QTE_Result = args[0]
		var time_remaining: float = args[1]
		
		if result == QuickTimeEvent.QTE_Result.TOO_SLOW:
			await get_tree().create_timer(SLOW_PENALTY, false).timeout
		elif result == QuickTimeEvent.QTE_Result.FAILED:
			await get_tree().create_timer(time_remaining + INCORRECT_PENALTY, false).timeout
	elif car_controller is BotCarController:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		await get_tree().create_timer(rng.randf_range(BOT_PIT_MIN, BOT_PIT_MAX), false).timeout
	#exit pit lane
	
	
	#release car
	car_controller.toggle_driving_enabled(true)
	#car_controller.freeze = false
	car_controller.set_collision_layer_value(1, true)
