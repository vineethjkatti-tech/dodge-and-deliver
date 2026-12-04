extends Node2D

@onready var boss: Node2D = $Boss
@onready var player: Node2D = $Player
@onready var player_hp_bar: ProgressBar = $HUD/UI/PlayerHPBar
@onready var ko_art: TextureRect = $HUD/KOArt

@export var ko_pop_scale: Vector2 = Vector2(1.18, 1.18)
@export var ko_pop_frames: int = 3 # thosae snappy arcade-like frames before punching on

var _ko_active: bool = false
var _ko_frame_count: int = 0
var _ko_base_pos =  Vector2.ZERO
var _ko_base_scale =  Vector2.ONE


func _ready() -> void:
	if ko_art:
		_ko_base_pos = ko_art.position
		_ko_base_scale = ko_art.scale
		ko_art.pivot_offset = ko_art.size * 0.5
		ko_art.visible = false
		
	boss.attack_landed.connect(_on_attack_landed)
	player.health_changed.connect(_on_player_health_changed)
	player.player_died.connect(_on_player_died)
	
	if player_hp_bar:
		player_hp_bar.max_value =  player.max_hp
		player_hp_bar.value = player.hp
		
func _process(delta: float) -> void:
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
	
	var safe_lane := "RIGHT" if side == "LEFT" else "LEFT"
	if player.current_lane == safe_lane:
		print("CLEAN DODGE!")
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
