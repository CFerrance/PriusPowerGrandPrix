class_name LapTracker extends RefCounted

signal lap_completed(laps: int)

var completed_laps: Array[float]
var passed_gates: Array[Gate]
var last_gate_sec: float

#dependencies
var race_manager: RaceManager
var standings_manager: StandingsManager


func bind_dependencies(r_manager: RaceManager, s_manager: StandingsManager) -> void:
	race_manager = r_manager
	standings_manager = s_manager


func try_add_gate(gate: Gate) -> bool:
	if gate == standings_manager.get_start_gate():
		if len(completed_laps) == 0 and len(passed_gates) == 0:
			#passing start lap one
			passed_gates.append(gate)
			last_gate_sec = race_manager.get_race_time_elapsed()
			return true
		elif len(passed_gates) == standings_manager.get_gate_count() + 1:
			#completing a lap
			completed_laps.append(race_manager.get_race_time_elapsed())
			passed_gates = []
			passed_gates.append(gate)
			lap_completed.emit(len(completed_laps))
			last_gate_sec = race_manager.get_race_time_elapsed()
			return true
		return false
	else:
		if standings_manager.get_gate_index(gate) == len(passed_gates) - 1:
			passed_gates.append(gate)
			last_gate_sec = race_manager.get_race_time_elapsed()
			print(len(passed_gates))
			return true
		return false


func get_next_gate() -> Gate:
	print(standings_manager.get_gate(get_gates_this_lap()).name)
	return standings_manager.get_gate(get_gates_this_lap())


func get_laps_completed() -> int:
	return len(completed_laps)


func get_gates_this_lap() -> int:
	return len(passed_gates)


func get_last_gate_sec() -> float:
	if len(passed_gates) == 0:
		return race_manager.get_race_time_elapsed()
	return last_gate_sec


func get_lap_time_sec() -> float:
	if len(completed_laps) == 0:
		return race_manager.get_race_time_elapsed()
	else:
		return race_manager.get_race_time_elapsed() - completed_laps[len(completed_laps) - 1]


func get_final_time_string() -> String:
	if len(completed_laps) >= standings_manager.get_lap_count():
		return Utils.sec_to_time_string(completed_laps[standings_manager.get_lap_count() - 1])
	else:
		return "DNF"


func get_best_lap_time_string() -> String:
	if len(completed_laps) == 0:
		return "--"
	
	var best_time: float = completed_laps[0]
	var best_lap: int = 0
	
	for i: int in range(1, len(completed_laps)):
		var lap_time: float = completed_laps[i] - completed_laps[i-1]
		if  lap_time < best_time:
			best_time = lap_time
			best_lap = i
	
	return "Lap " + str(best_lap + 1) + ": " + Utils.sec_to_time_string(best_time)


func get_average_lap_time_string() -> String:
	if len(completed_laps) == 0:
		return "--"
	
	var total_time: float = completed_laps[standings_manager.get_lap_count() - 1]
	return Utils.sec_to_time_string(total_time / standings_manager.get_lap_count())
