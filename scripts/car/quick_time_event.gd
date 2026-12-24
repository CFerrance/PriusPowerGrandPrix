class_name QuickTimeEvent extends Node

signal quick_time_finished

enum QTE_Result {
	PASSED,
	FAILED,
	TOO_SLOW,
}

var count: int
var time_limit: float
var current_qtes: Array[StringName]
var successes: int
var timer: Timer

const QTES: Array[StringName] = ["QuickTimeOne", "QuickTimeTwo", "QuickTimeThree", "QuickTimeFour"]

#dependencies
var qte_display: QTE_Display


func _init(count_: int, time: float) -> void:
	count = count_
	time_limit = time


func bind_dependencies(display: QTE_Display) -> void:
	qte_display = display


func handle_qte() -> void:
	_generate_quick_time_sequence()
	timer = Timer.new()
	add_child(timer)
	timer.start(time_limit)
	await timer.timeout
	if !current_qtes.is_empty():
		quick_time_finished.emit(QTE_Result.TOO_SLOW, timer.time_left)
	qte_display.clear_sequence()
	queue_free()


func _generate_quick_time_sequence() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	
	current_qtes = []
	for i: int in range(count):
		current_qtes.append(QTES[rng.randi_range(0, len(QTES) - 1)])
	
	successes = 0
	qte_display.display_qte_sequence(current_qtes)


func _unhandled_input(event: InputEvent) -> void:
	if current_qtes.is_empty() or !event.is_pressed():
		return
	
	for qte: StringName in QTES:
		if event.is_action_pressed(qte):
			if qte == current_qtes[successes]:
				successes += 1
				if successes == len(current_qtes):
					current_qtes.clear()
					qte_display.clear_sequence()
					quick_time_finished.emit(QTE_Result.PASSED, timer.time_left)
					timer.queue_free()
			else:
				current_qtes.clear()
				qte_display.clear_sequence()
				quick_time_finished.emit(QTE_Result.FAILED, timer.time_left)
				timer.queue_free()
