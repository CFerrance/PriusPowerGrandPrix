class_name StartGate extends Gate

#exports
@export var start_positions: Array[Node2D]


func assign_starts(cars: Dictionary[String, CarController], start_order: Array[String]) -> void:
	var team: String
	for i: int in range(len(start_order)):
		team = start_order[i]
		cars[team].position = start_positions[i].global_position
		cars[team].rotation = start_positions[i].global_rotation
