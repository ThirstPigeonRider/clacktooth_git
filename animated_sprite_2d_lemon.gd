extends AnimatedSprite2D
@onready var lemon = get_parent()
@onready var animationplayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if lemon.sleeping:
		animationplayer.play("sleeping")
	else:
		if lemon.can_dash:
			animationplayer.play("dashing")
		else:
			animationplayer.play("wake")
