
extends Node2D

var current_stroke: PackedVector2Array = []
var completed_strokes: Array[PackedVector2Array] = []

var is_drawing := false
var pen_colour := Color.WHITE
var pen_width := 5.0

func start_drawing(position: Vector2) -> void:
	current_stroke = PackedVector2Array([position])
	is_drawing = true
	queue_redraw()

func continue_drawing(position: Vector2) -> void:
	if not is_drawing:
		return

	current_stroke.append(position)
	queue_redraw()

func stop_drawing() -> void:
	if not is_drawing:
		return

	completed_strokes.append(current_stroke)
	current_stroke = PackedVector2Array()
	is_drawing = false
	queue_redraw()

func _draw() -> void:
	for stroke in completed_strokes:
		if stroke.size() >= 2:
			draw_polyline(stroke, pen_colour, pen_width, true)

		if current_stroke.size() >= 2:
			draw_polyline(current_stroke, pen_colour, pen_width, true)
