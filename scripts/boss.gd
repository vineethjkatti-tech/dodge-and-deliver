extends Node2D

const KNIFE_LOAD_TEX := preload("res://art/knifey/kitchen_knife_load-removebg-preview.png")
const KNIFE_HIT_BOD_TEX := preload("res://art/knifey/kitchen_knife_load-removebg-preview.png")
const BOSS_DODGED_TEX := preload("res://art/fist/punch_right_dodge-removebg-preview.png")
const BOSS_DODGE_LEFT_TEX := preload("res://art/fist/punch_dodge_left-removebg-preview.png")
const BOSS_DEAD_TEX := preload("res://art/knifey/knifey_death.png")
const PUNCH_NORMAL_TEX := preload("res://art/fist/punch-removebg-preview.png")
const KINFE_LOAD_FRAMES: Array[Texture2D] = [
	preload("res://hit_bod_anim/kitchen knife_hit_bod_1_0000-Photoroom.png"),
	preload("res://hit_bod_anim/kitchen knife_hit_bod_2_0000-Photoroom.png"),
	preload("res://hit_bod_anim/kitchen knife_hit_bod_3_0000-Photoroom.png"),
	preload("res://hit_bod_anim/kitchen knife_hit_bod_4_0000-Photoroom.png"),
	preload("res://hit_bod_anim/kitchen knife_hit_bod_5_0000-Photoroom.png"),
]

signal multi_punch_load_started()
signal multi_punch_load_progress(progress: float) # 0.0 -> 1.0 progress
signal multi_punch_load_finished()
signal telegraph_started(side: String) # "LEFT" or "RIGHT"
signal attack_landed(side: String)    # runs when the telegraph window ends
signal punch_rain_started(duration: float)
signal punch_rain_ended()
signal punch_launched(side: String)
signal boss_health_changed(current_hp: int, max_hp: int)
signal boss_died()
signal punch_rain_progress(progress: float) # 0.0 -> 1.0 across the rain


@export var load_frame_time: float = 0.5
@export var multi_punch_load_duration: float = 0.5
@export var rain_duration: float = 5.5
@export var rain_punch_interval =  0.15

@export var punch_offscreen_distance: float = 1000.0 # till where teh punch flys
@export var punch_fly_time: float = 1.0 # for how much the punch stays 

@export var start_cooldown_duration: float = 0.65 # the cooldown duration at the first punch
@export var min_cooldown_duration: float = 0.22 # the cooldown duration of the last punch till where the cooldown decreases ( it decreases till 15th punch and stays the same after that).

@export var min_telegraph_lead_time: float = 0.25 # telegraph appears earlier (lot of time to dodge)
@export var max_telegraph_lead_time: float = 0.50 # t5he telegraph appears more later (closer to the punch time)
@export var punches_for_full_progression: int = 12 # after how many punches will the lead time start reducing

@export var cooldown_duration: float = 0.65 
@export var telegraphs_enabled: bool = true

@export var idle_color: Color = Color(0.93, 0.39, 0.23)     # #ED643A
@export var telegraph_color: Color = Color(1.0, 0.75, 0.0) # #FFBF00
@export var strike_color: Color = Color(0.99, 0.94, 0.94)    # #FCEFEF

@export var punch_offset_x: float = 480.0
@export var punch_travel_time: float = 0.09

@export var punch_screen_distance: float = 420.0
@export var punch_out_time: float = 0.18
@export var punch_hold_time: float = 0.08
@export var punch_back_time: float = 0.14
@export var fist_base_scale: Vector2 = Vector2(1.0, 1.0)
@export var fist_lunge_scale: Vector2 = Vector2(1.35, 1.35)

# afterimage variables for fist
@export var fist_ghost_interval: float = 0.02
@export var fist_ghost_lifetime: float = 0.14
@export var fist_ghost_color: Color = Color(1.0, 0.75, 0.0, 0.55)

@export var load_frame_scale_mult: float = 0.70
@export var multi_punch_every_n_punches: int = 12

@export var max_hp: int = 4
@export var multi_punches_till_full_progression: int = 4
@export var dead_sprite_scale: float = 1.0
@export var dead_sprite_offset: Vector2 = Vector2.ZERO

@export var parry_stagger_duration: float = 1.15

@export var use_rhythm_rain: bool = true
@export var use_full_song_chart: bool = false

# scene nodes
@onready var punch_fist: Sprite2D = $PunchFist
@onready var body_visual: CanvasItem = get_node_or_null("Sprite2D")
@onready var telegraph_left: CanvasItem = get_node_or_null("TelegraphLeft")
@onready var telegraph_right: CanvasItem = get_node_or_null("TelegraphRight")
@onready var punch_sfx: AudioStreamPlayer = $PunchSFX
@onready var charge_sfx: AudioStreamPlayer = $ChargeSFX

# "_" are used so that these variables appear first while typing for ease!!
var _fist_ghost_timer: float = 0.0
var _fist_dashing: bool = false
var state: String = "IDLE" # "IDLE", "TELEGRAPH", "STRIKE"
var attack_side: String = "NONE" # "LEFT", "RIGHT", "NONE"
var _timer: float = 0.0
var is_player_dead: bool = false
var _body_base_pos: Vector2  # used to reset the body poition to normal (Vector2) in functions that change this property
var _body_base_rot: float  # used to reset the rotation of body
var _punches_thrown: int = 0 # variable used to print the number of punches thrown every moment or so
var _base_cooldown: float = 0.65 # used to reset the pucnehs to original cooldown rate
var is_multi_punch_loading: bool = false 
var _multi_punch_load_timer: float = 0.0
var _load_anim_active: bool = false
var _load_frame_idx: int = 0
var _load_frame_timer: float = 0.0 
var is_raining_punches: bool = false
var _rain_timer: float = 0.0
var _rain_punch_timer: float = 0.0
var _body_base_scale: Vector2 = Vector2.ONE
var hp: int = 4
var _is_dead: bool = false
var _multi_punches_completed: int = 0

func _ready() -> void:
	randomize()
	hp = max_hp
	_is_dead = false
	_multi_punches_completed = 0
	if body_visual:
		_body_base_pos = body_visual.position
		_body_base_rot = body_visual.rotation_degrees
		_body_base_scale = body_visual.scale
	_hide_telegraphs()
	_enter_cooldown(0.8)
	_base_cooldown = cooldown_duration
	boss_health_changed.emit(hp, max_hp)
	
# helper functions that inturn 'help' other functions by printing some value---

# helper func for printing the linear reduction for each punch 	
func _get_current_cooldown() -> float:
	return lerpf(start_cooldown_duration, min_cooldown_duration, _get_progression())

# helper function to give progression number for every punch ( the progression is used to linearly increase the punch element)
func _get_progression() -> float:
	if multi_punches_till_full_progression <= 0:
		return 1.0
	return clampf(float(_multi_punches_completed) / float(multi_punches_till_full_progression ), 0.0 , 1.0)
	
# helper func to print the lead time for every punch telegraph	
func _get_telegraph_lead_time() -> float:
	# linearly shifts 0.50 secs to 0.32 as progfression goes from 0.0 -> 1.0
	return lerpf(max_telegraph_lead_time, min_telegraph_lead_time, _get_progression())
	
#------------------------------------------------------------------------------

# this function runs 60 times a second and renews all values 60 times a second!!
func _process(delta: float) -> void:
	if is_multi_punch_loading:
		_update_load_sequence(delta)
		_multi_punch_load_timer -= delta
		var larp_elapsed := multi_punch_load_duration - maxf(_multi_punch_load_timer, 0.0)
		var larp_progress := clampf(larp_elapsed / maxf(multi_punch_load_duration, 0.001), 0.0, 1.0)
		multi_punch_load_progress.emit(larp_progress)

		if _multi_punch_load_timer <= 0.0:
			is_multi_punch_loading = false
			stop_load_sequence()
			if body_visual:
				body_visual.scale = _body_base_scale
			_load_anim_active = false
			multi_punch_load_finished.emit()
			start_punch_rain()
		return

	_update_fist_ghosts(delta)
	_update_load_sequence(delta)

	if is_player_dead or _is_dead:
		return

	if use_full_song_chart:
		return

		var rain_elapsed := maxf(rain_duration, 0.001) - maxf(_rain_timer, 0.0)
		var rain_prog := clampf(rain_elapsed / maxf(rain_duration, 0.001), 0.0, 1.0)
		punch_rain_progress.emit(rain_prog)

		# Fallback random timer ONLY if use_rhythm_rain is turned OFF
		if not use_rhythm_rain:
			_rain_punch_timer -= delta
			if _rain_punch_timer <= 0.0 and _rain_timer > 0.0:
				_rain_punch_timer = float(rain_punch_interval)
				_fire_single_rain_punch()

		if _rain_timer <= 0.0:
			stop_punch_rain()
			_multi_punches_completed += 1
			take_damage(1)
			if not _is_dead:
				_enter_cooldown(_get_current_cooldown())
		return

	if state == "IDLE":
		_timer -= delta
		if _timer <= 0.0:
			_start_telegraph()
	elif state == "TELEGRAPH":
		_timer -= delta
		if _timer <= 0.0:
			_execute_strike()
	elif state == "STRIKE":
		_timer -= delta
		if _timer <= 0.0:
			_enter_cooldown(_get_current_cooldown())
	elif state == "STAGERRED":
		_timer -= delta
		if _timer <= 0.0:
			if body_visual:
				body_visual.rotation_degrees = _body_base_rot
				body_visual.modulate = Color.WHITE
			_enter_cooldown(_get_current_cooldown())
			
# function to dislay the punch telegraphs
func _start_telegraph() -> void:
	attack_side = "LEFT" if randi() % 2 == 0 else "RIGHT"
	state = "TELEGRAPH"
	_timer = _get_telegraph_lead_time()
	
	print("PUNCH #", _punches_thrown + 1, " | LEAD:", _timer, " | NEXT CD:", _get_current_cooldown())

	_hide_telegraphs()
	# only the telegraph of the dir of punch coming is active, other one is made invisible
	if telegraphs_enabled:
		if attack_side == "LEFT" and telegraph_left:
			telegraph_left.visible = true
		elif attack_side == "RIGHT" and telegraph_right:
			telegraph_right.visible = true
		
	# change the sprite to load sprite 
	if body_visual:
		if body_visual is Sprite2D:
			(body_visual as Sprite2D).texture = KNIFE_LOAD_TEX
			body_visual.scale = _body_base_scale
		body_visual.modulate = Color.WHITE
		
	start_load_sequence()	
	_reset_punch_fist()
	telegraph_started.emit(attack_side) # telegraph is emitted or displayed on the attack side

var _fist_tween: Tween

# this function determines the attack side 
func _execute_strike() -> void:
	stop_load_sequence()
	_punches_thrown += 1
	state = "STRIKE"
	_timer = punch_out_time + punch_fly_time + 0.05
	_hide_telegraphs()

	if body_visual:
		if body_visual is Sprite2D:
			(body_visual as Sprite2D).texture = KNIFE_HIT_BOD_TEX
			body_visual.scale = _body_base_scale
		body_visual.modulate = Color.WHITE
		
	_launch_punch_fist(attack_side)
	attack_landed.emit(attack_side)
	
	if multi_punch_every_n_punches > 0 and _punches_thrown % multi_punch_every_n_punches == 0:
		start_multi_punch_load()
	
func start_load_sequence() -> void:
	_load_anim_active = true
	_load_frame_idx = 0
	_load_frame_timer = load_frame_time
	_apply_load_frames(0)
	
func stop_load_sequence() -> void:
	_load_anim_active = false
	
	
func _update_load_sequence(delta: float) -> void:
	if not _load_anim_active:
		return
	_load_frame_timer -= delta
	if _load_frame_timer <= 0.0:
		_load_frame_timer = load_frame_time
		_load_frame_idx = min(_load_frame_idx + 1, KINFE_LOAD_FRAMES.size() - 1)
		_apply_load_frames(_load_frame_idx)
		if _load_frame_idx >= KINFE_LOAD_FRAMES.size() - 1:
			_load_anim_active = false # holds on frame 5 until strike finishes
			
func _apply_load_frames(larp_idx: int) -> void:
	if body_visual is Sprite2D and larp_idx >= 0 and larp_idx < KINFE_LOAD_FRAMES.size():
		(body_visual as Sprite2D).texture = KINFE_LOAD_FRAMES[larp_idx]
		body_visual.scale = _body_base_scale * load_frame_scale_mult
		body_visual.modulate = Color.WHITE

func start_multi_punch_load() -> void:
	if charge_sfx and charge_sfx.stream:
		charge_sfx.play()
		
	is_multi_punch_loading = true
	_multi_punch_load_timer = multi_punch_load_duration
	_hide_telegraphs()
	start_load_sequence()
	multi_punch_load_progress.emit(0.0)
	multi_punch_load_started.emit()
	
func start_punch_rain(duration: float = -1.0) -> void:
	if is_player_dead:
		return
	if duration > 0.0:
		rain_duration = duration
	is_raining_punches = true
	_rain_timer = rain_duration
	_rain_punch_timer = 0.0
	_hide_telegraphs()
	punch_rain_progress.emit(0.0)
	punch_rain_started.emit(_rain_timer)
	
func stop_punch_rain() -> void:
	if not is_raining_punches:
		return
	is_raining_punches = false
	_rain_timer = 0.0
	_reset_punch_fist()
	punch_rain_ended.emit()
	
func _enter_cooldown(wait_time: float) -> void:
	stop_load_sequence()
	state = "IDLE"
	attack_side = "NONE"
	_timer = wait_time 
	_hide_telegraphs()
	_reset_punch_fist()

	if body_visual:
		body_visual.modulate = Color.WHITE

func _reset_punch_fist() -> void:
	_fist_dashing = false 
	if _fist_tween and _fist_tween.is_valid():
		_fist_tween.kill()
	if punch_fist:
		punch_fist.visible = false
		punch_fist.position = Vector2.ZERO
		punch_fist.scale = fist_base_scale

func _hide_telegraphs() -> void:
	if telegraph_left:
		telegraph_left.visible = false
	if telegraph_right:
		telegraph_right.visible = false
		
func _launch_punch_fist(side: String) -> void:
	if punch_sfx and punch_sfx.stream:
		punch_sfx.pitch_scale = randf_range(0.9, 1.15)
		punch_sfx.play()
		
	if punch_fist == null:
		return
		
	_reset_punch_fist()
	
	var dir_sign := -1.0 if side == "LEFT" else 1.0
	var start_x: float = global_position.x
	var offscreen_x: float = start_x + (dir_sign * punch_offscreen_distance)
	
	punch_fist.visible = true
	punch_fist.global_position = global_position
	punch_fist.scale = fist_base_scale
	punch_fist.flip_h = (side == "LEFT")
	punch_fist.texture = PUNCH_NORMAL_TEX
	
	_fist_dashing = true
	_fist_ghost_timer = 0.0
	_spawn_fist_afterimage()
	punch_launched.emit(side)
	
	_fist_tween = create_tween()
	# shoot out + grow for the punch
	_fist_tween.set_parallel(true)
	_fist_tween.tween_property(punch_fist, "global_position:x", offscreen_x, punch_fly_time)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_fist_tween.tween_property(punch_fist, "scale", fist_lunge_scale, punch_out_time)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
				
	_fist_tween.finished.connect(func() -> void:
		_fist_dashing = false
		if punch_fist:
			punch_fist.visible = false
			punch_fist.position = Vector2.ZERO
			punch_fist.scale = fist_base_scale
	)
	
# called by main.gd if goru dodges succesfully	
func on_player_dodged(attack_direction: String) -> void:
	pass
				
func _update_fist_ghosts(delta: float) -> void:
	if not _fist_dashing or punch_fist == null or not punch_fist.visible:
		return
		
	_fist_ghost_timer -= delta
	if _fist_ghost_timer <= 0.0:
		_fist_ghost_timer = fist_ghost_interval
		_spawn_fist_afterimage()
			
func _spawn_fist_afterimage() -> void:
	if punch_fist == null or punch_fist.texture == null:
		return
		
	var ghost := Sprite2D.new()
	ghost.texture = punch_fist.texture
	ghost.flip_h = punch_fist.flip_h
	ghost.flip_v = punch_fist.flip_v
	ghost.centered = punch_fist.centered
	ghost.offset = punch_fist.offset
	ghost.scale = punch_fist.scale
	ghost.modulate = punch_fist.modulate
	
	var parent_space := get_tree().current_scene if get_tree().current_scene else get_parent()
	parent_space.add_child(ghost)
	ghost.global_position = punch_fist.global_position
	ghost.global_rotation = punch_fist.global_rotation
	
	var fade := ghost.create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, fist_ghost_lifetime)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade.finished.connect(ghost.queue_free)
	
func play_dodged_sprite() -> void:
	if body_visual and body_visual is Sprite2D:
		(body_visual as Sprite2D).texture = BOSS_DODGED_TEX
		body_visual.modulate = Color.WHITE
		
func set_player_dead(_dead: bool) -> void:
	is_player_dead = _dead
	if is_player_dead:
		is_multi_punch_loading = false
		is_raining_punches = false
		state = "IDLE"
		attack_side = "NONE"
		_timer = 99999999.0
		_hide_telegraphs()
		_reset_punch_fist()
		
func take_damage(larp_amount: int = 1) -> void:
	if _is_dead:
		return
		
	hp = max(hp - larp_amount, 0)
	boss_health_changed.emit(hp, max_hp)
	
	if hp <= 0:
		_is_dead = true
		is_multi_punch_loading = false
		is_raining_punches = false
		state = "IDLE"
		attack_side = "NONE"
		_timer = 99999999999.0
		_hide_telegraphs()
		_reset_punch_fist()
				
		if body_visual is Sprite2D:
			(body_visual as Sprite2D).texture = BOSS_DEAD_TEX
			body_visual.position = _body_base_pos + dead_sprite_offset
			body_visual.scale = _body_base_scale * dead_sprite_scale
			body_visual.modulate = Color.WHITE
		
		boss_died.emit()
		
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed and not event.is_echo():
		if event.keycode == KEY_M:
			start_multi_punch_load()
	if event is InputEventKey and event.is_pressed and not event.is_echo():
		if event.keycode == KEY_K:
			take_damage(max_hp)
	
func _on_parried() -> void:
	state = "STAGERRED"
	attack_side = "NONE"
	_timer = parry_stagger_duration
	_hide_telegraphs()
	_reset_punch_fist()

	if body_visual:
		body_visual.rotation_degrees = _body_base_rot - 14.0
		body_visual.modulate = Color(2.0, 2.0, 2.0)
		var t := create_tween()
		t.set_ignore_time_scale(true)
		t.set_parallel(true)
		t.tween_property(body_visual, "modulate", Color.WHITE, 0.25)
		t.tween_property(body_visual, "rotation_degrees", _body_base_rot, 0.35)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		
func get_rain_phase_index() -> int:
	return _multi_punches_completed
	
func _fire_single_rain_punch(forced_side: String = "") -> void:
	attack_side = forced_side if forced_side != "" else("LEFT" if randi() % 2 == 0 else "RIGHT")
	state = "STRIKE"
	if body_visual is Sprite2D:
		(body_visual as Sprite2D).texture = KNIFE_HIT_BOD_TEX
	if body_visual:
		body_visual.modulate = Color.WHITE
	_launch_punch_fist(attack_side)
	attack_landed.emit(attack_side)
		
func trigger_charted_rain_punch(side: String) -> void:
	if not use_rhythm_rain:
		return
	if is_player_dead or _is_dead or not is_raining_punches:
		return
	if _rain_timer <= 0.0:
		return
	_fire_single_rain_punch(side)

func show_charted_telegraph(side: String) -> void:
	if is_player_dead or _is_dead:
		return
	attack_side = side
	state = "TELEGRAPH"
	_hide_telegraphs()
	if telegraphs_enabled:
		if side == "LEFT" and telegraph_left:
			telegraph_left.visible = true
		elif side == "RIGHT" and telegraph_right:
			telegraph_right.visible = true
	if body_visual is Sprite2D:
		(body_visual as Sprite2D).texture = KNIFE_LOAD_TEX
		body_visual.modulate = Color.WHITE
		body_visual.scale = _body_base_scale
		
func fire_charted_strike(side: String) -> void:
	if is_player_dead or _is_dead:
		return
	attack_side = side
	state = "STRIKE"
	_hide_telegraphs()
	if body_visual is Sprite2D:
		(body_visual as Sprite2D).texture = KNIFE_HIT_BOD_TEX
		body_visual.scale = _body_base_scale
		body_visual.modulate = Color.WHITE
	_launch_punch_fist(side)
	attack_landed.emit(side)
	

		
	
	
	
	
	
	
	
	
	
		
