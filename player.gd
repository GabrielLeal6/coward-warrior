extends RigidBody2D

const slash = preload("res://slash.tscn")
const cooldown_attack = 0.25
const bounce = 700
const slash_distance = 150
var timer = 0
var attacked_recently = false
const momentum_retention = 0.1
var direction_multiplier = 1

func _physics_process(delta: float) -> void:
	if attacked_recently == true:
		timer += delta
	if timer >= cooldown_attack:
		timer = 0
		attacked_recently = false

func _input(event):
	if event is InputEventMouse && (event.button_mask == MOUSE_BUTTON_LEFT || event.button_mask == MOUSE_BUTTON_RIGHT) && event.is_pressed() && timer == 0:
		# print("cliked at ", event.position)
		attacked_recently = true
		direction_multiplier = 1 if event.button_mask == MOUSE_BUTTON_LEFT else -1
		var temp_slash = slash.instantiate()
		add_child(temp_slash)
		var direction = get_global_mouse_position() - position
		var angle = direction.angle()
		temp_slash.position.x += slash_distance * cos(angle)
		temp_slash.position.y += slash_distance * sin(angle)
		temp_slash.rotation = angle
		temp_slash.hit.connect(_on_slash_hit)
		#print("angle: ", angle, " rotation: ", temp_slash.rotation)
 
	
func _on_slash_hit(impulse: Vector2, mobility_used: bool):
	# print("hit something! ", impulse)
	if self.linear_velocity.x > 500:
		self.linear_velocity.y *= momentum_retention
	if self.linear_velocity.y > 500:
		self.linear_velocity.y *= momentum_retention
	if !mobility_used:
		self.apply_central_impulse(impulse * bounce * direction_multiplier)
