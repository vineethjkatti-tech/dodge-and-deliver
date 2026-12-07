extends Node2D

@onready var boss: Node2D = $Boss
@onready var player: Node2D = $Player
@onready var player_hp_bar: ProgressBar = $HUD/UI/PlayerHPBar
@onready var load_charge_bar: ProgressBar = $HUD/UI/LoadChargeBar
@onready var multi_punch_prompt: Label = $HUD/UI/MultiPunchPrompt
@onready var boss_hp_bar: ProgressBar = $HUD/UI/BossHPBar
@onready var game_over_menu: Control = $HUD/UI/GameOverMenu
@onready var ko_art: TextureRect = $HUD/UI/KOArt
@onready var retry_button: Button = $HUD/UI/GameOverMenu/VBoxContainer/RetryButton
@onready var main_menu_button: Button = $HUD/UI/GameOverMenu/VBoxContainer/MainMenuButton

@export var ko_pop_scale: Vector2 = Vector2(1.18, 1.18)
@export var ko_pop_frames: int = 3 # those snappy arcade-like frames before punching on

@export var punch_shake_amount: float = 9.0
@export var rain_shake_amount: float = 5.5
@export var punch_shake_decay: float = 38.0

var _ko_active: bool = false
var _ko_frame_count: int = 0
var _ko_base_pos =  Vector2.ZERO
var _ko_base_scale =  Vector2.ONE
var _shake_strength: float = 0.0
var _base_pos: Vector2 = Vector2.ZERO
@export var main_menu_scene: String = "res://main_menu.tscn"
@export var game_over_delay: float = 1.0 # a second buffer for ko art showcase


func _ready() -> void:
	if game_over_menu:
		game_over_menu.visible = false # menu isn't visible immediately after death only after delay
	if retry_button:
		retry_button.pressed.connect(_on_retry_pressed)
	if main_menu_button:
		main_menu_button.pressed.connect(_on_main_menu_pressed)
	_base_pos = position
	if multi_punch_prompt:
		multi_punch_prompt.visible = false
	if load_charge_bar:
		load_charge_bar.visible = true 
		load_charge_bar.min_value = 0.0
		load_charge_bar.max_value = 1.0
		load_charge_bar.value = 0.0
		if load_charge_bar.size.x <100.0:
			load_charge_bar.custom_minimum_size = Vector2(320.0, 24.0)
			load_charge_bar.size = Vector2(320.0, 24.0)
	if ko_art:
		_ko_base_pos = ko_art.position
		_ko_base_scale = ko_art.scale
		ko_art.pivot_offset = ko_art.size * 0.5
		ko_art.visible = false
		
	boss.multi_punch_load_started.connect(_on_multi_punch_load_started)
	boss.multi_punch_load_progress.connect(_on_multi_punch_load_progress)	
	boss.multi_punch_load_finished.connect(_on_multi_punch_load_finished)
	boss.punch_launched.connect(_on_punch_landed)
	boss.attack_landed.connect(_on_attack_landed)
	player.health_changed.connect(_on_player_health_changed)
	player.player_died.connect(_on_player_died)
	boss.boss_health_changed.connect(_on_boss_health_changed)
	boss.boss_died.connect(_on_boss_died)
	
	if boss_hp_bar:
		boss_hp_bar.visible = true
		boss_hp_bar.max_value = boss.max_hp
		boss_hp_bar.value = boss.hp
	
	if player_hp_bar:
		player_hp_bar.max_value =  player.max_hp
		player_hp_bar.value = player.hp
		
func _process(delta: float) -> void:
	if load_charge_bar and boss and not bool(boss.get("is_multi_punch_loading")):
		load_charge_bar.visible = false
	if _shake_strength > 0.0:
		_shake_strength = maxf(_shake_strength - punch_shake_decay * delta, 0.0)
		position = _base_pos + Vector2(
			randf_range(-_shake_strength, _shake_strength),
			randf_range(-_shake_strength, _shake_strength)
		)
	else:
		position = _base_pos		
	if _ko_active and ko_art:
		_ko_frame_count += 1
		if _ko_frame_count <= ko_pop_frames:
			# a hard arcade slam
			ko_art.scale = Vector2(
				_ko_base_scale.x * ko_pop_scale.x,
				_ko_base_scale.y * ko_pop_scale.y
			)
			if _ko_frame_count == 1:
				ko_art.position = _ko_base_pos + Vector2(0.0, -6.0)
			else:
				ko_art.position = _ko_base_pos
				
		else:
			# lock straight to normal scale after so that it doesn't look messed up..
			ko_art.scale = _ko_base_scale
			ko_art.position = _ko_base_pos
			_ko_active = false
			
func trigger_ko_art(source: String = "GORU") -> void:
	print("KO! Source: ", source)
	if not ko_art:
		return
	
	_ko_base_pos = ko_art.position
	ko_art.pivot_offset = ko_art.scale * 0.5
	ko_art.visible = true
	_ko_frame_count = 0
	_ko_active = true
					
func _on_attack_landed(side: String) -> void:
	if player.is_dead:
		return

	var larp_dodge := player.has_method("is_dodging_fast") and bool(player.is_dodging_fast())
	var safe_lane := "RIGHT" if side == "LEFT" else "LEFT"
	var safe_by_lane : bool = (not boss.is_raining_punches) and (player.current_lane == safe_lane)

	if larp_dodge or safe_by_lane:
		print("CLEAN DODGE!")
		if boss.has_method("on_player_dodged"):
			boss.on_player_dodged(side)
	else:
		print("HIT!")
		if player.has_method("play_hurt_reaction"):
			player.play_hurt_reaction()
			
func _on_player_health_changed(current_hp: int, max_hp: int) -> void:
	if player_hp_bar:
		player_hp_bar.max_value = max_hp
		player_hp_bar.value = current_hp
		
func _on_player_died() -> void:
	print("GORU DEFEATED")
	if boss and boss.has_method("set_player_dead"):
		boss.set_player_dead(true)
	# calls the function when goru dies
	trigger_ko_art("GORU")
	
	# wait for a sercond to display ko art
	await get_tree().create_timer(game_over_delay).timeout
	if game_over_menu:
		game_over_menu.visible = true # menu only visible after one second
		
func _on_multi_punch_load_started() -> void:
	if multi_punch_prompt:
		multi_punch_prompt.text = "> many punches incoming!! dodge both ways rapidly!!!"
		multi_punch_prompt.visible = true
	if load_charge_bar:
		load_charge_bar.value = 0.0
		load_charge_bar.visible = true
		
func _on_multi_punch_load_progress(larp_progress: float) -> void:
	if load_charge_bar:
		load_charge_bar.value = larp_progress
		
func _on_multi_punch_load_finished() -> void:
	if multi_punch_prompt:
		multi_punch_prompt.visible = false
	if load_charge_bar:
		load_charge_bar.visible = false		
		
func _on_punch_landed(_side: String) -> void:
	var amt := rain_shake_amount if boss.get("is_raining_punches") else punch_shake_amount
	add_punch_shake(amt)	
	
func add_punch_shake(amount: float = -1.0) -> void:
	var amt := punch_shake_amount if amount < 0.0 else amount
	_shake_strength = maxf(_shake_strength, amt)
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M and boss and boss.has_method("start_multi_punch_load"):
			boss.start_multi_punch_load()
			
func _on_boss_health_changed(current_hp: int, max_hp: int) -> void:
	if boss_hp_bar:
		boss_hp_bar.max_value = max_hp
		boss_hp_bar.value = current_hp
		
func _on_boss_died() -> void:
	print("KNIFEY DIED!!")
	if player:
		player.is_dead = true
	trigger_ko_art("KNIFEY")	
	await get_tree().create_timer(game_over_delay).timeout
	if game_over_menu:
		$HUD/UI/GameOverMenu/TitleLabel.text = "you win!!"
		game_over_menu.visible = true
	
func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)
		
		
	
