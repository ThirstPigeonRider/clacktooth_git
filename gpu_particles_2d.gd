extends GPUParticles2D


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.
@export var camera: Camera2D

# passCalled every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	global_position = camera.global_position
	z_index = -100
