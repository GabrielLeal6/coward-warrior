extends RigidBody2D

const slash = preload("res://slash.tscn")
const cooldown_attack = 0.15
const bounce = 500
const slash_distance = 175
const momentum_retention = 0.01
var timer = 0
var attacked_recently = false
var original_gravity_scale = 0
var direction_multiplier = 1
var angle = 0
var freeze_used_this_slash = false

var input_dictionary = {
	KEY_KP_1 : deg_to_rad(135),
	KEY_KP_2 : deg_to_rad(90),
	KEY_KP_3 : deg_to_rad(45),
	KEY_KP_4 : deg_to_rad(180),
	KEY_KP_6 : deg_to_rad(0),
	KEY_KP_7 : deg_to_rad(225),
	KEY_KP_8 : deg_to_rad(270),
	KEY_KP_9 : deg_to_rad(315)
}

func _ready() -> void:
	original_gravity_scale = self.gravity_scale

func _physics_process(delta: float) -> void:
	if attacked_recently == true:
		timer += delta
		if timer >= cooldown_attack:
			timer = 0
			attacked_recently = false

func _input(event):
	if (event is InputEventKey and event.pressed 
	and input_dictionary.has(event.keycode) and timer == 0):
		attacked_recently = true
		freeze_used_this_slash = false
		var temp_slash = slash.instantiate()
		add_child(temp_slash)
		angle = input_dictionary[event.keycode]
		temp_slash.position.x += slash_distance * cos(angle)
		temp_slash.position.y += slash_distance * sin(angle)
		temp_slash.rotation = angle
		temp_slash.hit.connect(_on_slash_hit)
		
	
	
func _on_slash_hit(impulse: Vector2, mobility_used: bool):
	if mobility_used:
		return
	
	var velocity_before = self.linear_velocity
	self.apply_central_impulse(impulse * bounce * direction_multiplier)
	
	if freeze_used_this_slash or velocity_before.length() <= 50:
		return
		
	var moving_direction = velocity_before.normalized()
	var slash_direction = Vector2(cos(angle), sin(angle))
	
	if moving_direction.dot(slash_direction) > 0.865:
		freeze_used_this_slash = true
		freeze = true
		linear_velocity *= -momentum_retention
		gravity_scale *= momentum_retention
		print("freeze!!")
		await get_tree().create_timer(3).timeout
		freeze = false
		gravity_scale = original_gravity_scale
		
