extends Node2D


@export var pipe_speed := 300.0       # how fast pipes move left
@export var min_spawn_time := 1.5   
@export var max_spawn_time := 2.5     
@export var min_gap := 230.0          # smallest gap between top and bottom pipe
@export var max_gap := 330.0          # biggest gap
@export var max_gap_offset := 320.0   # how far up or down from the middle the gap can be

var score := 0
var game_over := false

@onready var bird = $Bird
@onready var pipes: Node2D = $Pipes
@onready var camera: Camera2D = $Camera2D
@onready var spawn_timer: Timer = $SpawnTimer
@onready var score_label: Label = $HUD/ScoreLabel

func _ready():
	# score starts at 0
	score = 0
	_update_score()
	bird.died.connect(_on_bird_died)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	# first pipe right away, then one at random intervals
	_spawn_pipe()
	_restart_spawn_timer()

# wait a random time before the next pipe
func _restart_spawn_timer():
	spawn_timer.start(randf_range(min_spawn_time, max_spawn_time))

func _on_spawn_timer_timeout():
	if game_over:
		return
	_spawn_pipe()
	_restart_spawn_timer()

# make a new pipe just past the right edge of the screen, with a random gap height
func _spawn_pipe():
	var pipe := PipePair.new()
	pipe.speed = pipe_speed
	pipe.gap_size = randf_range(min_gap, max_gap)
	pipe.gap_center = randf_range(-max_gap_offset, max_gap_offset)
	pipe.position = Vector2(_right_edge() + 150, 0)
	pipe.scored.connect(_on_scored)
	pipes.add_child(pipe)

# x position of the right side of the screen, works for any window size
func _right_edge() -> float:
	var visible_size := get_viewport_rect().size / camera.zoom
	return camera.global_position.x + camera.offset.x + visible_size.x / 2.0

func _on_scored(_points: int):
	score += 1
	_update_score()

func _update_score():
	score_label.text = str(score)

func _on_bird_died():
	if game_over:
		return
	game_over = true
	spawn_timer.stop()
	# freeze all pipes where they are
	for pipe in pipes.get_children():
		pipe.set_process(false)
	# remember the score for the game over screen
	GameState.finish_game(score)
	# short pause so you can see the crash, then fade back to the start screen
	await get_tree().create_timer(1.2).timeout
	SceneTransition.change_scene("res://scenes/start_screen.tscn")
