extends Control

const WOBBLE_SHADER: Shader = preload("res://scripts/wobble_button.gdshader")

@onready var play_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/PlayButton
@onready var quit_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/QuitButton
@onready var close_button: Button = $HowToPlayPanel/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/CloseButton
@onready var how_to_play_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HowToPlayButton
@onready var how_to_play_panel: Control = $HowToPlayPanel

func _ready() -> void:
	
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	how_to_play_button.pressed.connect(_on_how_to_button_pressed)
	close_button.pressed.connect(_on_close_button_pressed)
	
	_apply_wobbline(play_button)
	_apply_wobbline(how_to_play_button)
	_apply_wobbline(quit_button)
	_apply_wobbline(close_button)
	
func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	
func _on_quit_pressed() -> void:
	get_tree().quit()
	
func _on_how_to_button_pressed() -> void:
	how_to_play_panel.visible = true
	
func _on_close_button_pressed() -> void:
	how_to_play_panel.visible = false
	
func _apply_wobbline(b: BaseButton) -> void:
	var m := ShaderMaterial.new()
	m.shader = WOBBLE_SHADER
	b.material = m
	b.resized.connect(func() -> void: b.pivot_offset = b.size * 0.5)
	b.mouse_entered.connect(func() -> void:
		_tween_wobble(m, 5.0)
		_tween_squash(b, Vector2(1.08, 0.92))
	)
	b.mouse_exited.connect(func() -> void:
		_tween_wobble(m, 1.2)
		_tween_squash(b, Vector2.ONE)
	)
	b.button_down.connect(func() -> void: _tween_squash(b, Vector2(0.92, 1.10)))
	b.button_up.connect(func() -> void: _tween_squash(b, Vector2.ONE))

func _tween_squash(b: BaseButton, target: Vector2) -> void:
	var tw := create_tween()
	tw.tween_property(b, "scale", target, 0.1)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
func _tween_wobble(m: ShaderMaterial, target: float) -> void:
	var tw := create_tween()	
	tw.tween_property(m, "shader_parameter/wobble_strength", target, 0.15)
