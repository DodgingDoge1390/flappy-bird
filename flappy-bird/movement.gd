extends CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D

var speed = 100
var flap_distance = -250
var gravity = 600
var alive = true
var bottom = 600
var top = -600

func _ready():
	animated_sprite.play("fly")

func _physics_process(delta):
	if alive:
		velocity.y += gravity * delta
		velocity.x = speed

		if Input.is_action_just_pressed("Spacebar"):
			velocity.y = flap_distance
	else:
		velocity.x = 0
		velocity.y += 500 * delta

	move_and_slide()
	check_bottom()
	check_top()

func _process(_delta):
	check_restart()

func hit_obstacle():
	if alive:
		alive = false
		velocity = Vector2.ZERO
		animated_sprite.play("hit")

func check_bottom():
	if position.y >= bottom:
		position.y = bottom
		velocity = Vector2.ZERO
		alive = false
		set_physics_process(false)
		animated_sprite.play("hit")

func check_top():
	if position.y <= top:
		position.y = top
		velocity.y = 0

func check_restart():
	if not alive:
		if Input.is_action_just_pressed("Spacebar"):
			get_tree().reload_current_scene()
