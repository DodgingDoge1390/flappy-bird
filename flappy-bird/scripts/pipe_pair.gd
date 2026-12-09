extends Node2D
class_name PipePair

signal scored(points: int)

const PIPE_SCENE := preload("res://scenes/pipe.tscn")
const PIPE_LENGTH := 458.0   # height of pipe.tscn at scale 1
const SCREEN_EDGE := 720.0   # pipes reach a bit past the top and bottom of the screen

var speed := 300.0
var gap_center := 0.0   # height of the middle of the gap (0 = middle of the screen)
var gap_size := 280.0   # how tall the gap is
var points := 1         # score for getting through

var counted := false    # so one pipe can't give points twice

func _ready():
	var gap_top := gap_center - gap_size / 2.0
	var gap_bottom := gap_center + gap_size / 2.0

	# top pipe: flipped upside down, stretched from the top of the screen down to the gap
	var top_length := gap_top + SCREEN_EDGE
	var top_pipe := PIPE_SCENE.instantiate()
	top_pipe.rotation = PI
	top_pipe.scale = Vector2(1, top_length / PIPE_LENGTH)
	top_pipe.position = Vector2(0, gap_top - top_length / 2.0)
	add_child(top_pipe)

	# bottom pipe: stretched from the gap down to the bottom of the screen
	var bottom_length := SCREEN_EDGE - gap_bottom
	var bottom_pipe := PIPE_SCENE.instantiate()
	bottom_pipe.scale = Vector2(1, bottom_length / PIPE_LENGTH)
	bottom_pipe.position = Vector2(0, gap_bottom + bottom_length / 2.0)
	add_child(bottom_pipe)

	# invisible strip in the gap; the bird scores when it leaves it
	var zone := Area2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(20, gap_size)
	shape.shape = rect
	zone.position = Vector2(0, gap_center)
	zone.add_child(shape)
	add_child(zone)
	zone.body_exited.connect(_on_score_zone_exited)

func _process(delta: float):
	# move left toward the bird
	position.x -= speed * delta
	# off the left side of the screen: delete it
	if position.x < -200:
		queue_free()

func _on_score_zone_exited(body: Node2D):
	# only a living bird scores, and only once per pipe
	if counted or not body.has_method("hit_obstacle") or not body.alive:
		return
	counted = true
	scored.emit(points)
