extends AnimatedSprite2D
@onready var player = get_parent()
@onready var animationplayer = $AnimationPlayer
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if player.sliding:
		if player.old_direction.x == 1:
			animationplayer.play("slide right")
		else:
			animationplayer.play("slide left")
	elif player.slowing:
		animationplayer.stop()
		if player.old_direction.x == 1:
			animationplayer.play("slow_right")
		else:
			animationplayer.play("slow_left")
	elif player.wallgrabbing:
		if player.old_direction.x == 1:
			animationplayer.play("wallgrab_left")
		else:
			animationplayer.play("wallgrab_right")
		
	elif player.jumping:
		if player.old_direction.x == 1:
			animationplayer.play("jump_right")
		else:
			animationplayer.play("jump_left")
	elif player.falling:
		if player.old_direction.x == 1:
			animationplayer.play("fall_right")
		else:
			animationplayer.play("fall_left")
	elif player.velocity.x != 0 and not player.slowing and not player.wallgrabbing and not player.sliding:
		if player.wind >= 1 and player.wind <= 4:
			if player.old_direction.x == 1:
				animationplayer.play("walk_right")
			else:
				animationplayer.play("walk_left")
		elif player.wind >= 5 and player.wind <= 10:
			if player.old_direction.x == 1:
				animationplayer.play("run_right")
			else:
				animationplayer.play("run_left")
		elif player.wind > 10:
			if player.old_direction.x == 1:
				animationplayer.play("run2_right")
			else:
				animationplayer.play("run2_left")
	else:
		if player.old_direction.x == 1:
			animationplayer.play("idle_right")
		else:
			animationplayer.play("idle_left")
		
