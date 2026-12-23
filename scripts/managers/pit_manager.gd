class_name PitManager extends Node2D

@export var pit_entrance: Area2D
@export var pit_path: Path2D

const PIT_SPEED: float = 250.0
const DECELLERATION: float = 660.0


func _ready() -> void:
	pit_entrance.body_entered.connect(_on_body_entered)


func setup(mirror: bool, teams: Array[String]) -> void:
	pass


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
