extends CharacterBody2D
var sleeping = true
var SPEED = 500
var player_pos
var target_pos
var can_dash = false
@onready var start_pos = position
@onready var player = get_parent().get_node("player")
@onready var timer = $lemon_timer
@onready var sprite = $AnimatedSprite2D
@onready var indicator = $attack_indicator
@onready var sound = $AudioStreamPlayer2D
# Called when the node enters the scene tree for the first time.
func _ready():
	add_to_group("enemy")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	player_pos = player.position
	if can_dash and not sleeping:
		sound.play()
		target_pos = (player_pos - position).normalized()
		position += target_pos * SPEED * delta
		await get_tree().create_timer(0.5).timeout
		can_dash = false
		timer.start()
	go_back(delta)

func _on_area_2d_body_entered(body):
	if body.name == "player":
		print("player entered")
		sleeping = false
		indicator.visible = true
		await get_tree().create_timer(0.5).timeout
		indicator.visible = false
		await get_tree().create_timer(1).timeout
		can_dash = true

func _on_area_2d_body_exited(body):
	sleeping = true


func _on_lemon_timer_timeout():
	indicator.visible = true
	await get_tree().create_timer(0.5).timeout
	can_dash = true
	indicator.visible = false
	

func go_back(delta):
	if sleeping:
		if position.distance_to(start_pos) > 5:
			target_pos = (start_pos - position).normalized()
			position += target_pos * SPEED * delta 
		else:
			position = start_pos


func _on_hurtbox_body_entered(body):
	if body.name == "player" and body.wind > 10:
		queue_free()
