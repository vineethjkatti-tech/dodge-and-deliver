extends Node2D

const DAMAGE_FONT := preload("res://augiepixel (2).ttf")

var label: Label

func setup(text: String, color: Color = Color(1.0, 0.25, 0.25), font_size: int = 60) -> void:
	z_index = 60 
	
	label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	var settings := LabelSettings.new()
	settings.font_size = font_size
	settings.font_color = color
	settings.outline_size = 8
	settings.outline_color = Color(0.1, 0.02, 0.02, 1.0)
	settings.font = DAMAGE_FONT
	label.label_settings = settings
	
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	label.grow_vertical = Control.GROW_DIRECTION_BOTH
	label.position = Vector2(-80, -30)
	label.custom_minimum_size = Vector2(160, 60)
	add_child(label)
	
	# pop effect + float upward - fade out
	var drift_x := randf_range(-28.0, 28.0)
	scale = Vector2(1.5, 1.5)
	rotation_degrees = randf_range(-8.0, 8.0)
	
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2.ONE, 0.14)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position", position + Vector2(drift_x, -85.0), 0.65)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 0.0, 0.25)\
		.set_delay(0.40)
	tw.finished.connect(queue_free)
	
	
	
	
	
	
