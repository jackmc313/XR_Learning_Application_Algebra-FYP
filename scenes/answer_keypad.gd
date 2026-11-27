extends Node3D

@onready var display: Label3D = $Display

var current_answer: String = ""

func _ready() -> void:
	for button in $Buttons.get_children():
		button.selected.connect(_on_button_selected)

	update_display()

func _on_button_selected(value: String) -> void:
	if current_answer.length() >= 10:
		return

	current_answer += value
	update_display()

func update_display() -> void:
	display.text = "Answer: " + current_answer

func clear_answer() -> void:
	current_answer = ""
	update_display()
