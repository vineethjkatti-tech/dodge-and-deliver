extends Control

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
	
func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	
func _on_quit_pressed() -> void:
	get_tree().quit()
	
func _on_how_to_button_pressed() -> void:
	how_to_play_panel.visible = true
	
func _on_close_button_pressed() -> void:
	how_to_play_panel.visible = false
	
