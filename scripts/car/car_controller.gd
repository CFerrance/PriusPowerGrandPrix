@abstract
class_name CarController extends RigidBody2D

@export var car_sprite: Sprite2D
@export var collider: CollisionShape2D
@export var brake_light: PointLight2D
@export var remote_transform: RemoteTransform2D

var car_data: CarData
var driving_enabled: bool = false


func configure_car(data: CarData, palette: CarPalette) -> void:
	car_data = data
	
	car_sprite.texture = data.sprite
	
	car_sprite.material = car_sprite.material.duplicate()
	var shader_material: ShaderMaterial = car_sprite.material as ShaderMaterial
	shader_material.set_shader_parameter("replacement_palette", palette.palette)
	
	self.mass = car_data.mass
	collider.position.y = car_data.collider_offset
	var collision_shape: CapsuleShape2D = collider.shape as CapsuleShape2D
	collision_shape.height = car_data.collider_height
	collision_shape.radius = car_data.collider_radius


func get_speed() -> float:
	return linear_velocity.length()


func toggle_driving_enabled(toggle: bool) -> void:
	driving_enabled = toggle


func toggle_brake_light(toggle: bool) -> void:
	if toggle:
		brake_light.show()
	else:
		brake_light.hide()


func mount_camera(cam: Camera2D) -> void:
	remote_transform.remote_path = cam.get_path()
