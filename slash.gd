extends Node2D
signal hit(impulse: Vector2, mobility_used: bool)
var timer = 0
const life_span = 0.2
var colshape
var mobility_used = false
func _ready() -> void:
	colshape = $area2d/CollisionShape2D

func _process(delta: float) -> void:
	timer += delta
	if timer >= life_span:
		self.queue_free()
		#print("morri")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("hittable"):
		colshape.disabled = true
		hit.emit(-Vector2.from_angle(rotation), mobility_used)
		mobility_used = true
