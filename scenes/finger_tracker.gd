extends Node3D

@onready var finger_area: Area3D = $FingerArea

func _ready() -> void:
	finger_area.body_entered.connect(_on_body_entered)

func _process(_delta: float) -> void:
	var tracker := XRServer.get_tracker(
        "/user/hand_tracker/right"
	) as XRHandTracker

	if tracker == null or not tracker.has_tracking_data:
		return

	var joint: int = XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP
	var pose: Transform3D = tracker.get_hand_joint_transform(joint)

	finger_area.global_position = global_transform * pose.origin

func _on_body_entered(body: Node3D) -> void:
	if body.has_signal("selected"):
		body.selected.emit(body.button_value)
		print("BUTTON SELECTED: ", body.button_value)
