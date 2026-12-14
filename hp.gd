extends CanvasLayer
@onready var heart_scene: PackedScene
@onready var hp1 = $Container/hp1
@onready var hp2 = $Container/hp2
@onready var hp3 = $Container/hp3
var max_hp = 3
var current_hp = 3
var wound_up = false
signal died

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if current_hp == 3:
		hp1.visible = true
		hp2.visible = true
		hp3.visible = true
	elif current_hp == 2:
		hp1.modulate.a -= delta * 4
		hp2.visible = true
		hp3.visible = true
	elif current_hp == 1:
		hp1.visible = false
		hp2.modulate.a -= delta *4
		hp3.visible = true
	elif current_hp == 3:
		hp1.visible = false
		hp2.visible = false
		hp3.modulate.a -= delta * 4
		
	elif current_hp == 0:
		emit_signal("died")
		await get_tree().create_timer(1).timeout
		get_tree().change_scene_to_file("res://death.tscn")
		

func _on_player_hit():
	current_hp -= 1


func _on_wind_up_wound_up():
	$Container/key.wind = 0
	print($Container/key.wind)
