extends CharacterBody2D
@onready var animationplayer = $AnimatedSprite2D/AnimationPlayer
@onready var timer = $Timer
@onready var sprite = $AnimatedSprite2D
@onready var sound = $AudioStreamPlayer2D
const SPEED = 90
const JUMP_VELOCITY = -300
var direction = -1
var times_jumped = 2
var can_jump = true
# Called when the node enters the scene tree for the first time.
func _ready():
	add_to_group("enemy")
	sound.volume_db = -10


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		velocity.x = 0
	if is_on_floor() and can_jump:
		if direction == 1:
			sprite.flip_h = true
		else:
			sprite.flip_h = false
		velocity.x = SPEED * direction
		velocity.y = JUMP_VELOCITY
		can_jump = false
		times_jumped += 1
		if times_jumped == 3:
			times_jumped = 0
			direction *= -1
		timer.start()
	if velocity.y < 0:
		animationplayer.play("jump")
	elif velocity.y > 0 or velocity.y == 0 and not is_on_floor():
		animationplayer.play("fall")
		sound.play()
	move_and_slide()
	
	


func _on_timer_timeout():
	if is_on_floor():
		can_jump = true


func _on_hurtbox_body_entered(body):
	if body.name == "player" and body.wind > 10:
		queue_free()
