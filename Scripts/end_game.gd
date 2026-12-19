extends Control

@onready var resume_play: TextureButton = $ResumePlay
@onready var quit: TextureButton = $Quit

func _on_resume_play_pressed() -> void:
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	get_tree().quit()
	print("quit button presed")
