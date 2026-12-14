extends Node2D
var can_shoot = true
@onready var animationplayer = $AnimatedSprite2D/AnimationPlayer
@onready var bullet = $eye_bullet
@export var flip_v: bool
signal activate
var is_in = false
# Called when the node enters the scene tree for the first time.
func _ready():
	animationplayer.play("loaded")
	add_to_group("enemy")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if is_in and can_shoot:
		can_shoot = false
		bullet.visible = true
		animationplayer.play("empty")
		emit_signal("activate")
		await get_tree().create_timer(5).timeout
		animationplayer.play("reload")
		await animationplayer.animation_finished
		can_shoot = true
		animationplayer.play("loaded")
	if flip_v:
		$AnimatedSprite2D.flip_v = true
	else:
		$AnimatedSprite2D.flip_v = false

		


func _on_range_body_entered(body):
	if body.name == "player":
		is_in = true
		



func _on_range_body_exited(body):
	is_in = false


func _on_hurtbox_body_entered(body):
	if body.name == "player" and body.wind > 10:
		queue_free()
