extends Node2D
@export var wind = 0
@onready var timer = $windtime
@onready var player = get_parent()
var timer_active = false
signal wound_up
signal wind_anim


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if Input.is_action_just_pressed("wind up"):
		if wind < 11:
			wind_up(delta)
			
		else:
			wind = 0
			
			
func activate_timer():
	timer_active = true
	timer.start()
	await timer.timeout
	timer_active = false
	
	
func wind_up(delta):
	emit_signal("wind_anim")
	if not timer_active:
		await activate_timer()


	if timer_active == true:
		wind += 1
		print(wind)
		activate_timer()
		
	else:
		print("signal sent")
		emit_signal("wound_up")
		wind = 0
	
		
