extends Node2D

@export var spikes: int = 10
@export var inner_radius: float = 28.0
@export var outer_radius: float = 78.0
@export var fill_color: Color = Color(1.0, 0.92, 0.25, 1.0)
@export var outline_color: Color = Color(0.34, 0.0, 0.015, 1.0)
@export var line_count: int = 6
@export var lifetime: float = 0.16

var _points: PackedVector2Array = PackedVector2Array()
var _line_angles: Array[float] = []

func _ready() -> void:
	z_index = 50 # always draw above everything
	rotation  = randf() * TAU
	
	# build random comic starbust polygons
	var total_pts := spikes * 2 
	for i in range(total_pts):
		var angle := (float(i) / float(total_pts)) * TAU
		var r := outer_radius * randf_range(0.85, 1.2) if i % 2 == 0 else inner_radius * randf_range(0.85, 1.1)
		_points.append(Vector2.RIGHT.rotated(angle) * r)
		
	# build random outer input lines
	for i in range(line_count):
		_line_angles.append((float(i) / float(line_count)) * TAU + randf_range(-0.2, 0.2))
		
	queue_redraw()
	
	# snappy arcade pop in followed with vanish
	scale = Vector2(0.35, 0.35)
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.tween_property(self,"scale", Vector2(1.25, 1.25), lifetime * 0.45)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 0.0,lifetime * 0.35)\
		.set_delay(lifetime * 0.45)
	tw.finished.connect(queue_free)
	
func _draw() -> void:
	if _points.size() >= 3:
		draw_colored_polygon(_points, fill_color)
		# thick and closed outline
		var outline := _points.duplicate()
		outline.append(_points[0])
		draw_polyline(outline, outline_color, 5.0, true)
		
	for angle in _line_angles:
		var dir := Vector2.RIGHT.rotated(angle)
		draw_line(dir * (outer_radius * 1.05), dir * (outer_radius * 1.55), Color.WHITE, 4.0, true)
		
	
