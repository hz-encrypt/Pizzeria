extends Control

@onready var title = $Title
@onready var wrong_label = $Wrong
@onready var order_label = $Order
@onready var play_btn = $PlayButton
@onready var quit_btn = $QuitButton

func _ready():
	pass
func setup(correct_count: int, wrong_list: Array, original: Array):
	if correct_count > 4:
		title.text = "You Won! You made a yummy pizza!"
	else:
		title.text = "You Lost!"
	
	if wrong_list.size() > 0:
		wrong_label.text = "Wrong ingredients: " + ", ".join(wrong_list)
	else:
		wrong_label.text = "No wrong ingredients!"
	
	order_label.text = "Original order: " + ", ".join(original)

func _on_resume_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quit_pressed():
	get_tree().paused = false
	get_tree().quit()
