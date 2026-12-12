extends Node2D

@export var one_or_two:int=1

func _ready() -> void:
	GLOBAL.this_level="res://resources/levels/character_changer_1.tres"
	if one_or_two>1:
		GLOBAL.this_level="res://resources/levels/character_changer_2.tres"
	BGM.playMenuMusic()
	match GLOBAL.last_level:
		"res://resources/levels/character_changer_1.tres":
			$PlayerSpawn.global_position=Vector2(64,256)
		"res://resources/levels/character_changer_2.tres":
			$PlayerSpawn.global_position=Vector2(576,256)
		"res://resources/levels/mon_saver.tres":
			$PlayerSpawn.global_position=Vector2(64,256)
	$PlayerSpawn.spawn_player()
	var index=0
	if one_or_two>1:
		index+=10
	for i in $SaveSpots.get_children():
		i.get_child(0).set_character(GLOBAL.human[index])
		index+=1

func get_player():
	for child in get_tree().current_scene.get_children():
		if child is Player_Unit:
			return child

func change_level_to(body,this_level:String):
	if body is Player_Unit:
		GLOBAL.last_level=GLOBAL.this_level
		var tree=get_tree().current_scene
		tree.change_level(load(this_level))
		

func _on_change_char_body_entered(body: Node2D) -> void:
	var this_level="res://resources/levels/character_changer_1.tres"
	if one_or_two <= 1:	
			this_level=("res://resources/levels/character_changer_2.tres")
	change_level_to(body,this_level)


func _on_main_body_entered(body: Node2D) -> void:
	change_level_to(body,"res://resources/levels/tutorial.tres")


func _on_mhz_body_entered(body: Node2D) -> void:
	change_level_to(body,"res://resources/levels/mon_saver.tres")
