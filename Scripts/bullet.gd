extends Area2D

var hit_effect_scene = preload("res://Scenes/hit_effect.tscn")

@export var speed = 500
@export var damage = 1

var direction = Vector2.RIGHT


func _ready():

	# Add to bullet group
	add_to_group("bullet")


	# Detect CharacterBody2D enemies
	body_entered.connect(_on_body_entered)


	# Auto-delete after 2 seconds
	await get_tree().create_timer(2.0).timeout

	if is_inside_tree():
		queue_free()


func _process(delta):

	# Move bullet
	position += direction * speed * delta


func _on_body_entered(body):

	if body.is_in_group("enemy"):

		var hit_effect = hit_effect_scene.instantiate()

		# Attach effect to enemy
		body.add_child(hit_effect)

		# Center of enemy
		hit_effect.position = Vector2.ZERO

		# Damage enemy
		body.take_damage(damage,direction)

		# Destroy bullet
		queue_free()
