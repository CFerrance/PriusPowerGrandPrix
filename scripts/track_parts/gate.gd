class_name Gate extends Area2D

signal on_car_passed(car: CarController, gate: Gate)


func _on_body_entered(body: Node2D) -> void:
	if body is CarController:
		var car: CarController = body as CarController
		on_car_passed.emit(car, self)
