extends Node2D

const WOBBLE_SHADER: Shader = preload("res://scripts/wobble_button.gdshader")
const IMPACT_BURST_SCRIPT := preload("res://scripts/impact_burst.gd")
const FLOATING_TEXT_SCRIPT := preload("res://scripts/floating_text.gd")
const RAIN_CHARTS: Array = [
	# Rain #1 (replace with your recorded array)
	[
		{"t": 0.30, "side": "LEFT"},
		{"t": 0.65, "side": "RIGHT"},
		{"t": 1.00, "side": "LEFT"},
	],
	# Rain #2 (replace with your recorded array)
	[
		{"t": 0.25, "side": "RIGHT"},
		{"t": 0.50, "side": "RIGHT"},
		{"t": 0.85, "side": "LEFT"},
	],
	# Rain #3 (replace with your recorded array)
	[
		{"t": 0.20, "side": "LEFT"},
		{"t": 0.40, "side": "RIGHT"},
		{"t": 0.60, "side": "LEFT"},
		{"t": 0.80, "side": "RIGHT"},
	],
]

@onready var boss: Node2D = $Boss
@onready var player: Node2D = $Player
@onready var player_hp_bar: ProgressBar = $HUD/UI/PlayerHPBar
@onready var load_charge_bar: ProgressBar = $HUD/UI/LoadChargeBar
@onready var multi_punch_prompt: Label = $HUD/UI/MultiPunchPrompt
@onready var boss_hp_bar: ProgressBar = $HUD/UI/BossHPBar
@onready var game_over_menu: Control = $HUD/UI/GameOverMenu
@onready var ko_art: TextureRect = $HUD/UI/KOArt
@onready var retry_button: Button = $HUD/UI/GameOverMenu/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/RetryButton
@onready var main_menu_button: Button = $HUD/UI/GameOverMenu/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/MainMenuButton
@onready var kosfx: AudioStreamPlayer = $KOSFX
@onready var end_title: Label = $HUD/UI/GameOverMenu/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/TitleLabel
@onready var end_subtitle: Label = $HUD/UI/GameOverMenu/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SubTitleLabel
@onready var end_stats: Label = $HUD/UI/GameOverMenu/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/StatsLabel
@onready var end_dimmer: ColorRect = $HUD/UI/GameOverMenu/Dimmer
@onready var retry_button_ref: Button = $HUD/UI/GameOverMenu/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/RetryButton
@onready var perfect_label: Label = $HUD/PerfectLabel
@onready var camera: Camera2D = get_node_or_null("Camera2D")
@onready var fight_bgm: AudioStreamPlayer = $FightBGM

@export var ko_pop_scale: Vector2 = Vector2(1.18, 1.18)
@export var ko_pop_frames: int = 3 # those snappy arcade-like frames before punching on

@export var punch_shake_amount: float = 9.0
@export var shake_multiplier: float = 1.0 # 0 = no shake, 1 = full
@export var rain_shake_amount: float = 5.5
@export var punch_shake_decay: float = 38.0

@export var perfect_window_ms: int = 120
@export var perfect_slowmo_scale: float = 0.35
@export var perfect_slowmo_duration: float = 0.45
@export var _dodges_landed: int = 0
@export var main_menu_scene: String = "res://scenes/main_menu.tscn"
@export var game_over_delay: float = 1.0 # a second buffer for ko art showcase

@export var near_miss_zoom: Vector2 = Vector2(1.08, 1.08)
@export var zoom_in_time: float = 0.08
@export var zoom_out_time: float = 0.16

@export var charge_max_zoom: Vector2 =  Vector2(1.32, 1.32)
@export var punch_zoom_out: Vector2 = Vector2(0.40, 0.40)
@export var punch_zoom_out_time: float = 2.0
@export var zoom_return_time: float = 0.45
@export var snap_to_base_time: float = 0.10      
@export var zoom_out_slow_power: float = 2.0

@export var recorded_rain_chart: bool = false

var _run_start_msec: int = 0
var _ko_active: bool = false
var _ko_frame_count: int = 0
var _ko_base_pos =  Vector2.ZERO
var _ko_base_scale =  Vector2.ONE
var _shake_strength: float = 0.0
var _base_pos: Vector2 = Vector2.ZERO
var slowmo_active: bool = false
var _perfect_tween: Tween
var _base_zoom: Vector2 = Vector2.ONE
var _zoom_tween: Tween
var _charge_tween: Tween
var _last_boss_hp: int = 0
var _recorded_chart: Array[Dictionary] = []
var _chart_idx: int = 0
var _rain_elapsed: float = 0.0
var _active_rain_chart: Array = []



func _ready() -> void:
	if boss.has_signal("punch_rain_started"):
		boss.punch_rain_started.connect(_on_punch_rain_started)
		
	if boss:
		_last_boss_hp = boss.hp
	if camera:
		
		_base_zoom = camera.zoom
		camera.anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
		camera.position = Vector2(640.0, 360.0)
		
	if boss.has_signal("punch_rain_progress"):
		boss.punch_rain_progress.connect(_on_punch_rain_progress)
	if boss.has_signal("punch_rain_ended"):
		boss.punch_rain_ended.connect(_on_punch_rain_ended)
	
	perfect_label.resized.connect(func() -> void: perfect_label.pivot_offset = perfect_label.size * 0.5)
	_run_start_msec = Time.get_ticks_msec()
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
	
	_apply_wobbline(retry_button)
	_apply_wobbline(retry_button_ref)
	_apply_wobbline(main_menu_button)
	
	if boss_hp_bar:
		boss_hp_bar.visible = true
		boss_hp_bar.max_value = boss.max_hp
		boss_hp_bar.value = boss.hp
	
	if player_hp_bar:
		player_hp_bar.max_value =  player.max_hp
		player_hp_bar.value = player.hp
		
func _process(delta: float) -> void:
	_update_rain_chart(delta)
	if load_charge_bar and boss and not bool(boss.get("is_multi_punch_loading")):
		load_charge_bar.visible = false
	if _shake_strength > 0.0:
		_shake_strength = maxf(_shake_strength - punch_shake_decay * delta, 0.0)
		var shake_offset := Vector2(
			randf_range(-_shake_strength, _shake_strength),
			randf_range(-_shake_strength, _shake_strength)
		)
		if camera:
			camera.offset = shake_offset
		else:
			position = _base_pos + shake_offset	
	else:
		if camera:
			camera.offset = Vector2.ZERO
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
	if kosfx and kosfx.stream:
		kosfx.play()
		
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
		
	# check parry first
	var parried: bool = (not boss.is_raining_punches) and player.has_method("is_parrying") and bool(player.is_parrying())
	if parried:
		player.on_parry_succes()
		if boss.has_method("on_parried"):
			boss.on_parried
		_trigger_parry_juice()
		return
		
		_dodges_landed += 1

	var larp_dodge := player.has_method("is_dodging_fast") and bool(player.is_dodging_fast())
	var safe_lane := "RIGHT" if side == "LEFT" else "LEFT"
	var safe_by_lane : bool = (not boss.is_raining_punches) and (player.current_lane == safe_lane)
	
	if larp_dodge or safe_by_lane:
		if boss.has_method("on_player_dodged"):
			boss.on_player_dodged(side)
	else:
		player.take_damage(1)
		
		# spawn starburst at contact point (nudged slightly toward the punch side)
		var side_offset := Vector2(-35.0, -40.0) if side == "LEFT" else Vector2(35.0, -40.0)
		_spawn_impact_burst(player.global_position + side_offset, Color(1.0, 0.35, 0.2))
		_spawn_floating_text(player.global_position + Vector2(0.0, -90.0), "-1 HP", Color(1.0, 0.28, 0.28), 42)
		
func _trigger_parry_juice() -> void:
	var clash_pos: Vector2 = player.global_position.lerp(boss.global_position, 0.45)
	_spawn_impact_burst(clash_pos, Color(0.55, 0.95, 1.0)) # bright electric blue
	_spawn_floating_text(player.global_position + Vector2(0.0, -110.0), "PARRY!", Color(0.55, 0.95, 1.0), 56)
	
	if has_method("add_punch_shake"):
		add_punch_shake(14.0)
		
	# 65 ms hit-stop only when slow-mo not alr running
	if not get("slowmo_active"):
		Engine.time_scale = 0.05
		await get_tree().create_timer(0.065, true, false, true).timeout
		if not get("slowmo_active"):
			Engine.time_scale = 1.0
			
func _on_player_health_changed(current_hp: int, max_hp: int) -> void:
	if player_hp_bar:
		player_hp_bar.max_value = max_hp
		player_hp_bar.value = current_hp
		
func _on_player_died() -> void:
	await get_tree().create_timer(game_over_delay).timeout
	_show_end_screen(false)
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
		
	var progressive_zoom := _base_zoom.lerp(charge_max_zoom, clampf(larp_progress, 0.0, 1.0))
	_set_camera_zoom_instant_or_tween(progressive_zoom, 0.0)
	
func _on_multi_punch_load_finished() -> void:
	if multi_punch_prompt:
		multi_punch_prompt.visible = false
	if load_charge_bar:
		load_charge_bar.visible = false		
		
		_set_camera_zoom_instant_or_tween(
			_base_zoom,
			snap_to_base_time,
			Tween.TRANS_EXPO,
			Tween.EASE_OUT
		)
		
func _on_punch_rain_progress(progress: float) -> void:
	if _charge_tween and _charge_tween.is_valid() and _charge_tween.is_running():
		return
	
	var start_zoom := charge_max_zoom
	var clamped := clampf(progress, 0.0, 1.0)
	var slow_t := pow(clamped, zoom_out_slow_power)
	var target_zoom := _base_zoom.lerp(punch_zoom_out, slow_t)
	_set_camera_zoom_instant_or_tween(target_zoom, 0.0)
		
func _on_punch_rain_ended() -> void:
	if recorded_rain_chart:
		print("\n=== COPY THIS INTO RAIN_CHARTS  ===")
		print(JSON.stringify(_recorded_chart), ", ")
		print("=======================================\n")

	_set_camera_zoom_instant_or_tween(
		_base_zoom,
		zoom_return_time,
		Tween.TRANS_QUAD,
		Tween.EASE_OUT
	)

func _on_punch_landed(_side: String) -> void:
	var amt := (rain_shake_amount if boss.get("is_raining_punches") else punch_shake_amount) * shake_multiplier
	add_punch_shake(amt)	
	
func add_punch_shake(amount: float = -1.0) -> void:
	var amt := punch_shake_amount if amount < 0.0 else amount
	_shake_strength = maxf(_shake_strength, amt)
			
func _on_boss_health_changed(current_hp: int, max_hp: int) -> void:
	if boss_hp_bar:
		boss_hp_bar.max_value = max_hp
		boss_hp_bar.value = current_hp
		
		# only trigger if knifey loses HP (not on scene start)
	if current_hp < _last_boss_hp:
		var dmg := _last_boss_hp - current_hp
		_spawn_impact_burst(boss.global_position + Vector2(0.0, -20.0), Color(1.0, 0.92, 0.25))
		_spawn_floating_text(boss.global_position + Vector2(0.0, -110.0), "-%d" % dmg, Color(1.0, 0.9, 0.25), 54)
	
	_last_boss_hp = current_hp
		
func _on_boss_died() -> void:
	await get_tree().create_timer(game_over_delay).timeout
	_show_end_screen(true)
	print("KNIFEY DIED!!")
	if player:
		player.is_dead = true
	trigger_ko_art("KNIFEY")	
	await get_tree().create_timer(game_over_delay).timeout

	
func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)
	
func _show_end_screen(won: bool) -> void:
	var t := (Time.get_ticks_msec() - _run_start_msec) / 1000.0
	var time_str : String = "%d:%02d" % [int(t) / 60, int(t) % 60]		
	if won:
		end_title.text = "you win!!"
		end_title.add_theme_color_override("font_color", Color("#ffbf00"))
		end_subtitle.text = "knifey died cause he couldn't spread the butter to the edges :/"
		end_dimmer.color = Color(0.1, 0.35, 0.05, 0.55)
		retry_button.text = "dodge again??"
		end_stats.text = "survived: %s\ndodges: %d\nHP left: %d/%d" % [time_str, _dodges_landed, player.hp, player.max_hp]
	else:
		end_title.text = "game over!!"
		end_title.add_theme_color_override("font_color", Color("#ffbf00"))
		end_subtitle.text = "knifey got you!! goru is toast ://"
		end_dimmer.color = Color(0.34, 0, 0, 0.55)
		retry_button.text = "retry?"
		end_stats.text = "survived: %s\ndodges: %d\nknifey HP left: %d" % [time_str, _dodges_landed, boss.hp]
	game_over_menu.visible = true
	
func _trigger_perfect_dodge() -> void:
	perfect_label.visible = true
	perfect_label.modulate.a = 1.0
	perfect_label.scale  = Vector2(1.6, 1.6)
	perfect_label.rotation_degrees = randf_range(-4.0, 4.0)
	if _perfect_tween and _perfect_tween.is_valid():
		_perfect_tween.kill()
	_perfect_tween = create_tween()
	_perfect_tween.set_ignore_time_scale(true)
	_perfect_tween.set_parallel(true)
	_perfect_tween.tween_property(perfect_label, "scale", Vector2.ONE, 0.18)\
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_perfect_tween.tween_property(perfect_label, "modulate:a", 0.0, 0.3).set_delay(0.15)
	_perfect_tween.finished.connect(func() -> void: perfect_label.visible = false)
			
	if slowmo_active:
		return
	slowmo_active = true
	Engine.time_scale = perfect_slowmo_scale
	
	# zoom in for perfect dodge (slight)
	if camera:
		if _zoom_tween and _zoom_tween.is_valid():
			_zoom_tween.kill()
		_zoom_tween = create_tween()
		_zoom_tween.set_ignore_time_scale(true)
		_zoom_tween.set_parallel(true)
		_zoom_tween.tween_property(camera, "zoom", _base_zoom * near_miss_zoom, zoom_in_time)\
				.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	
	await get_tree().create_timer(perfect_slowmo_duration, true, false, true).timeout
	Engine.time_scale = 1.0 
	slowmo_active = false
		
	if camera:
		if _zoom_tween and _zoom_tween.is_valid():
			_zoom_tween.kill()
		_zoom_tween = create_tween()
		_zoom_tween.set_ignore_time_scale(true)
		_zoom_tween.set_parallel(true)
		_zoom_tween.tween_property(camera, "zoom", _base_zoom, zoom_out_time)\
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				
func _set_camera_zoom_instant_or_tween(
	target_zoom: Vector2,
	duration: float = 0.0,
	trans: Tween.TransitionType = Tween.TRANS_QUAD,
	ease_type: Tween.EaseType = Tween.EASE_OUT
) -> void:
	if camera == null:
		return
	if _charge_tween and _charge_tween.is_valid():
		_charge_tween.kill()

	if duration <= 0.0:
		camera.zoom = target_zoom
		return

	_charge_tween = create_tween()
	_charge_tween.set_ignore_time_scale(true)
	_charge_tween.tween_property(camera, "zoom", target_zoom, duration)\
		.set_trans(trans).set_ease(ease_type)
		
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
	
func _spawn_impact_burst(world_pos: Vector2, color: Color = Color(1.0, 0.92, 0.25)) -> void:
	var burst := Node2D.new()
	burst.set_script(IMPACT_BURST_SCRIPT)
	burst.fill_color = color
	burst.global_position = world_pos
	add_child(burst)
	
func _spawn_floating_text(world_pos: Vector2, text: String, color: Color, font_size: int = 44) -> void:
	var ft := Node2D.new()
	ft.global_position = world_pos
	ft.set_script(FLOATING_TEXT_SCRIPT)
	add_child(ft)
	ft.setup(text, color, font_size)

func _on_punch_rain_started(_duration: float) -> void:
	_rain_elapsed = 0.0
	_chart_idx = 0
	
	if recorded_rain_chart:
		_recorded_chart.clear()
		print(">> RECORDING RAIN CHART: Tap Left/Right (orA/D) to the beat!")
		return
		
	if RAIN_CHARTS.is_empty():
		_active_rain_chart = []
		return
		
	var phase: int = boss.get_rain_phase_index() if boss.has_method("get_rain_phase_index") else 0
	_active_rain_chart = RAIN_CHARTS[phase % RAIN_CHARTS.size()]
	
func _update_rain_chart(delta: float) -> void:
	if boss == null or not bool(boss.get("is_raining_punches")):
		return

	_rain_elapsed += delta
	if recorded_rain_chart or _active_rain_chart.is_empty():
		return

	while _chart_idx < _active_rain_chart.size() and _rain_elapsed >= float(_active_rain_chart[_chart_idx]["t"]):
		var side: String = str(_active_rain_chart[_chart_idx]["side"])
		_chart_idx += 1
		if boss.has_method("trigger_charted_rain_punch"):
			boss.trigger_charted_rain_punch(side)

func _unhandled_input(event: InputEvent) -> void:
	if not recorded_rain_chart:
		return
	if boss == null or not bool(boss.get("is_raining_punches")):
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var t := snappedf(_rain_elapsed, 0.001)
		if event.keycode == KEY_LEFT or event.keycode == KEY_A:
			_recorded_chart.append({"t": t, "side": "LEFT"})
			print("LEFT @ ", t)
		elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
			_recorded_chart.append({"t": t, "side": "RIGHT"})
			print("RIGHT @ ", t)

	
	
	
