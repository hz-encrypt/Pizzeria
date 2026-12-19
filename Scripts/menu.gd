extends Control

@onready var play: TextureButton = $Play
@onready var quit: TextureButton = $Quit

func _ready() -> void:
	play.pressed.connect(_on_play_pressed)
	quit.pressed.connect(_on_quit_pressed)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/game.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
