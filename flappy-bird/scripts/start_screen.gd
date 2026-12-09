extends Control

@onready var result_label: Label = %ResultLabel
@onready var start_button: Button = %StartButton

func _ready():
	if GameState.has_played:
		# came back after a game: show the score
		result_label.text = "GAME OVER\nScore: %d    Best: %d" % [GameState.last_score, GameState.best_score]
		result_label.show()
		start_button.text = "Play Again"
	else:
		result_label.hide()
	start_button.pressed.connect(_on_start_pressed)
	# focus the button so Enter/Space also presses it
	start_button.grab_focus()

func _on_start_pressed():
	SceneTransition.change_scene("res://scenes/main.tscn")
