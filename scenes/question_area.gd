extends Node3D

@onready var answer_display: Label3D = $AnswerKeypad/Display
@onready var feedback: Label3D = $AnswerKeypad/Feedback

var current_answer: String = ""
var correct_answer: String = "5"


func _ready() -> void:
	for button in $AnswerKeypad/Buttons.get_children():
		if button.has_signal("selected"):
			button.selected.connect(_on_button_selected)


func _on_button_selected(value: String) -> void:
	match value:
		"CLEAR":
			current_answer = ""
			feedback.text = ""
		"SUBMIT":
			check_answer()
		_:
			current_answer += value
			feedback.text = ""

	answer_display.text = "Answer: " + current_answer


func check_answer() -> void:
	if current_answer.strip_edges() == correct_answer:
		feedback.text = "Correct! Well done!"
	else:
		feedback.text = "Not quite. Try again!"
