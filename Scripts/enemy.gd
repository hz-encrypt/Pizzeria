extends CharacterBody2D

@export var speed: float = 100.0
@export var health: int = 1
@export var score_value: int = 10
@export var explosion_scene: PackedScene
@export var ingredient_name: String = "Brocolli"
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D

var player = null


func _ready():
	# Add to enemy group
	add_to_group("enemy")
	# Find player
	player = get_parent().get_node("Player")

func _process(delta):
	if player == null:
		return

	# Chase player
	var direction = (player.position - position).normalized()

	position += direction * speed * delta

	# Face movement direction
	rotation = direction.angle()

func take_damage(damage, hit_direction = Vector2.ZERO):
	health -= damage
	
	print(name, " took ", damage, " damage")

	if health <= 0:
		destroy(hit_direction)
	else:
		hit_effect()
		
func destroy(hit_direction = Vector2.ZERO):
	set_process(false)
	$CollisionShape2D.set_deferred("disabled", true)

	$Sprite2D.visible = false

	# Set direction BEFORE emitting
	if hit_direction != Vector2.ZERO:
		$CPUParticles2D.set_direction(hit_direction.normalized())

	# Emit AFTER direction is set
	$CPUParticles2D.emitting = true

	await get_tree().create_timer($CPUParticles2D.lifetime).timeout

	queue_free()
	
func hit_effect():
	var tween = create_tween()
	var random_x = randf_range(1.2, 1.6)
	var random_y = randf_range(0.6, 0.8)

	tween.tween_property(
		$Sprite2D,
		"scale",
		Vector2(random_x, random_y),
		0.06
	)

	tween.tween_property(
		$Sprite2D,
		"scale",
		Vector2.ONE,
		0.12
	)
