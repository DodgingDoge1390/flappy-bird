extends CharacterBody2D

signal died

@onready var animated_sprite = $AnimatedSprite2D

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
		# the bird stays in place left/right; the pipes move toward it instead
		velocity.x = 0

		if Input.is_action_just_pressed("Spacebar"):
			velocity.y = flap_distance
	else:
		# dead: just fall
		velocity.x = 0
		velocity.y += 500 * delta

	move_and_slide()
	check_bottom()
	check_top()

# called by a pipe when the bird touches it
func hit_obstacle():
	if alive:
		velocity = Vector2.ZERO
		die()

func check_bottom():
	if position.y >= bottom:
		position.y = bottom
		velocity = Vector2.ZERO
		set_physics_process(false)
		die()

func check_top():
	if position.y <= top:
		position.y = top
		velocity.y = 0

# stop flying, play the hit animation and tell the main scene (only once)
func die():
	animated_sprite.play("hit")
	if alive:
		alive = false
		died.emit()
