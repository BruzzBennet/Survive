extends Camera2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	enabled = true
	make_current()
	limit_left = 0
	limit_top = 0
	camera_check()

# func _process(_delta: float) -> void:
# 	camera_check()

func camera_check():
	if get_tree().current_scene.scene_file_path == "res://scenes/worlds/rng_world.tscn":
		limit_right = GLOBAL.map_h_size * 128 
		limit_bottom = GLOBAL.map_v_size * 128
	else:
		limit_right = 640
		limit_bottom = 320
		
