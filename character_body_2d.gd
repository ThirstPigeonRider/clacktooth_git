extends CharacterBody2D

@onready var wounder = $WindUp
@onready var wind_timer = $Timer
@onready var slowdown_timer = $SlowDown
@onready var camera = $Camera2D
@onready var normal_collision = $normal
@onready var sliding_collision = $sliding
@onready var phase1 = $phase1
@onready var phase2 = $phase2
@onready var phase3 = $phase3
@onready var walk1_sound = $walk1
@onready var walk2_sound = $walk2
@onready var walk3_sound = $walk3
@onready var slide_sound = $slide
@onready var canvas_modulate: CanvasModulate = $CanvasMod
@onready var tree = get_tree()
signal dead
var default_gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

const SPEED = 150
const JUMP_VELOCITY = -700.0
const SLIDE_SPEED = 800
var wind = 1
var old_direction = Vector2(0,0)
var direction = Vector2(0,0)
var slowdown_ready = true
var walljumping = false
var wallgrabbing = false
var jumping = false
var falling = false
var slowing = false
var can_hit = true
var hit_timeout = false
var isHit = false
var flashing = false
var sliding = false
var slide_direction = 0
signal hit
var playing = false
var current_phase = 0
var waiting = false
var walljump_timer = 0.0

func _ready():
	var tween = create_tween()
	tween.tween_property(get_parent().get_node("death_canvas").get_node("ColorRect"), "modulate:a", 0,2.0)

func _physics_process(delta):
	
	if walljump_timer > 0:
		walljump_timer -= delta
	else:
		walljumping = false
	movement(delta)
	slow_down()
	walljump(delta)
	move_and_slide()
	on_hit_timeout()
	music()
	slide(delta)
	
	if is_on_floor():
		walljumping = false
	if is_on_wall():
		wallgrabbing = true
	else:
		wallgrabbing = false
	if velocity.y < 0:
		jumping = true
		falling = false
	elif velocity.y > 0:
		falling = true
		jumping = false
	else:
		falling = false
		jumping = false
	if Input.is_action_pressed("down") and wind != 1:
		slowing = true
	else:
		slowing = false
		
	if is_on_wall() and velocity.y > 0:
		velocity.y += default_gravity * 0.1 * delta
	else:
		velocity += get_gravity() * delta

		
		 

func movement(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	
	direction = Vector2(Input.get_axis("left", "right"), 0)
	if direction:
		old_direction = direction
	
	if not walljumping and not hit_timeout and not sliding:
		if direction:
			velocity.x = old_direction.x * SPEED * wind
		else:
			if wind != 0:
				velocity.x = old_direction.x * (SPEED * wind - 150)
			else:
				pass
				
		if is_on_floor():
			var target_rotation  = get_floor_normal().angle() + PI / 2
			rotation = lerp_angle(rotation, target_rotation, 10 * delta)
			
		else:
			rotation = lerp_angle(rotation, 0, 10 * delta)

func _on_wound_up():
	
	if velocity.x < 151:
		print(wounder.wind)
		if wounder.wind == 11:
			wind = wounder.wind * 1.5
		else:
			wind = wounder.wind
	
	wind_timer.wait_time = 1
	wind_timer.start()
	
func timeout():
	wind = move_toward(wind, 1, 0.5)
	
	
func slow_down():
	if Input.is_action_pressed("down") and wind != 1 and slowdown_ready:
		wind -= 1
		slowdown_timer.start()
		slowdown_ready = false
		if wind < 0 or wind == 0:
			wind = 1
			
	if velocity.x == 0 and not is_on_wall() and not walljumping:
		wind = 1
			
		
		
		
		


func _on_slow_down_timeout():
	slowdown_ready = true
	
	
	
	
func walljump(delta):
	if is_on_wall() and not is_on_floor():
		if Input.is_action_just_pressed("jump") and not walljumping:
			walljumping = true
			walljump_timer = 0.2
			velocity.x = get_wall_normal().x * (SPEED * 1.3) * wind
			velocity.y = JUMP_VELOCITY
			


func _on_area_2d_body_entered(body):
	print("Body: ", body.name," | can_hit: ", can_hit, "| Groups: ", body.get_groups())
	if can_hit and body.is_in_group("enemy") and wind < 11:
		print("entered")
		emit_signal("hit")
		hit_stop()
		can_hit = false
		hit_timeout = true
		isHit = true
		velocity.x = old_direction.x * -300
		velocity.y  = -500
		wind = 0
		print(velocity.x)
		isHit = false
		await get_tree().create_timer(1).timeout
		can_hit = true
		hit_timeout = false
		
func on_hit_timeout():
	while hit_timeout == true and not flashing:
		flashing = true
		modulate = Color(2, 2, 2)
		await get_tree().create_timer(1).timeout
		modulate = Color(1, 1, 1)
		await get_tree().create_timer(1).timeout
	
	modulate = Color(1,1,1)
	flashing = false


func hit_stop():
	Engine.time_scale = 0.1
	await get_tree().create_timer(0.1, true, false, true).timeout
	Engine.time_scale = 1.0
	
	
func slide(delta):
	if Input.is_action_just_pressed("crouch") and is_on_floor() and old_direction.x != 0 and not sliding:
		start_slide()
	if sliding:
		if Input.is_action_just_released("crouch"):
			stop_slide()
			return
		var floor_normal = get_floor_normal()
		if is_on_floor() and sign(floor_normal.x) == sign(slide_direction) and abs(floor_normal.x) > 0.05:
			var slope_steepness = abs(floor_normal.x)
			var target_speed = slide_direction * (SLIDE_SPEED * wind * 1.5)
			velocity.x = move_toward(velocity.x,target_speed, 1000 * slope_steepness * delta)
		elif sign(floor_normal.x) == -sign(slide_direction):
			var slope_steepness = abs(floor_normal.x)
			var total_friction = 800 + 2000 * slope_steepness
			velocity.x = move_toward(velocity.x, 0, total_friction * delta)
			if abs(velocity.x) <= SPEED * 0.5:
				stop_slide()
		else: 
			velocity.x = move_toward(velocity.x, 0, 600 * delta)
			if abs(velocity.x) <= SPEED * 0.5:
				stop_slide()
				
				
func start_slide():
	sliding = true
	slide_direction = direction.x
	normal_collision.set_deferred("disabled", true)
	sliding_collision.set_deferred("disabled", false)
	if wind > 1:
		velocity.x = slide_direction * SLIDE_SPEED * (wind / 2)
	else:
		velocity.x = slide_direction * SLIDE_SPEED * wind

func stop_slide():
	sliding = false
	normal_collision.set_deferred("disabled", false)
	sliding_collision.set_deferred("disabled", true)
	
	
func music():
	if waiting:
		return

	if wind >= 1 and wind <= 5 and current_phase != 1:
		if current_phase > 1:
			waiting = true
			await get_tree().create_timer(1.0).timeout
			waiting = false
			if wind > 5:
				return

		current_phase = 1
		phase1.play()
		phase1.volume_db = -20
		create_tween().tween_property(phase1, "volume_db", -10, 0.5)
		create_tween().tween_property(phase2, "volume_db", -40, 0.5)
		create_tween().tween_property(phase3, "volume_db", -40, 0.5)

	elif wind >= 6 and wind <= 10 and current_phase != 2:
		if current_phase > 2:
			waiting = true
			await get_tree().create_timer(1.0).timeout
			waiting = false
			if wind > 10:
				return

		current_phase = 2
		phase2.play()
		create_tween().tween_property(phase2, "volume_db", -10, 0.5)
		create_tween().tween_property(phase1, "volume_db", -40, 0.5)
		create_tween().tween_property(phase3, "volume_db", -40, 0.5)

	elif wind > 10 and current_phase != 3:
		current_phase = 3
		phase3.play()
		phase3.volume_db = -20
		create_tween().tween_property(phase3, "volume_db", -10, 0.5)
		create_tween().tween_property(phase1, "volume_db", -40, 0.5)
		create_tween().tween_property(phase2, "volume_db", -40, 0.5)
		
		
		
func sound():
	if Input.is_action_pressed("crouch") or Input.is_action_pressed("down"):
		if sliding:
			slide_sound.play()
			walk1_sound.stop()
			walk2_sound.stop()
			walk3_sound.stop()
	elif velocity.x != 0 and not Input.is_action_pressed("down") and not Input.is_action_pressed("crouch"):
		slide_sound.stop()
		if waiting:
			return
	
		elif wind >= 1 and wind <= 5 and current_phase != 1:
			if current_phase > 1:
				waiting = true
				await get_tree().create_timer(1.0).timeout
				waiting = false
				if wind > 5:
					return

			current_phase = 1
			walk1_sound.play()

		elif wind >= 6 and wind <= 10 and current_phase != 2:
			if current_phase > 2:
				waiting = true
				await get_tree().create_timer(1.0).timeout
				waiting = false
				if wind > 10:
					return

			current_phase = 2
			walk2_sound.play()

		elif wind > 10 and current_phase != 3:
			current_phase = 3
			walk3_sound.play()
	else:
		walk1_sound.stop()
		walk2_sound.stop()
		walk3_sound.stop()
		slide_sound.stop()
		current_phase = 0
		


func _on_canvas_layer_died():
	Engine.time_scale = 0.5
	$EXPLOSION.visible = true
	Engine.time_scale = 1
	var tween = create_tween()
	get_parent().get_node("death_canvas").get_node("ColorRect").visible = true
	tween.tween_property(get_parent().get_node("death_canvas").get_node("ColorRect"), "modulate:a", 1,0.5,)
	$EXPLOSION/AnimationPlayer.play("new_animation")
	$AudioStreamPlayer2D.play()
	


func _on_phase_1_finished():
	if current_phase == 1:
		phase1.play()


func _on_phase_2_finished():
	if current_phase == 2:
		phase2.play()


func _on_phase_3_finished():
	if current_phase == 3:
		phase3.play()
