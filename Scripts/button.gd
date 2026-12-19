extends TextureButton

class_name PlayButton

const reset := Vector2.ONE
const hover := Vector2(1.1,1.1)
const squash := Vector2(1.5,0.9)
const hover_time := 0.2
const squash_time := 0.1 

var _tween : Tween = null


func _ready() -> void:
	offset_transform_enabled = true
	mouse_entered.connect(_on_play_button_mouse_enter)
	mouse_exited.connect(_on_play_button_mouse_exited)
	button_down.connect(_on_play_button_button_down)
	
func _restart_tween() -> Tween:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween=create_tween()
	return _tween
	
func _on_play_button_mouse_enter() -> void:
	_restart_tween().tween_property(self,"offset_transform_scale",hover,hover_time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	
func _on_play_button_mouse_exited() -> void:
	_restart_tween().tween_property(self,"offset_transform_scale",reset,hover_time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
func _on_play_button_button_down() -> void:
	var tween : Tween = _restart_tween()
	tween.tween_property(self,"offset_transform_scale",squash,squash_time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(self,"offset_transform_scale",hover,hover_time).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	
	

	
