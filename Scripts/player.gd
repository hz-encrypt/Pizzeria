extends CharacterBody2D

@onready var damage_flash: ColorRect = $"../CanvasLayer/DamageFlash"
@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D
@export var SPEED = 150

var bullet_scene = preload("res://Scenes/bullet.tscn")
var bullet_speed = 400
var bullet_damage = 1.0
var can_shoot = true
var fire_rate = 0.2 # 5 shots per second
var flash_tween : Tween
var enemy_spawn_timer = 0
const ENEMY_SPAWN_RATE = 2.0
var enemy_scenes = [
	{
		"scene": preload("res://Scenes/Enemies/Brocolli.tscn"),
		"ingredient_name": "Brocolli"
	},
	{
		"scene": preload("res://Scenes/Enemies/Onion.tscn"),
		"ingredient_name": "Onion"
	},
	{
		"scene": preload("res://Scenes/Enemies/Tomato.tscn"),
		"ingredient_name": "Tomato"
	},
	{
		"scene": preload("res://Scenes/Enemies/Pineapple.tscn"),
		"ingredient_name": "Pineapple"
	},
	{
		"scene": preload("res://Scenes/Enemies/Cheese.tscn"),
		"ingredient_name": "Cheese"
	},
	{
		"scene": preload("res://Scenes/Enemies/Mushroom.tscn"),
		"ingredient_name": "Mushroom"
	}
]
var damage_strength: float = 0.35
var damage_duration: float = 0.4

func _ready():
	print("Player ready!")
	print("Enemy scene path: ", enemy_scenes)
	$IngredientCollector.body_entered.connect(_on_ingredient_collector_body_entered)
	
func _process(delta: float):
	var mouse_position = get_global_mouse_position()
	var direction = mouse_position - global_position

	# Player rotation always faces the mouse
	rotation = direction.angle()

	# ===== MOVEMENT INPUT =====
	var input_direction = Vector2.ZERO

	if Input.is_action_pressed("up"):
		input_direction.y -= 1

	if Input.is_action_pressed("down"):
		input_direction.y += 1

	if Input.is_action_pressed("left"):
		input_direction.x -= 1

	if Input.is_action_pressed("right"):
		input_direction.x += 1

	if input_direction.length() > 0:
		input_direction = input_direction.normalized()

	velocity = input_direction * SPEED
	move_and_slide()

	# ===== SHOOTING =====
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and can_shoot:
		shoot()

		can_shoot = false

		await get_tree().create_timer(fire_rate).timeout

		can_shoot = true

	# ===== ENEMY SPAWNING =====
	enemy_spawn_timer += delta

	if enemy_spawn_timer >= ENEMY_SPAWN_RATE:
		enemy_spawn_timer = 0
		spawn_enemy()

func shoot():
	# Create bullet
	var bullet = bullet_scene.instantiate()

	bullet.position = global_position + Vector2(20, 0).rotated(rotation)
	bullet.direction = Vector2.RIGHT.rotated(rotation)
	bullet.speed = bullet_speed
	bullet.damage = bullet_damage

	get_parent().add_child(bullet)


	# ===== MUZZLE FLASH =====
	$MuzzleFlash.visible = true
	$MuzzleFlash.play("shoot")
	_audio_player()
	# Restart timer every shot
	$MuzzleTimer.start()

func spawn_enemy():

	var total_weight = 0

	# Calculate weight based on the current order
	for e in enemy_scenes:
		var ingredient_name = e["ingredient_name"]

		if get_parent().order.has(ingredient_name):
			# Required ingredients = rare
			total_weight += 10
		else:
			# Unneeded ingredients = common
			total_weight += 35

	var random_value = randf_range(0, total_weight)

	var cumulative = 0
	var chosen_scene = null

	# Choose enemy
	for e in enemy_scenes:
		var ingredient_name = e["ingredient_name"]
		var weight = 0

		if get_parent().order.has(ingredient_name):
			weight = 10
		else:
			weight = 35

		cumulative += weight

		if random_value <= cumulative:
			chosen_scene = e["scene"]
			break

	# Create enemy
	var enemy = chosen_scene.instantiate()

	var arena_width = 1700.0
	var arena_height = 1000.0
	var margin = 100.0

	enemy.global_position = Vector2(
		randf_range(margin, arena_width - margin),
		randf_range(margin, arena_height - margin)
	)

	get_parent().add_child(enemy)

func _on_ingredient_collector_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		get_parent().collect_ingredient(body.ingredient_name)
		body.queue_free()

func _on_muzzle_timer_timeout() -> void:
	$MuzzleFlash.visible = false

func _audio_player() -> void:
	audio_player.pitch_scale=randf_range(0.8,1.1)
	audio_player.play()

func flash_damage() -> void:
	if flash_tween:
		flash_tween.kill()
	damage_flash.modulate.a = damage_strength
	flash_tween = create_tween()
	flash_tween.tween_property(damage_flash, "modulate:a", 0.0, damage_duration)
