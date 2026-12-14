extends AnimatedSprite2D
@onready var player = get_parent().get_parent() 
@onready var animationplayer = $AnimationPlayerwind
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if player.old_direction.x == 1:
		flip_h = false
	else:
		flip_h = true


func _on_wind_anim():
	if player.old_direction.x == 1:
		animationplayer.play("wind right")
	else:
		animationplayer.play("wind left")
