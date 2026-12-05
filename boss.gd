extends Node2D

const KNIFE_LOAD_TEX := preload("res://kitchen_knife_load-removebg-preview.png")
const KNIFE_HIT_BOD_TEX := preload("res://kitchen_knife_hit_bod-removebg-preview.png")
const BOSS_DODGED_TEX := preload("res://punch_right_dodge-removebg-preview.png")
const BOSS_DODGE_LEFT_TEX := preload("res://punch_dodge_left-removebg-preview.png")
const PUNCH_NORMAL_TEX := preload("res://punch-removebg-preview.png")

signal telegraph_started(side: String) # "LEFT" or "RIGHT"
signal attack_landed(side: String)    # runs when the telegraph window ends

@export var punch_offscreen_distance: float = 1000.0 # till where teh punch flys
@export var punch_fly_time: float = 1.0 # for how much the punch stays 

@export var start_cooldown_duration: float = 0.65 # the cooldown duration at the first punch
@export var min_cooldown_duration: float = 0.22 # the cooldown duration of the last punch till where the cooldown decreases ( it decreases till 15th punch and stays the same after that).

@export var min_telegraph_lead_time: float = 0.25 # telegraph appears earlier (lot of time to dodge)
@export var max_telegraph_lead_time: float = 0.50 # t5he telegraph appears more later (closer to the punch time)
@export var punches_for_full_progression: int = 12 # after how many punches will the lead time start reducing

@export var cooldown_duration: float = 0.65
@export var telegraphs_enabled: bool = true
@export var turn_offset: float = 25.0
@export var turn_tilt_deg: float = 10.0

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

@export var fist_ghost_interval: float = 0.02
@export var fist_ghost_lifetime: float = 0.14
@export var fist_ghost_color: Color = Color(1.0, 0.75, 0.0, 0.55)

@onready var punch_fist: Sprite2D = $PunchFist
@onready var body_visual: CanvasItem = get_node_or_null("Sprite2D")
@onready var telegraph_left: CanvasItem = get_node_or_null("TelegraphLeft")
@onready var telegraph_right: CanvasItem = get_node_or_null("TelegraphRight")

var _fist_ghost_timer: float = 0.0
var _fist_dashing: bool = false
var state: String = "IDLE" # "IDLE", "TELEGRAPH", "STRIKE"
var attack_side: String = "NONE" # "LEFT", "RIGHT", "NONE"
var _timer: float = 0.0
var is_player_dead: bool = false
var _body_base_pos: Vector2
var _body_base_rot: float 
var _punches_thrown: int = 0
var _base_cooldown: float = 0.65

func _ready() -> void:
	randomize()
	if body_visual:
		_body_base_pos = body_visual.position
		_body_base_rot = body_visual.rotation_degrees
	_hide_telegraphs()
	_enter_cooldown(0.8)
	_base_cooldown = cooldown_duration
	
func _get_current_cooldown() -> float:
	return lerpf(start_cooldown_duration, min_cooldown_duration, _get_progression())
	
func _get_progression() -> float:
	if punches_for_full_progression <= 0:
		return 1.0
	return clampf((_punches_thrown) / float(punches_for_full_progression), 0.0 , 1.0)
	
func _get_telegraph_lead_time() -> float:
	# linearly shifts 0.50 secs to 0.32 as progfression goes from 0.0 -> 1.0
	return lerpf(max_telegraph_lead_time, min_telegraph_lead_time, _get_progression())
	
func _face_attack_side(side: String) -> void:
	pass
	
func _reset_body_facing() -> void:
	pass

func _process(delta: float) -> void:
	if is_player_dead:
		return

	_update_fist_ghosts(delta)
	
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

func _start_telegraph() -> void:
	attack_side = "LEFT" if randi() % 2 == 0 else "RIGHT"
	state = "TELEGRAPH"
	_timer = _get_telegraph_lead_time()
	
	print("PUNCH #", _punches_thrown + 1, " | LEAD:", _timer, " | NEXT CD:", _get_current_cooldown())

	_hide_telegraphs()
	if telegraphs_enabled:
		if attack_side == "LEFT" and telegraph_left:
			telegraph_left.visible = true
		elif attack_side == "RIGHT" and telegraph_right:
			telegraph_right.visible = true
			
	_face_attack_side(attack_side)

	if body_visual:
		if body_visual is Sprite2D:
			(body_visual as Sprite2D).texture = KNIFE_LOAD_TEX
		body_visual.modulate = Color.WHITE
		
	_reset_punch_fist()
	telegraph_started.emit(attack_side)

var _fist_tween: Tween

func _execute_strike() -> void:
	_punches_thrown += 1
	state = "STRIKE"
	_timer = punch_out_time + punch_fly_time + 0.05
	_hide_telegraphs()
	_face_attack_side(attack_side)

	if body_visual:
		if body_visual is Sprite2D:
			(body_visual as Sprite2D).texture = KNIFE_HIT_BOD_TEX
		body_visual.modulate = Color.WHITE
		
	_launch_punch_fist(attack_side)
	attack_landed.emit(attack_side)

func _enter_cooldown(wait_time: float) -> void:
	state = "IDLE"
	attack_side = "NONE"
	_timer = wait_time 
	_hide_telegraphs()
	_reset_punch_fist()
	_reset_body_facing()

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
		
func set_player_dead(dead: bool) -> void:
	is_player_dead = true
	if is_player_dead:
		state = "IDLE"
		attack_side = "NONE"
		_timer = 99999999.0
		_hide_telegraphs()
		_reset_punch_fist()
	
		
	
	
	
	
	
	
	
	
	
	
		
