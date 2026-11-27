
extends Node3D

@onready var pen: RigidBody3D = $"../PenParent/Pen"
@onready var drawing_canvas: Node2D = $WhiteboardCanvas/DrawingCanvas
@onready var whiteboard: MeshInstance3D = $Whiteboard
@onready var pen_tip: Node3D = $"../PenParent/Pen/PenTip"
@onready var writing_surface: MeshInstance3D = $WritingSurface
@onready var whiteboard_canvas: SubViewport = $WhiteboardCanvas
const BOARD_WIDTH := 1.5
const BOARD_HEIGHT := 0.9
const CANVAS_SIZE := Vector2(1024.0, 1024.0)
const BOARD_SURFACE_OFFSET := 0.025

var pen_touching := false
var previous_position := Vector2.ZERO


func _on_pen_tip_collision_body_entered(body: Node3D) -> void:
	if body.name == "WhiteboardCollision":
		pen_touching = true

		var canvas_position := get_canvas_position()
		drawing_canvas.start_drawing(canvas_position)
		previous_position = canvas_position

		print("PEN TOUCHING WHITEBOARD")


func _on_pen_tip_collision_body_exited(body: Node3D) -> void:
	if body.name == "WhiteboardCollision":
		pen_touching = false
		drawing_canvas.stop_drawing()

		print("PEN LEFT WHITEBOARD")


func _process(_delta: float) -> void:
	constrain_pen_position()

	if not pen_touching:
		return

	var canvas_position := get_canvas_position()

	if canvas_position.distance_to(previous_position) > 1.0:
		drawing_canvas.continue_drawing(canvas_position)
		previous_position = canvas_position

func get_canvas_position() -> Vector2:
	var local_position := whiteboard.to_local(pen_tip.global_position)

	var x := (local_position.x / BOARD_WIDTH + 0.5) * CANVAS_SIZE.x
	var y := (0.5 - local_position.y / BOARD_HEIGHT) * CANVAS_SIZE.y

	return Vector2(
		clampf(x, 0.0, CANVAS_SIZE.x),
		clampf(y, 0.0, CANVAS_SIZE.y)
	)
func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_texture = whiteboard_canvas.get_texture()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	writing_surface.material_override = material

func constrain_pen_position() -> void:
	var local_tip := whiteboard.to_local(pen_tip.global_position)

	var front_limit := 0.0245

	if local_tip.z < front_limit:
		var correction := local_tip.z - front_limit

		var local_pen := whiteboard.to_local(pen.global_position)
		local_pen.z -= correction

		pen.global_position = whiteboard.to_global(local_pen)
