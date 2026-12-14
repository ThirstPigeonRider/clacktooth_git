extends CharacterBody2D
var direction
var SPEED = 500
var start_pos = position
@onready var collision = $CollisionShape2D
@onready var timer = $Timer
signal shot
# Called when the node enters the scene tree for the first time.
func _ready():
	add_to_group("enemy")
	collision.disabled = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	direction = Vector2.RIGHT.rotated(get_parent().global_rotation)
	move_and_slide()
	if get_parent().flip_v:
		$Sprite2D.flip_v = true
	else:
		$Sprite2D.flip_v = false
		
	if velocity == Vector2.ZERO:
		visible = false
		position = start_pos


func _on_lump_of_eyes_activate():
	position = start_pos
	visible = true
	collision.set_deferred("disabled", false)
	velocity = SPEED * direction
	timer.start()
	


func _on_area_2d_body_entered(body):
	if body.name == "player":
		position = start_pos
		visible = false
		collision.set_deferred("disabled", true)
		emit_signal("shot")


func _on_timer_timeout():
		position = start_pos
		visible = false
		collision.set_deferred("disabled", true)
		emit_signal("shot")
