extends Control

@onready var resume_button: Button = $VBoxContainer/ResumeButton
@onready var restart_button: Button = $VBoxContainer/RestartButton
@onready var main_menu_button: Button = $VBoxContainer/MainMenuButton
@onready var music_slider: HSlider = $SettingPanel/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $SettingPanel/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SFXRow/SFXSlider
@onready var close_button: Button = $SettingPanel/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/CloseButton
@onready var setting_panel: Control = $SettingPanel
@onready var setting_button: Button = $VBoxContainer/SettingButton

@export var main_menu_scene: String = "res://scenes/main_menu.tscn"

func _ready() -> void:
	visible = false
	resume_button.pressed.connect(_on_resume_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	music_slider.set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))))
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))))
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	close_button.pressed.connect(_on_close_button_pressed)
	setting_button.pressed.connect(_on_setting_button_pressed)
	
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
	
	
