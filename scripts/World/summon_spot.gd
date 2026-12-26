extends CharacterBody2D

var switching := false


func _on_area_2d_body_entered(_body: Node2D) -> void:
	if switching:
		return

	switching = true
	call_deferred("switch")


func switch() -> void:
	if not is_inside_tree():
		return

	# var current_level = GLOBAL.current_level
	var tree := get_tree()

	# # GLOBAL.current_level += 1

	# if tree.current_scene.scene_file_path != "res://scenes/worlds/rng_world.tscn":
	# 	BGM.playStageMusic()
	# 	tree.change_scene_to_file("res://scenes/worlds/rng_world.tscn")
	# else:
	# 	var change_scene_to
	# 	if GLOBAL.current_level % 5 == 0:
	# 		change_scene_to=randi_range(0,1)
	# 	else:
	# 		change_scene_to=randi_range(0,5)
		
	# 	if change_scene_to == 0:
	# 		tree.change_scene_to_file("res://scenes/worlds/shop_world.tscn")
	# 	else:
	# 		tree.change_scene_to_file("res://scenes/worlds/rng_world.tscn")

	tree.change_scene_to_file("res://scenes/worlds/rng_world.tscn")
	BGM.playStageMusic()
	await tree.scene_changed
	# await get_tree().process_frame
	GLOBAL.get_movement_limits()
