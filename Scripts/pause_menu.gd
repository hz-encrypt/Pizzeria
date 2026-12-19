extends Control

const offset := Vector2(-700,0)
const slide_time := 0.7
const stagger := 0.04

@onready var v_box_container: VBoxContainer = $VBoxContainer
@onready var resume: TextureButton = $VBoxContainer/Resume
@onready var quit: TextureButton = $VBoxContainer/Quit
@onready var settings: TextureButton = $VBoxContainer/Settings

var _buttons : Array[PlayButton] = []
var _tween :Tween = null
var _open := false

func _ready()->void:
	resume.pressed.connect(_on_resume_pressed)
	quit.pressed.connect(_on_quit_pressed)
	settings.pressed.connect(_on_settings_pressed)
	for child in v_box_container.get_children():
		if child is PlayButton:
			_buttons.append(child)
	v_box_container.visible=false
	
func _on_settings_pressed() -> void:
	print("Settings pressed")
	
func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")
	
func _on_resume_pressed() -> void:
	_toggle(false)
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"esc"):
		_toggle(not _open)
		
func _toggle(should_open)->void:
	_open= should_open
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween=create_tween().set_parallel()
	
	if should_open:
		v_box_container.visible=true

	var count := _buttons.size()
	for i in count:
		var step := i if should_open else count -1-i
		var target := Vector2.ZERO if should_open else offset
		_tween.tween_property(_buttons[i],"offset_transform_position",target,slide_time).set_delay(step*stagger).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

	if !should_open:
		_tween.chain().tween_callback(func() -> void: v_box_container.visible=false)
	get_tree().paused = _open
	
func _reset() -> void :
	v_box_container.visible=false
	_open=false
	for button in _buttons:
		button.offset_transform_position = offset
