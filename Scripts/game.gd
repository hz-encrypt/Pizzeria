extends Node2D

var wrong_ingredients_list = []
var correct_ingredients_count = 0
var ingredients_count = 0
const total_ingredients = 6
@onready var resume_play: TextureButton = $CanvasLayer/EndGame/ResumePlay
var available_ingredients = [
	"Brocolli",
	"Onion",
	"Tomato",
	"Pineapple",
	"Cheese",
	"Mushroom"
]
var order = {}
@onready var order_labels = [
	$CanvasLayer/OrderUI/OrderList/Label,
	$CanvasLayer/OrderUI/OrderList/Label2,
	$CanvasLayer/OrderUI/OrderList/Label3,
	$CanvasLayer/OrderUI/OrderList/Label4,
	$CanvasLayer/OrderUI/OrderList/Label5,
	$CanvasLayer/OrderUI/OrderList/Label6
]
@onready var ending_ui: Control = $CanvasLayer/EndGame

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		print("Mouse clicked at: ", event.position)
		print("EndingNode visible: ", ending_ui.visible)
		print("EndingNode global rect: ", ending_ui.get_global_rect())
		print("Resume button global rect: ", resume_play.get_global_rect())

func _ready() -> void:
	Input.set_custom_mouse_cursor(load("res://Assets/Buttons/reticle.png"),Input.CURSOR_ARROW,Vector2(16,16))
	generate_order()
	
	# Hide ending UI initially
	ending_ui.visible = false
	
	# Connect buttons

func generate_order() -> void:
	order.clear()
	var ingredients = available_ingredients.duplicate()
	ingredients.shuffle()
	
	for i in range(6):
		var ingredient = available_ingredients.pick_random()
		if order.has(ingredient):
			order[ingredient] += 1
		else:
			order[ingredient] = 1
	print("========== NEW ORDER ==========")
	for ingredient in order:
		print(ingredient, " × ",order[ingredient])
	print("Total ingredients: ", get_total_ingredients())
	print("===============================")
	
	update_order_labels()

func get_total_ingredients()->int :
	var total = 0 
	for ingredient in order:
		total+=order[ingredient]
	return total

func collect_ingredient(ingredient_name: String) -> void:
	if order.has(ingredient_name):
		correct_ingredients_count += 1
		add_ingredients()
		order[ingredient_name] -= 1

		if order[ingredient_name] <= 0:
			order.erase(ingredient_name)

		update_order_labels()
		print("Correct ingredient: ", ingredient_name)

	else:
		add_ingredients()
		wrong_ingredients_list.append(ingredient_name)
		$Player.flash_damage()
		var tween = create_tween()
	
		for i in range(8):
			tween.tween_property($Player/Camera2D, "offset", Vector2(randf_range(-6.0, 6.0), randf_range(-6.0, 6.0)), 0.07)
		tween.tween_property($Player/Camera2D, "offset", Vector2.ZERO, 0.1)

		print("Wrong ingredient: ", ingredient_name)
	
	if ingredients_count >= total_ingredients:
		end_game()

func end_game() -> void:	
	ending_ui.visible = true
	$Player.set_process(false)
	$Player.set_physics_process(false)
	
	# Update EndGame labels
	var title = ending_ui.get_node("Title")
	var wrong_label = ending_ui.get_node("Wrong")
	var order_label = ending_ui.get_node("Order")
	
	if correct_ingredients_count > 4:
		title.text = "You Won! You made a yummy pizza!"
	else:
		title.text = "You Lost!"
	
	# Format wrong ingredients with newlines
	if wrong_ingredients_list.size() > 0:
		var wrong_text = "Wrong:\n"
		for ingredient in wrong_ingredients_list:
			wrong_text += ingredient + "\n"
		wrong_label.text = wrong_text
	else:
		wrong_label.text = "No wrong ingredients!"
	
	# Format order with ingredient × count on each line
	var order_text = "Order:\n"
	for ingredient in order.keys():
		order_text += ingredient + " × " + str(order[ingredient]) + "\n"
	order_label.text = order_text
	
	print("Ending UI showing")

func update_order_labels() -> void:
	for label in order_labels:
		label.text = ""

	var index = 0

	for ingredient in order:
		order_labels[index].text = ingredient + " × " + str(order[ingredient])
		index += 1

func add_ingredients() -> void:
	ingredients_count += 1
	$CanvasLayer/PizzaUI/CountLabel.text = str(ingredients_count) + " / " + str(total_ingredients)
