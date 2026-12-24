class_name PanHandler extends Node

signal flyby_finished

#exports
@export var pan_speed: int = 900
@export var pan_paths: Array[PathFollow2D] = []

#vars
var current_path: int
var current_progress: float
var skip_buffer: bool 

#onready
@onready var pan_cam: Camera2D = $PanCam

#dependecies
var race_ui: RaceUI


func bind_dependencies(race_ui_: RaceUI) -> void:
	race_ui = race_ui_


func handle_flyby() -> void:
	pan_cam.enabled = true
	current_path = 0
	current_progress = 0
	skip_buffer = false
	while true:
		if current_path >= len(pan_paths):
			end_flyby()
			return
		if not get_tree().paused:
			current_progress += get_process_delta_time() * pan_speed
			pan_paths[current_path].progress = current_progress
			pan_cam.transform = pan_paths[current_path].transform
			if pan_paths[current_path].progress_ratio >= 1.0:
				current_path += 1
				current_progress = 0
		await get_tree().process_frame


func _unhandled_input(event: InputEvent) -> void:
	if !event.is_pressed():
		return
	
	if event is InputEventKey or event is InputEventJoypadButton:
		if !skip_buffer:
			skip_buffer = true
			race_ui.show_skip_prompt()
		else:
			end_flyby()


func end_flyby() -> void:
	pan_cam.enabled = false
	flyby_finished.emit()
	race_ui.hide_skip_prompt()
