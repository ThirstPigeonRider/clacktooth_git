extends AnimatedSprite2D


# Called when the node enters the scene tree for the first time.
func _ready():
	var start_pos = global_transform
	top_level = true
	global_transform = start_pos


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
