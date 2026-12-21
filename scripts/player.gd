extends Node2D

signal dodged(direction: String) # Emits "LEFT" or "RIGHT"
signal health_changed(current_hp: int, max_hp: int)
signal player_died

const GORU_IDLE_TEX := preload("res://art/goru/goru-Photoroom (1).png")
const GORU_STAGGER_TEX := preload("res://art/goru/goru_subdued-Photoroom.png")
const GORU_DEAD_TEX := preload("res://art/goru/goru_defeated-Photoroom (1).png")

@export var parry_window: float = 0.20 
@export var parry_cooldown: float = 0.55 # prevents spamming 😈

@export var max_hp: int = 12
@export var stagger_return_time: float = 0.4

@export var center_x: float = 640.0
@export var left_edge_x: float = 120.0
@export var right_edge_x: float = 1160.0
@export var use_viewport_edges: bool = false
@export var edge_padding: float = 120.0

@export var dodge_offset: float = 160.0
@export var dash_duration: float = 0.08
@export var hold_time: float = 0.14
@export var return_duration: float = 0.10
@export var ghost_lifetime: float = 0.18
@export var ghost_color: Color = Color(0.34, 0.0, 0.015, 0.6)

@export var ghost_y_offset: float = 0.
@export var ghost_base_alpha: float = 0.75
@export var ghost_count: int = 8
@export var ghost_trail_spread: float = 0.85

@export var fast_dodge_window: float = 0.22
@export var rain_duration: float = 5.5
@export var rain_punch_interval: float = 0.15

@onready var sprite: Sprite2D = $Sprite2D
@onready var dash_sfx: AudioStreamPlayer = $DashSFX
@onready var hurt_sfx: AudioStreamPlayer = $HurtSFX
@onready var hit_burst: GPUParticles2D = $HitBurst

var current_lane: String = "CENTER" # "LEFT", "CENTER", or "RIGHT"
var active_tween: Tween
var _is_staggered: bool = false
var _stagger_timer: float = 0.0
var hp: int = 12
var is_dead: bool = false
var _fast_dodge_timer: float = 0.0
var last_dodge_msec: int = 0
var _parry_timer: float =0.0
var _parry_cooldown_timer: float = 0.0
var _base_scale: Vector2 = Vector2.ONE

func _ready() -> void:
	if sprite:
		_base_scale = sprite.scale
	hp = max_hp
	is_dead = false
	if use_viewport_edges:
		var vp_width: float = get_viewport_rect().size.x
		center_x = vp_width * 0.5
		left_edge_x = edge_padding
		right_edge_x = vp_width - edge_padding

	position.x = center_x
	rotation_degrees = 0.0
	if sprite:
		sprite.texture = GORU_IDLE_TEX
		sprite.modulate = Color.WHITE
	health_changed.emit(hp, max_hp)


func _process(delta: float) -> void:
	if _fast_dodge_timer > 0.0:
		_fast_dodge_timer = maxf(_fast_dodge_timer - delta, 0.0)
	
	if _parry_cooldown_timer > 0.0:
		_parry_cooldown_timer = max(_parry_cooldown_timer - delta, 0.0)
		
	if _parry_timer > 0.0:
		_parry_timer -= delta
		if parry_cooldown <= 0.0 and not _is_staggered and not is_dead:
			if sprite:
				sprite.modulate = Color.WHITE
				sprite.scale = _base_scale
				
	if is_dead:
		return
		
	if _is_staggered:
		_stagger_timer -= delta
		if _stagger_timer <= 0.0:
			_end_stagger()


func play_hurt_reaction(amount: int = 1) -> void:
	if hurt_sfx and hurt_sfx.stream:
		hurt_sfx.play()
	take_damage(amount)
	if is_dead:
		return
		
	if active_tween and active_tween.is_valid():
		active_tween.kill()

	_is_staggered = true
	_stagger_timer = stagger_return_time
	current_lane = "CENTER"
	rotation_degrees = 0.0
	position.x = center_x

	if sprite:
		sprite.texture = GORU_STAGGER_TEX
		sprite.modulate = Color.WHITE


func _end_stagger() -> void:
	if is_dead:
		return
	_is_staggered = false
	if sprite:
		sprite.texture = GORU_IDLE_TEX
		sprite.modulate = Color.WHITE


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dodge-left"):
		dodge("LEFT")
	elif event.is_action_pressed("dodge-right"):
		dodge("RIGHT")
	elif event.is_action_pressed("parry"):
		try_parry()

func _die() -> void:
	is_dead = true
	_is_staggered = false
	if sprite:
		sprite.texture = GORU_DEAD_TEX
		sprite.modulate = Color.WHITE
	player_died.emit()
	
func is_dodging_fast() -> bool:
	return not is_dead and not _is_staggered and _fast_dodge_timer > 0.0	
	
func dodge(direction: String) -> void:
	if dash_sfx and dash_sfx.stream:
		dash_sfx.pitch_scale = randf_range(0.95, 1.05)
		dash_sfx.play()
	
	
	if is_dead or _is_staggered:
		return

	_fast_dodge_timer = fast_dodge_window
	last_dodge_msec = Time.get_ticks_msec()

	var start_x: float = global_position.x
	current_lane = direction
	rotation_degrees = 0.0

	var target_x := center_x
	if direction == "LEFT":
		target_x = left_edge_x
	elif direction == "RIGHT":
		target_x = right_edge_x

	if active_tween and active_tween.is_valid():
		active_tween.kill()

	_spawn_dash_trail(start_x, target_x)

	active_tween = create_tween()
	active_tween.tween_property(self, "position:x", target_x, dash_duration)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	active_tween.tween_interval(hold_time)
	active_tween.tween_property(self, "position:x", center_x, return_duration)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	active_tween.finished.connect(func() -> void:
		current_lane = "CENTER"
	)
	dodged.emit(direction)
	
func take_damage(amount: int = 1) -> void:
	if is_dead:
		return
	
	hp = max(hp - amount, 0)
	health_changed.emit(hp, max_hp)
	
	hit_burst.restart()
	
	if active_tween and active_tween.is_valid():
		active_tween.kill()
	
	_is_staggered = false
	current_lane = "CENTER"
	rotation_degrees = 0.0
	position.x = center_x
	
	if hp <= 0:
		_die()
		return
		
	_is_staggered = true
	_stagger_timer = stagger_return_time
	if sprite:
		sprite.texture = GORU_STAGGER_TEX
		sprite.modulate = Color.WHITE

func _spawn_dash_trail(from_x: float, to_x: float) -> void:
	if sprite == null or sprite.texture == null:
		return

	var end_trail_x: float = lerpf(from_x, to_x, ghost_trail_spread)

	for i in range(ghost_count):
		var larp: float = float(i) / float(max(ghost_count - 1, 1))
		var ghost_x: float = lerpf(from_x, end_trail_x, larp)

		var ghost := Sprite2D.new()
		ghost.texture = sprite.texture
		ghost.hframes = sprite.hframes
		ghost.vframes = sprite.vframes
		ghost.frame = sprite.frame
		ghost.region_enabled = sprite.region_enabled
		ghost.region_rect = sprite.region_rect
		ghost.flip_h = sprite.flip_h
		ghost.flip_v = sprite.flip_v
		ghost.centered = sprite.centered
		ghost.offset = sprite.offset
		ghost.scale = sprite.scale
		ghost.z_index = sprite.z_index 

		var husshusshuss := ghost_color
		husshusshuss.a *= lerpf(0.35, 1.0, larp)
		ghost.modulate = husshusshuss

		get_tree().current_scene.add_child(ghost)
		ghost.global_position = Vector2(ghost_x, sprite.global_position.y + ghost_y_offset)

		var larp_tween := ghost.create_tween()
		larp_tween.tween_interval(larp * 0.04)
		larp_tween.tween_property(ghost, "modulate:a", 0.0, ghost_lifetime)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		larp_tween.finished.connect(ghost.queue_free)
		
func try_parry() -> void:
	if is_dead:
		return
		
	if _is_staggered:
		_is_staggered = false
		_stagger_timer = 0.0
	
	_parry_timer = parry_window
	_parry_cooldown_timer = parry_cooldown
	
	# visual cue so the user can see the parry window is active
	if sprite:
		sprite.modulate = Color(1.25, 1.35, 1.8)
		sprite.scale = _base_scale * 1.08
		
func is_parrying() -> bool:
	return _parry_timer > 0.0 and not _is_staggered and not is_dead
	
func on_parry_succes() -> void:
	_parry_timer = 0.0
	_parry_cooldown_timer = 0.12
	
	if sprite:
		sprite.modulate = Color(2.0, 2.0, 2.0)
		sprite.scale = _base_scale * 1.18
		var t := create_tween()
		t.set_ignore_time_scale(true)
		t.set_parallel(true)
		t.tween_property(sprite, "modualte", Color.WHITE, 0.14)
		t.tween_property(sprite, "scale", _base_scale, 0.14)
	
