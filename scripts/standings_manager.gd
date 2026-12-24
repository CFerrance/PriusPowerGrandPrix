class_name StandingsManager extends Node2D

#exports
@export_category("Lap Tracking")
@export var start_gate: StartGate
@export var gates: Array[Gate]

#variables
var lap_count: int
var car_trackers: Dictionary[CarController, LapTracker]

#dependencies
var race_manager: RaceManager


func bind_dependencies(race_manager_: RaceManager) -> void:
	race_manager = race_manager_


func setup(laps: int, mirror: bool) -> void:
	lap_count = laps
	
	if mirror:
		start_gate.rotation_degrees += 180
		gates.reverse()
	
	start_gate.on_car_passed.connect(try_add_gate)
	for gate: Gate in gates:
		gate.on_car_passed.connect(try_add_gate)


func assign_starts(cars: Dictionary[String, CarController], start_order: Array[String]) -> void:
	start_gate.assign_starts(cars, start_order)
	
	for car: CarController in cars.values():
		var tracker: LapTracker = LapTracker.new()
		tracker.bind_dependencies(race_manager, self)
		car_trackers[car] = tracker


func try_add_gate(car: CarController, gate: Gate) -> void:
	if car not in car_trackers.keys():
		push_error("ATTEMPTING TO ADD NEW CAR??")
	
	if not race_manager.is_racing_enabled():
		return
	
	car_trackers[car].try_add_gate(gate)


func get_tracker(car: CarController) -> LapTracker:
	if car not in car_trackers:
		push_error("ASKING FOR UNDOCUMENTED CAR")
		return null
	
	return car_trackers[car]


func get_start_gate() -> StartGate:
	return start_gate


func get_gate_count() -> int:
	return len(gates)


func get_gate(index: int) -> Gate:
	return gates[index]


func get_gate_index(gate: Gate) -> int:
	var index: int = gates.find(gate)
	assert(index != -1)
	return index


func get_lap_count() -> int:
	return lap_count
