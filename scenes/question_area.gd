
extends Node3D
const GEMINI_CONFIG = preload("res://secrets/gemini_config.gd")
@onready var answer_display: Label3D = $AnswerKeypad/Display
@onready var feedback: Label3D = $AnswerKeypad/Feedback
@onready var tutor_response: Label3D = $AIResponse
@onready var gemini_request: HTTPRequest = $APIRequest

var current_answer: String = ""
var correct_answer: String = "5"

const ALGEBRA_QUESTION: String = "Solve 3x + 5 = 20"


func _ready() -> void:
	# Connect all keypad buttons.
	for button in $AnswerKeypad/Buttons.get_children():
		if button.has_signal("selected"):
			button.selected.connect(_on_button_selected)

	# Connect Gemini's response signal.
	gemini_request.request_completed.connect(
		_on_gemini_request_completed
	)

	# Initial tutor display.
	tutor_response.text = "Your AI tutor hints will appear here."


func _on_button_selected(value: String) -> void:
	match value:
		"CLEAR":
			current_answer = ""
			feedback.text = ""

		"SUBMIT":
			check_answer()

		"HINT":
			request_hint()

		_:
			current_answer += value
			feedback.text = ""

	answer_display.text = "Answer: " + current_answer


func check_answer() -> void:
	if current_answer.strip_edges() == correct_answer:
		feedback.text = "Correct! Well done!"
	else:
		feedback.text = "Not quite. Try again!"


func request_hint() -> void:
	tutor_response.text = "Thinking of a hint..."

	# Gemini API configuration.
	var api_key: String = GEMINI_CONFIG.API_KEY
	var model: String = GEMINI_CONFIG.MODEL

	var url: String = "https://generativelanguage.googleapis.com/v1beta/models/" + model + ":generateContent"

	var headers: PackedStringArray = [
		"Content-Type: application/json",
		"x-goog-api-key: " + api_key
	]

	# Ask for a hint without revealing the answer.
	var prompt: String = (
        "You are a helpful algebra tutor. "
		+ "The learner is trying to solve: " + ALGEBRA_QUESTION
		+ ". Give one short, clear hint to help them take the next step. "
		+ "Do not reveal the final answer."
		+ "Use short sentences and put each instruction on a new line. "
		+ "Keep the hint to a maximum of 3 lines."
	)

	var payload: Dictionary = {
		"contents": [
			{
				"parts": [
					{"text": prompt}
				]
			}
		],
		"generationConfig": {
			"temperature": 0.4,
			"maxOutputTokens": 120
		}
	}

	var error: Error = gemini_request.request(
		url,
		headers,
		HTTPClient.METHOD_POST,
		JSON.stringify(payload)
	)

	if error != OK:
		tutor_response.text = "Couldn't send the hint request."
		print("Gemini request error: ", error)


func _on_gemini_request_completed(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:

	if result != HTTPRequest.RESULT_SUCCESS:
		tutor_response.text = "Connection error. Please try again."
		return

	if response_code != 200:
		tutor_response.text = "Gemini returned an error."
		print("Gemini HTTP response: ", response_code)
		print(body.get_string_from_utf8())
		return

	var response = JSON.parse_string(body.get_string_from_utf8())

	if response == null:
		tutor_response.text = "Couldn't read the tutor response."
		return

	if not response.has("candidates"):
		tutor_response.text = "No hint was returned."
		return

	if response["candidates"].is_empty():
		tutor_response.text = "No hint was returned."
		return

	var hint: String = response["candidates"][0]["content"]["parts"][0]["text"]

	tutor_response.text = hint
	print("Gemini hint: ", hint)
