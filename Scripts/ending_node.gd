extends Control

@onready var title: Label = $Title
@onready var wrong_label: Label = $Wrong
@onready var order_label: Label = $Order
@onready var resume: TextureButton = $Resume
@onready var quit: TextureButton = $Quit


func _ready():
	visible = false  # Hidden until game ends
	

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
	
	print("Ending UI showing")
	visible = true
