extends Node2D

const WOBBLE_SHADER: Shader = preload("res://scripts/wobble_button.gdshader")
const IMPACT_BURST_SCRIPT := preload("res://scripts/impact_burst.gd")
const FLOATING_TEXT_SCRIPT := preload("res://scripts/floating_text.gd")
const RAIN_CHARTS: Array = [
	# Rain #1 (36 taps — alternating left/right stream)
	[{"side":"LEFT","t":0.217},{"side":"RIGHT","t":0.4},{"side":"LEFT","t":0.533},{"side":"RIGHT","t":0.633},{"side":"LEFT","t":0.733},{"side":"RIGHT","t":0.817},{"side":"LEFT","t":0.9},{"side":"RIGHT","t":0.983},{"side":"LEFT","t":1.067},{"side":"RIGHT","t":1.167},{"side":"LEFT","t":1.233},{"side":"RIGHT","t":1.333},{"side":"LEFT","t":1.4},{"side":"RIGHT","t":1.5},{"side":"LEFT","t":1.783},{"side":"RIGHT","t":1.917},{"side":"LEFT","t":2.1},{"side":"RIGHT","t":2.25},{"side":"LEFT","t":2.4},{"side":"RIGHT","t":2.617},{"side":"LEFT","t":2.767},{"side":"RIGHT","t":2.983},{"side":"LEFT","t":3.117},{"side":"RIGHT","t":3.317},{"side":"LEFT","t":3.5},{"side":"RIGHT","t":3.683},{"side":"LEFT","t":3.833},{"side":"RIGHT","t":4.05},{"side":"LEFT","t":4.183},{"side":"RIGHT","t":4.333},{"side":"LEFT","t":4.516},{"side":"RIGHT","t":4.683},{"side":"LEFT","t":4.866},{"side":"RIGHT","t":5.033},{"side":"LEFT","t":5.233},{"side":"RIGHT","t":5.4}],
	# Rain #2 (47 taps — fast alternating opener into RIGHT/LEFT streaks)
	[{"side":"RIGHT","t":0.017},{"side":"LEFT","t":0.15},{"side":"RIGHT","t":0.2},{"side":"LEFT","t":0.317},{"side":"RIGHT","t":0.4},{"side":"LEFT","t":0.517},{"side":"RIGHT","t":0.6},{"side":"LEFT","t":0.7},{"side":"RIGHT","t":0.783},{"side":"LEFT","t":0.883},{"side":"RIGHT","t":0.967},{"side":"LEFT","t":1.067},{"side":"RIGHT","t":1.167},{"side":"LEFT","t":1.25},{"side":"RIGHT","t":1.35},{"side":"LEFT","t":1.433},{"side":"RIGHT","t":1.517},{"side":"LEFT","t":1.617},{"side":"RIGHT","t":1.733},{"side":"LEFT","t":1.8},{"side":"RIGHT","t":1.883},{"side":"LEFT","t":1.983},{"side":"RIGHT","t":2.05},{"side":"LEFT","t":2.183},{"side":"RIGHT","t":2.233},{"side":"LEFT","t":2.35},{"side":"RIGHT","t":2.4},{"side":"RIGHT","t":2.567},{"side":"RIGHT","t":2.717},{"side":"RIGHT","t":2.817},{"side":"RIGHT","t":2.967},{"side":"RIGHT","t":3.117},{"side":"RIGHT","t":3.25},{"side":"RIGHT","t":3.383},{"side":"RIGHT","t":3.533},{"side":"RIGHT","t":3.683},{"side":"RIGHT","t":3.817},{"side":"LEFT","t":3.95},{"side":"LEFT","t":4.133},{"side":"LEFT","t":4.416},{"side":"LEFT","t":4.583},{"side":"LEFT","t":4.716},{"side":"LEFT","t":4.883},{"side":"LEFT","t":5.033},{"side":"LEFT","t":5.216},{"side":"LEFT","t":5.366},{"side":"RIGHT","t":5.483}],
	# Rain #3 (30 taps — RIGHT block, LEFT block, then alternating finish)
	[{"side":"RIGHT","t":0.083},{"side":"RIGHT","t":0.283},{"side":"RIGHT","t":0.467},{"side":"RIGHT","t":0.65},{"side":"RIGHT","t":0.85},{"side":"RIGHT","t":1.017},{"side":"RIGHT","t":1.217},{"side":"RIGHT","t":1.417},{"side":"LEFT","t":1.617},{"side":"LEFT","t":1.783},{"side":"LEFT","t":1.95},{"side":"LEFT","t":2.133},{"side":"LEFT","t":2.3},{"side":"LEFT","t":2.483},{"side":"LEFT","t":2.683},{"side":"LEFT","t":2.867},{"side":"LEFT","t":3.05},{"side":"RIGHT","t":3.183},{"side":"LEFT","t":3.367},{"side":"RIGHT","t":3.533},{"side":"LEFT","t":3.7},{"side":"RIGHT","t":3.9},{"side":"LEFT","t":4.083},{"side":"RIGHT","t":4.283},{"side":"LEFT","t":4.433},{"side":"RIGHT","t":4.633},{"side":"LEFT","t":4.8},{"side":"RIGHT","t":5.016},{"side":"LEFT","t":5.233},{"side":"RIGHT","t":5.416}],
]
const SONG_CHART: Array = [
	{"t": 2.484, "side": "RIGHT"}, {"t": 3.781, "side": "LEFT"}, {"t": 5.311, "side": "RIGHT"}, {"t": 6.893, "side": "LEFT"},
	{"t": 8.23, "side": "RIGHT"}, {"t": 9.757, "side": "LEFT"}, {"t": 11.208, "side": "RIGHT"}, {"t": 12.828, "side": "LEFT"},
	{"t": 13.158, "side": "RIGHT"}, {"t": 13.549, "side": "LEFT"}, {"t": 13.908, "side": "RIGHT"}, {"t": 14.294, "side": "LEFT"},
	{"t": 14.666, "side": "RIGHT"}, {"t": 15.041, "side": "LEFT"}, {"t": 15.376, "side": "RIGHT"}, {"t": 15.746, "side": "LEFT"},
	{"t": 16.114, "side": "LEFT"}, {"t": 16.448, "side": "RIGHT"}, {"t": 16.807, "side": "RIGHT"}, {"t": 17.197, "side": "LEFT"},
	{"t": 17.548, "side": "LEFT"}, {"t": 17.907, "side": "RIGHT"}, {"t": 18.223, "side": "RIGHT"}, {"t": 18.297, "side": "RIGHT"},
	{"t": 18.705, "side": "LEFT"}, {"t": 19.06, "side": "RIGHT"}, {"t": 19.463, "side": "LEFT"}, {"t": 19.822, "side": "LEFT"},
	{"t": 20.195, "side": "RIGHT"}, {"t": 20.58, "side": "LEFT"}, {"t": 20.958, "side": "RIGHT"}, {"t": 21.347, "side": "RIGHT"},
	{"t": 21.751, "side": "LEFT"}, {"t": 22.091, "side": "RIGHT"}, {"t": 22.514, "side": "LEFT"}, {"t": 22.868, "side": "RIGHT"},
	{"t": 23.243, "side": "LEFT"}, {"t": 23.298, "side": "RIGHT"}, {"t": 23.411, "side": "LEFT"}, {"t": 23.483, "side": "RIGHT"},
	{"t": 23.542, "side": "LEFT"}, {"t": 23.561, "side": "RIGHT"}, {"t": 23.666, "side": "LEFT"}, {"t": 23.709, "side": "RIGHT"},
	{"t": 23.762, "side": "LEFT"}, {"t": 23.8, "side": "RIGHT"}, {"t": 23.913, "side": "LEFT"}, {"t": 23.944, "side": "RIGHT"},
	{"t": 24.009, "side": "LEFT"}, {"t": 24.044, "side": "RIGHT"}, {"t": 24.133, "side": "LEFT"}, {"t": 24.264, "side": "LEFT"},
	{"t": 24.38, "side": "LEFT"}, {"t": 24.511, "side": "LEFT"}, {"t": 24.711, "side": "LEFT"}, {"t": 25.082, "side": "RIGHT"},
	{"t": 25.529, "side": "LEFT"}, {"t": 25.907, "side": "RIGHT"}, {"t": 26.258, "side": "LEFT"}, {"t": 26.629, "side": "RIGHT"},
	{"t": 27.001, "side": "LEFT"}, {"t": 27.358, "side": "RIGHT"}, {"t": 27.726, "side": "LEFT"}, {"t": 28.08, "side": "LEFT"},
	{"t": 28.431, "side": "RIGHT"}, {"t": 28.783, "side": "RIGHT"}, {"t": 29.161, "side": "LEFT"}, {"t": 29.548, "side": "LEFT"},
	{"t": 29.927, "side": "RIGHT"}, {"t": 30.35, "side": "RIGHT"}, {"t": 30.725, "side": "LEFT"}, {"t": 31.147, "side": "RIGHT"},
	{"t": 31.54, "side": "LEFT"}, {"t": 31.895, "side": "RIGHT"}, {"t": 32.247, "side": "RIGHT"}, {"t": 32.582, "side": "RIGHT"},
	{"t": 32.952, "side": "LEFT"}, {"t": 33.291, "side": "LEFT"}, {"t": 33.698, "side": "RIGHT"}, {"t": 34.093, "side": "LEFT"},
	{"t": 34.498, "side": "RIGHT"}, {"t": 34.867, "side": "LEFT"}, {"t": 35.244, "side": "RIGHT"}, {"t": 35.429, "side": "LEFT"},
	{"t": 35.578, "side": "RIGHT"}, {"t": 35.765, "side": "LEFT"}, {"t": 35.912, "side": "RIGHT"}, {"t": 36.115, "side": "LEFT"},
	{"t": 36.263, "side": "RIGHT"}, {"t": 36.466, "side": "LEFT"}, {"t": 36.6, "side": "RIGHT"}, {"t": 36.809, "side": "LEFT"},
	{"t": 37.108, "side": "LEFT"}, {"t": 37.31, "side": "LEFT"}, {"t": 37.476, "side": "LEFT"}, {"t": 37.715, "side": "RIGHT"},
	{"t": 37.775, "side": "LEFT"}, {"t": 37.926, "side": "LEFT"}, {"t": 38.181, "side": "LEFT"}, {"t": 38.364, "side": "RIGHT"},
	{"t": 38.551, "side": "LEFT"}, {"t": 38.701, "side": "RIGHT"}, {"t": 38.875, "side": "LEFT"}, {"t": 39.041, "side": "RIGHT"},
	{"t": 39.278, "side": "LEFT"}, {"t": 39.412, "side": "RIGHT"}, {"t": 39.598, "side": "LEFT"}, {"t": 39.762, "side": "RIGHT"},
	{"t": 39.947, "side": "RIGHT"}, {"t": 40.036, "side": "RIGHT"}, {"t": 40.451, "side": "RIGHT"}, {"t": 40.808, "side": "RIGHT"},
	{"t": 41.232, "side": "RIGHT"}, {"t": 41.61, "side": "RIGHT"}, {"t": 42.013, "side": "RIGHT"}, {"t": 42.367, "side": "RIGHT"},
	{"t": 42.664, "side": "LEFT"}, {"t": 43.078, "side": "LEFT"}, {"t": 43.501, "side": "LEFT"}, {"t": 43.91, "side": "LEFT"},
	{"t": 44.264, "side": "RIGHT"}, {"t": 44.625, "side": "RIGHT"}, {"t": 45.029, "side": "RIGHT"}, {"t": 45.363, "side": "RIGHT"},
	{"t": 45.713, "side": "LEFT"}, {"t": 45.959, "side": "LEFT"}, {"t": 46.109, "side": "LEFT"}, {"t": 46.532, "side": "LEFT"},
	{"t": 46.744, "side": "LEFT"}, {"t": 46.91, "side": "LEFT"}, {"t": 47.095, "side": "LEFT"}, {"t": 47.332, "side": "LEFT"},
	{"t": 47.394, "side": "RIGHT"}, {"t": 47.579, "side": "RIGHT"}, {"t": 47.763, "side": "RIGHT"}, {"t": 47.931, "side": "RIGHT"},
	{"t": 48.099, "side": "RIGHT"}, {"t": 48.265, "side": "RIGHT"}, {"t": 48.433, "side": "RIGHT"}, {"t": 48.564, "side": "RIGHT"},
	{"t": 48.732, "side": "LEFT"}, {"t": 49.083, "side": "RIGHT"}, {"t": 49.547, "side": "LEFT"}, {"t": 49.626, "side": "RIGHT"},
	{"t": 49.812, "side": "LEFT"}, {"t": 49.881, "side": "RIGHT"}, {"t": 50.05, "side": "LEFT"}, {"t": 50.18, "side": "RIGHT"},
	{"t": 50.367, "side": "LEFT"}, {"t": 50.5, "side": "RIGHT"}, {"t": 50.682, "side": "LEFT"}, {"t": 50.831, "side": "RIGHT"},
	{"t": 51.043, "side": "LEFT"}, {"t": 51.184, "side": "RIGHT"}, {"t": 51.377, "side": "LEFT"}, {"t": 51.523, "side": "RIGHT"},
	{"t": 51.822, "side": "LEFT"}, {"t": 51.983, "side": "RIGHT"}, {"t": 52.183, "side": "RIGHT"}, {"t": 52.377, "side": "RIGHT"},
	{"t": 52.564, "side": "RIGHT"}, {"t": 52.749, "side": "RIGHT"}, {"t": 52.915, "side": "RIGHT"}, {"t": 53.083, "side": "RIGHT"},
	{"t": 53.416, "side": "LEFT"}, {"t": 53.586, "side": "RIGHT"}, {"t": 53.777, "side": "LEFT"}, {"t": 53.901, "side": "RIGHT"},
	{"t": 54.111, "side": "LEFT"}, {"t": 54.241, "side": "RIGHT"}, {"t": 54.462, "side": "LEFT"}, {"t": 54.575, "side": "RIGHT"},
	{"t": 54.778, "side": "LEFT"}, {"t": 54.982, "side": "LEFT"}, {"t": 55.167, "side": "LEFT"}, {"t": 55.359, "side": "LEFT"},
	{"t": 55.563, "side": "LEFT"}, {"t": 55.745, "side": "LEFT"}, {"t": 55.931, "side": "LEFT"}, {"t": 56.134, "side": "LEFT"},
	{"t": 56.264, "side": "LEFT"}, {"t": 56.433, "side": "RIGHT"}, {"t": 56.642, "side": "RIGHT"}, {"t": 56.827, "side": "RIGHT"},
	{"t": 57.01, "side": "RIGHT"}, {"t": 57.178, "side": "RIGHT"}, {"t": 57.364, "side": "RIGHT"}, {"t": 57.512, "side": "RIGHT"},
	{"t": 57.681, "side": "RIGHT"}, {"t": 57.864, "side": "LEFT"}, {"t": 58.032, "side": "LEFT"}, {"t": 58.218, "side": "LEFT"},
	{"t": 58.409, "side": "LEFT"}, {"t": 58.595, "side": "LEFT"}, {"t": 58.778, "side": "LEFT"}, {"t": 58.964, "side": "LEFT"},
	{"t": 59.149, "side": "LEFT"}, {"t": 59.341, "side": "RIGHT"}, {"t": 59.409, "side": "LEFT"}, {"t": 59.526, "side": "RIGHT"},
	{"t": 59.597, "side": "LEFT"}, {"t": 59.71, "side": "RIGHT"}, {"t": 59.782, "side": "LEFT"}, {"t": 59.878, "side": "RIGHT"},
	{"t": 59.966, "side": "LEFT"}, {"t": 60.061, "side": "RIGHT"}, {"t": 60.141, "side": "LEFT"}, {"t": 60.249, "side": "RIGHT"},
	{"t": 60.324, "side": "LEFT"}, {"t": 60.415, "side": "RIGHT"}, {"t": 60.528, "side": "LEFT"}, {"t": 60.579, "side": "RIGHT"},
	{"t": 60.696, "side": "LEFT"}, {"t": 60.766, "side": "RIGHT"}, {"t": 60.81, "side": "LEFT"}, {"t": 61.126, "side": "RIGHT"},
	{"t": 61.513, "side": "LEFT"}, {"t": 61.884, "side": "RIGHT"}, {"t": 62.278, "side": "LEFT"}, {"t": 62.461, "side": "LEFT"},
	{"t": 62.646, "side": "LEFT"}, {"t": 62.815, "side": "LEFT"}, {"t": 62.981, "side": "LEFT"}, {"t": 63.132, "side": "LEFT"},
	{"t": 63.315, "side": "LEFT"}, {"t": 63.482, "side": "LEFT"}, {"t": 63.63, "side": "LEFT"}, {"t": 63.817, "side": "RIGHT"},
	{"t": 63.991, "side": "RIGHT"}, {"t": 64.159, "side": "RIGHT"}, {"t": 64.308, "side": "RIGHT"}, {"t": 64.49, "side": "RIGHT"},
	{"t": 64.659, "side": "RIGHT"}, {"t": 64.81, "side": "RIGHT"}, {"t": 64.977, "side": "RIGHT"}, {"t": 65.126, "side": "RIGHT"},
	{"t": 65.268, "side": "LEFT"}, {"t": 65.443, "side": "LEFT"}, {"t": 65.628, "side": "LEFT"}, {"t": 65.793, "side": "LEFT"},
	{"t": 65.942, "side": "LEFT"}, {"t": 66.127, "side": "LEFT"}, {"t": 66.296, "side": "LEFT"}, {"t": 66.446, "side": "LEFT"},
	{"t": 66.612, "side": "LEFT"}, {"t": 66.815, "side": "RIGHT"}, {"t": 67.149, "side": "LEFT"}, {"t": 67.506, "side": "RIGHT"},
	{"t": 67.895, "side": "LEFT"}, {"t": 68.283, "side": "RIGHT"}, {"t": 68.658, "side": "LEFT"}, {"t": 69.029, "side": "RIGHT"},
	{"t": 69.416, "side": "LEFT"}, {"t": 69.775, "side": "RIGHT"}, {"t": 70.165, "side": "LEFT"}, {"t": 70.533, "side": "RIGHT"},
	{"t": 70.891, "side": "LEFT"}, {"t": 71.262, "side": "RIGHT"}, {"t": 71.669, "side": "LEFT"}, {"t": 72.008, "side": "RIGHT"},
	{"t": 72.379, "side": "LEFT"}, {"t": 72.765, "side": "RIGHT"}, {"t": 73.179, "side": "RIGHT"}, {"t": 73.532, "side": "LEFT"},
	{"t": 73.882, "side": "LEFT"}, {"t": 74.217, "side": "RIGHT"}, {"t": 74.594, "side": "LEFT"}, {"t": 74.926, "side": "RIGHT"},
	{"t": 75.317, "side": "LEFT"}, {"t": 75.729, "side": "RIGHT"}, {"t": 75.897, "side": "LEFT"}, {"t": 76.027, "side": "RIGHT"},
	{"t": 76.231, "side": "LEFT"}, {"t": 76.342, "side": "RIGHT"}, {"t": 76.565, "side": "LEFT"}, {"t": 76.694, "side": "RIGHT"},
	{"t": 76.917, "side": "LEFT"}, {"t": 77.029, "side": "RIGHT"}, {"t": 77.267, "side": "LEFT"}, {"t": 77.4, "side": "RIGHT"},
	{"t": 77.61, "side": "LEFT"}, {"t": 77.734, "side": "RIGHT"}, {"t": 77.926, "side": "LEFT"}, {"t": 78.074, "side": "RIGHT"},
	{"t": 78.277, "side": "LEFT"}, {"t": 78.408, "side": "RIGHT"}, {"t": 78.611, "side": "LEFT"}, {"t": 78.763, "side": "RIGHT"},
	{"t": 78.981, "side": "LEFT"}, {"t": 79.13, "side": "RIGHT"}, {"t": 79.342, "side": "LEFT"}, {"t": 79.525, "side": "RIGHT"},
	{"t": 79.728, "side": "LEFT"}, {"t": 79.896, "side": "RIGHT"}, {"t": 80.099, "side": "LEFT"}, {"t": 80.3, "side": "RIGHT"},
	{"t": 80.469, "side": "LEFT"}, {"t": 80.642, "side": "RIGHT"}, {"t": 80.863, "side": "LEFT"}, {"t": 81.047, "side": "RIGHT"},
	{"t": 81.252, "side": "LEFT"}, {"t": 81.443, "side": "RIGHT"}, {"t": 81.61, "side": "LEFT"}, {"t": 81.813, "side": "RIGHT"},
	{"t": 81.978, "side": "LEFT"}, {"t": 82.164, "side": "RIGHT"}, {"t": 82.384, "side": "LEFT"}, {"t": 82.541, "side": "RIGHT"},
	{"t": 82.744, "side": "LEFT"}, {"t": 82.929, "side": "RIGHT"}, {"t": 83.131, "side": "LEFT"}, {"t": 83.316, "side": "RIGHT"},
	{"t": 83.502, "side": "LEFT"}, {"t": 83.676, "side": "RIGHT"}, {"t": 83.914, "side": "LEFT"}, {"t": 84.026, "side": "RIGHT"},
	{"t": 84.361, "side": "LEFT"}, {"t": 84.732, "side": "RIGHT"}, {"t": 85.144, "side": "LEFT"}, {"t": 85.495, "side": "RIGHT"},
	{"t": 85.909, "side": "LEFT"}, {"t": 86.241, "side": "RIGHT"}, {"t": 86.666, "side": "LEFT"}, {"t": 87.017, "side": "RIGHT"},
	{"t": 87.393, "side": "LEFT"}, {"t": 87.711, "side": "RIGHT"}, {"t": 88.134, "side": "RIGHT"}, {"t": 88.477, "side": "LEFT"},
	{"t": 88.845, "side": "LEFT"}, {"t": 89.231, "side": "RIGHT"}, {"t": 89.591, "side": "RIGHT"}, {"t": 89.997, "side": "LEFT"},
	{"t": 90.366, "side": "LEFT"}, {"t": 90.761, "side": "RIGHT"}, {"t": 91.185, "side": "LEFT"}, {"t": 91.563, "side": "RIGHT"},
	{"t": 91.929, "side": "LEFT"}, {"t": 92.281, "side": "RIGHT"}, {"t": 92.642, "side": "LEFT"}, {"t": 93.066, "side": "RIGHT"},
	{"t": 93.417, "side": "RIGHT"}, {"t": 93.777, "side": "LEFT"}, {"t": 94.183, "side": "LEFT"}, {"t": 94.542, "side": "RIGHT"},
	{"t": 94.912, "side": "LEFT"}, {"t": 95.262, "side": "RIGHT"}, {"t": 95.466, "side": "RIGHT"}, {"t": 95.65, "side": "LEFT"},
	{"t": 95.826, "side": "LEFT"}, {"t": 96.025, "side": "LEFT"}, {"t": 96.133, "side": "RIGHT"}, {"t": 96.308, "side": "RIGHT"},
	{"t": 96.476, "side": "LEFT"}, {"t": 96.623, "side": "LEFT"}, {"t": 96.767, "side": "RIGHT"}, {"t": 96.915, "side": "LEFT"},
	{"t": 97.197, "side": "LEFT"}, {"t": 97.214, "side": "RIGHT"}, {"t": 97.477, "side": "LEFT"}, {"t": 97.593, "side": "RIGHT"},
	{"t": 97.811, "side": "LEFT"}, {"t": 97.997, "side": "RIGHT"}, {"t": 98.198, "side": "LEFT"}, {"t": 98.351, "side": "RIGHT"},
	{"t": 98.557, "side": "LEFT"}, {"t": 98.709, "side": "RIGHT"}, {"t": 98.912, "side": "LEFT"}, {"t": 99.076, "side": "RIGHT"},
	{"t": 99.299, "side": "LEFT"}, {"t": 99.431, "side": "RIGHT"}, {"t": 99.651, "side": "LEFT"}, {"t": 99.817, "side": "RIGHT"},
	{"t": 100.159, "side": "RIGHT"}, {"t": 100.492, "side": "LEFT"}, {"t": 100.81, "side": "RIGHT"}, {"t": 101.25, "side": "LEFT"},
	{"t": 101.608, "side": "RIGHT"}, {"t": 102.031, "side": "LEFT"}, {"t": 102.391, "side": "RIGHT"}, {"t": 102.76, "side": "LEFT"},
	{"t": 103.148, "side": "RIGHT"}, {"t": 103.509, "side": "RIGHT"}, {"t": 103.897, "side": "LEFT"}, {"t": 104.284, "side": "RIGHT"},
	{"t": 104.643, "side": "RIGHT"}, {"t": 105.013, "side": "LEFT"}, {"t": 105.416, "side": "LEFT"}, {"t": 105.776, "side": "RIGHT"},
	{"t": 106.182, "side": "LEFT"}, {"t": 106.541, "side": "RIGHT"}, {"t": 106.876, "side": "LEFT"}, {"t": 107.227, "side": "RIGHT"},
	{"t": 107.598, "side": "RIGHT"}, {"t": 108.028, "side": "LEFT"}, {"t": 108.396, "side": "LEFT"}, {"t": 108.785, "side": "RIGHT"},
	{"t": 109.216, "side": "LEFT"},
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
@onready var parry_sfx: AudioStreamPlayer = $ParrySFX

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
@export var _telegraph_lead_time: float = 0.35 

@export var parry_streak_decay: float = 4.0
@export var parry_breather_duration: float = 1.0

var _parry_breather_timer: float = 0.0
var parry_streak: int = 0
var _parry_streak_timer: float = 0.0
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
var _telegraph_idx: int = 0
var _chart_finished: bool = false
var _strike_idx: int = 0
var _rain_elapsed: float = 0.0
var _active_rain_chart: Array = []



func _ready() -> void:
	boss.telegraph_started.connect(_on_boss_telegraph_started)
	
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
	if parry_breather_duration > 0.0:
		_parry_breather_timer = maxf(_parry_breather_timer - delta, 0.0)
	_update_song_chart()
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
			
func _get_song_time() -> float:
	if fight_bgm == null or not fight_bgm.playing:
		return 0.0
	return maxf(
		fight_bgm.get_playback_position()
		+ AudioServer.get_time_since_last_mix()
		- AudioServer.get_output_latency(),
		0.0
	)

func _update_song_chart() -> void:
	if recorded_rain_chart or _chart_finished:
		return
	if fight_bgm == null or not fight_bgm.playing or SONG_CHART.is_empty():
		return

	var song_time: float = _get_song_time()

	# show telegraph early
	while _telegraph_idx < SONG_CHART.size() and song_time >= float(SONG_CHART[_telegraph_idx]["t"]) - _telegraph_lead_time:
		var t_side: String = str(SONG_CHART[_telegraph_idx]["side"])
		_telegraph_idx += 1
		if _parry_breather_timer > 0.0:
			continue
		if boss and boss.has_method("show_charted_telegraph"):
			boss.show_charted_telegraph(t_side)

	# fire punch right on the recorded beat
	while _strike_idx < SONG_CHART.size() and song_time >= float(SONG_CHART[_strike_idx]["t"]):
		var s_side: String = str(SONG_CHART[_strike_idx]["side"])
		_strike_idx += 1
		if _parry_breather_timer > 0.0:
			continue
		if boss and boss.has_method("fire_charted_strike"):
			boss.fire_charted_strike(s_side)

	# win only when the whole song chart is dodged
	if _strike_idx >= SONG_CHART.size():
		_chart_finished = true
		if boss and boss.has_method("take_damage"):
			boss.take_damage(boss.max_hp)
			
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

	if _parry_breather_timer > 0.0:
		return

	# Check parry first
	var parried: bool = (not boss.is_raining_punches) and player.has_method("is_parrying") and bool(player.is_parrying())
	if parried:
		_parry_breather_timer = parry_breather_duration 
		parry_streak += 1
		_parry_streak_timer = parry_streak_decay
		player.on_parry_succes()
		if boss.has_method("_on_parried"):
			boss._on_parried()
		_trigger_parry_juice()
		return

	# Strict lane check only
	var safe_lane := "RIGHT" if side == "LEFT" else "LEFT"
	if player.current_lane == safe_lane:
		_dodges_landed += 1
		if boss.has_method("on_player_dodged"):
			boss.on_player_dodged(side)
	else:
		player.take_damage(1)
		var side_offset := Vector2(-35.0, -40.0) if side == "LEFT" else Vector2(35.0, -40.0)
		_spawn_impact_burst(player.global_position + side_offset, Color(1.0, 0.35, 0.2))
		_spawn_floating_text(player.global_position + Vector2(0.0, -90.0), "-1 HP", Color(1.0, 0.28, 0.28), 42)
		
	if parried:
		parry_streak += 1
		_parry_streak_timer = parry_streak_decay
		player.on_parry_success()
		if boss.has_method("on_parried"):
			boss.on_parried()
		_trigger_parry_juice()
		return
		
func _trigger_parry_juice() -> void:
	var parry_color: Color = _get_parry_color(parry_streak)
	var parry_text: String = "PARRY!" if parry_streak <= 1 else "PARRY x" + str(parry_streak) + "!"
	var text_size: int = 56 if parry_streak <= 1 else 64
	
	_play_parry_sound(parry_streak)
	
	var clash_pos: Vector2 = player.global_position.lerp(boss.global_position, 0.45)
	_spawn_impact_burst(clash_pos, Color(0.55, 0.95, 1.0)) # bright electric blue
	_spawn_floating_text(player.global_position + Vector2(0.0, -110.0), "PARRY!", Color(0.55, 0.95, 1.0), 56)
	_play_parry_sound(parry_streak)
	
	if has_method("add_punch_shake"):
		add_punch_shake(20.0)
		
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
		if _parry_breather_timer > 0.0:
			continue
		if boss.has_method("trigger_charted_rain_punch"):
			boss.trigger_charted_rain_punch(side)

func _unhandled_input(event: InputEvent) -> void:
	if not recorded_rain_chart:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var t := snappedf(_get_song_time(), 0.001)
		if event.keycode == KEY_LEFT or event.keycode == KEY_A:
			_recorded_chart.append({"t": t, "side": "LEFT"})
			print("LEFT @ ", t)
		elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
			_recorded_chart.append({"t": t, "side": "RIGHT"})
			print("RIGHT @ ", t)
		elif event.keycode == KEY_P:
			print("\n=== COPY THIS INTO SONG_CHART ===")
			print("const SONG_CHART: Array = ", JSON.stringify(_recorded_chart))
			print("=================================\n")

func _play_parry_sound(streak: int) -> void:
	if parry_sfx and parry_sfx.stream:
		# streak 1 == 1.0, 2 = 1.12.....
		parry_sfx.pitch_scale = clampf(1.0 + (streak -1) * 0.12, 1.0, 1.6)
		parry_sfx.play()
		
func _get_parry_color(streak: int) -> Color:
	if streak >= 3:
		return Color(1.0, 0.98, 0.92) # white-hot
	elif streak == 2:
		return Color(1.0, 0.75, 0.0) # gold
	return Color(0.55, 0.95, 1.0) # cyan
			
func _on_boss_telegraph_started(side: String) -> void:
	if parry_streak < 2 or boss == null:
		return
	
	var x_nudge := -35.0 if side == "LEFT" else 35.0
	var spark_pos := boss.global_position + Vector2(x_nudge, -40.0)
	
	var spark_color := _get_parry_color(parry_streak)
	
	_spawn_impact_burst(spark_pos, spark_color)
