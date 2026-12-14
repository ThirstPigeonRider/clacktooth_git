extends AnimatedSprite2D
@onready var animationplayer = $AnimationPlayer
var wind = 0
# Called when the node enters the scene tree for the first time.a
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if Input.is_action_just_pressed("wind up"):
		animationplayer.play("wind")
		if wind < 12:
			wind += 1
		else:
			wind = 0
	if wind == 0:
		modulate = Color.WHITE
	elif wind > 5 and wind < 11:
		modulate = Color.LIGHT_SALMON
	elif wind == 11:
		modulate = Color.CRIMSON
		
