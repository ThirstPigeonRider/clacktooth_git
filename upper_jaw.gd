extends CharacterBody2D

@onready var sprite = $Sprite2D

var transitioning = false

func _ready():
	print("Script is running!")
	print(sprite)

func _process(delta):
	if Input.is_anything_pressed():
		transitioning = true

	if transitioning:
		sprite.position.y = move_toward(sprite.position.y, 519.0, 2000 * delta)
