extends Camera2D

# Adjust these in the editor
@export var cursor_follow_strength = 0.05  # How much camera chases cursor (0-1)
@export var zoom_amount = 1.8  # See more of arena
@onready var player = get_tree().root.get_node("Game/Player") 
@export var shake_decay = 8.0
var shake_strength = 0.0

func _ready():
	zoom = Vector2(zoom_amount, zoom_amount)
	position_smoothing_enabled = true
	position_smoothing_speed = 4
	
func _process(delta):
	var player_position = player.global_position
	# Get mouse position in world
	var mouse_pos = get_global_mouse_position()
	var camera_pos = global_position
	
	var target_pos = player_position * 0.3 + mouse_pos * 0.7
	
	
	# Move camera toward cursor (not all the way, just slightly)
	var direction = (target_pos - camera_pos).normalized()
	var distance = camera_pos.distance_to(target_pos)
	
	# Only move if cursor is far enough away
	if distance > 50:  # Dead zone (50 pixels)
		global_position += direction * cursor_follow_strength * distance * delta
		# Camera shake
	if shake_strength > 0:
		shake_strength = lerp(shake_strength, 0.0, shake_decay * delta)

		offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	else:
		offset = Vector2.ZERO

func shake(amount: float):
	shake_strength = amount
