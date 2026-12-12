extends Node2D

@export var this_level: level

var current_round: float = 1.0
var map_layout

func _ready() -> void:
	var bus_index = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_mute(bus_index, false)
	if this_level:
		spawn_level(this_level)
	# SCORE.load_data()

func spawn_level(level_to_spawn:level):
	map_layout = level_to_spawn.map_layout.instantiate()
	add_child(map_layout)
	move_child(map_layout,0)
	$Transition.color = Color.BLACK
	$Transition/AnimationPlayer.play("Fade_Out")
	# await $Transition/AnimationPlayer.animation_finished
	
func change_level(level_to_spawn:level):
	if is_instance_valid(map_layout):
		map_layout.queue_free()
		await map_layout.tree_exited
	map_layout = level_to_spawn.map_layout.instantiate()
	add_child(map_layout)
	move_child(map_layout,0)
	$Transition/AnimationPlayer.play("Fade_Out")
	# print_tree_pretty()


func _on_death_timer_timeout() -> void:
	SCORE.check()
	$Transition/AnimationPlayer.play("Fade_In")
	await $Transition/AnimationPlayer.animation_finished
	get_tree().change_scene_to_file("res://scenes/game_over_screen.tscn")
