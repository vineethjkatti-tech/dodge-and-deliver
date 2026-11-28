extends Node2D

const KNIFE_LOAD_TEX := preload("res://kitchen_knife_load-removebg-preview.png")
const KNIFE_HIT_BOD_TEX := preload("res://kitchen_knife_hit_bod-removebg-preview.png")

signal telegraph_started(side: String) # "LEFT" or "RIGHT"
signal attack_landed(side: String)    # runs when the telegraph window ends

@export var telegraph_duration: float = 0.70
@export var cooldown_duration: float = 0.65
@export var idle_color: Color = Color(0.93, 0.39, 0.23)     # #ED643A
@export var telegraph_color: Color = Color(1.0, 0.75, 0.0) # #FFBF00
@export var strike_color: Color = Color(0.99, 0.94, 0.94)    # #FCEFEF
@export var punch_offset_x: float = 220.0
@export var punch_travel_time: float = 0.09
@export var punch_hold_time: float = 0.10

@onready var punch_fist: Sprite2D = $PunchFist
@onready var body_visual: CanvasItem = get_node_or_null("Sprite2D")
@onready var telegraph_left: CanvasItem = get_node_or_null("TelegraphLeft")
@onready var telegraph_right: CanvasItem = get_node_or_null("TelegraphRight")

var state: String = "IDLE" # "IDLE", "TELEGRAPH", "STRIKE"
var attack_side: String = "NONE" # "LEFT", "RIGHT", "NONE"
var _timer: float = 0.0

func _ready() -> void:
	randomize()
	_hide_telegraphs()
	_enter_cooldown(0.8)

func _process(delta: float) -> void:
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
			_enter_cooldown(cooldown_duration)

func _start_telegraph() -> void:
	attack_side = "LEFT" if randi() % 2 == 0 else "RIGHT"
	state = "TELEGRAPH"
	_timer = telegraph_duration

	_hide_telegraphs()
	if attack_side == "LEFT" and telegraph_left:
		telegraph_left.visible = true
	elif attack_side == "RIGHT" and telegraph_right:
		telegraph_right.visible = true

	if body_visual:
		body_visual.modulate = telegraph_color
		
	_reset_punch_fist()
	telegraph_started.emit(attack_side)

var _fist_tween: Tween

func _execute_strike() -> void:
	state = "STRIKE"
	_timer = punch_travel_time + punch_hold_time + 0.08
	_hide_telegraphs()

	if body_visual:
		(body_visual as Sprite2D).texture = KNIFE_HIT_BOD_TEX
		body_visual.modulate = strike_color
		
	_launch_punch_fist(attack_side)
	attack_landed.emit(attack_side)

func _enter_cooldown(wait_time: float) -> void:
	state = "IDLE"
	attack_side = "NONE"
	_timer = wait_time
	_hide_telegraphs()
	
func _reset_punch_fist() -> void:
	if _fist_tween and _fist_tween.is_valid():
		_fist_tween.kill()
	if punch_fist:
		punch_fist.visible = true
		punch_fist.position = Vector2.ZERO

	if body_visual:
		body_visual.modulate = idle_color

func _hide_telegraphs() -> void:
	if telegraph_left:
		telegraph_left.visible = false
	if telegraph_right:
		telegraph_right.visible = false
		
func _launch_punch_fist(side: String) -> void:
	if punch_fist == null:
		return
		
	if _fist_tween and _fist_tween.is_valid():
		_fist_tween.kill()
		
	var dir_sign := -1.0 if side == "LEFT" else 1.0
	punch_fist.visible = true
	punch_fist.position = Vector2.ZERO
	punch_fist.flip_h = (side == "LEFT")
	
	_fist_tween = create_tween()
	_fist_tween.tween_property(punch_fist, "position:x", dir_sign * punch_offset_x, punch_travel_time)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_fist_tween.tween_interval(punch_hold_time)
	
	
	
	
	
	
	
	
	
	
	
		
