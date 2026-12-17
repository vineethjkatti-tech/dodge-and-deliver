extends Control

const WOBBLE_SHADER: Shader = preload("res://scripts/wobble_button.gdshader")

@onready var resume_button: Button = $VBoxContainer/ResumeButton
@onready var restart_button: Button = $VBoxContainer/RestartButton
@onready var main_menu_button: Button = $VBoxContainer/MainMenuButton
@onready var music_slider: HSlider = $SettingPanel/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $SettingPanel/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SFXRow/SFXSlider
@onready var close_button: Button = $SettingPanel/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/CloseButton
@onready var setting_panel: Control = $SettingPanel
@onready var setting_button: Button = $VBoxContainer/SettingButton
@onready var shake_slider_2: HSlider = $SettingPanel/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ShakeRow/ShakeSlider2
@onready var fullscreen: CheckButton = $SettingPanel/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Fullscreen

@export var main_menu_scene: String = "res://scenes/main_menu.tscn"

func _ready() -> void:
	visible = false
	
	fullscreen.set_pressed_no_signal(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
	fullscreen.toggled.connect(_on_fullscreen_toggled)
	
	resume_button.pressed.connect(_on_resume_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	
	music_slider.set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))))
	music_slider.value_changed.connect(_on_music_volume_changed)
	
	sfx_slider.set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))))
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	close_button.pressed.connect(_on_close_button_pressed)
	setting_button.pressed.connect(_on_setting_button_pressed)
	
	shake_slider_2.set_value_no_signal(float(get_tree().current_scene.get("shake_multiplier")))
	shake_slider_2.value_changed.connect(_on_shake_amt_changed)
	
	_apply_wobbline(resume_button)
	_apply_wobbline(restart_button)
	_apply_wobbline(main_menu_button)
	_apply_wobbline(close_button)
	_apply_wobbline(setting_button)
	
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		var player := get_tree().current_scene.get_node_or_null("Player")
		if player and player.get("is_dead"):
			return
		var should_pause := not get_tree().paused
		get_tree().paused = should_pause
		visible = should_pause
		get_viewport().set_input_as_handled()


func _on_resume_pressed() -> void:
	get_tree().paused = false
	visible = false

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)

func _on_music_volume_changed(v: float) -> void:
	var bus := AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(bus, -80.0 if v <= 0.001 else linear_to_db(v))
	AudioServer.set_bus_mute(bus, v <= 0.001)
	
func _on_sfx_volume_changed(v: float) -> void:
	var bus := AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(bus, -80.0 if v <= 0.001 else linear_to_db(v))
	AudioServer.set_bus_mute(bus, v <= 0.001)
	
func _on_close_button_pressed() -> void:
	setting_panel.visible = false
	
func _on_setting_button_pressed() -> void:
	setting_panel.visible = true
	
func _on_shake_amt_changed(v: float) -> void:
	get_tree().current_scene.set("shake_multiplier", v)
	
func _on_fullscreen_toggled(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN) if on else DisplayServer.WINDOW_MODE_WINDOWED
	
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not get_tree().paused:
		var larper :=  get_tree().current_scene.get_node_or_null("Player")
		if larper and larper.get("is_dead"):
			return
		get_tree().paused = true
		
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
	
