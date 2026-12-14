extends Camera2D
@onready var player = get_parent()

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.
@export var look_ahead = 0.1
@export var smoothing = 4.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var target_offset = player.velocity * look_ahead

	offset = offset.lerp(target_offset, smoothing * delta)
