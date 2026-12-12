extends Node2D

func _ready():
	GLOBAL.this_level="res://resources/levels/tutorial.tres"
	BGM.playOverworldMusic()
	if GLOBAL.last_level in [null,"res://resources/levels/tutorial.tres"]:
		for i in $ChooseBetween3.get_children():
				i.get_node("Area2D").body_entered.connect($ChooseBetween3.done)
	else:
		match GLOBAL.last_level:
			"res://resources/levels/mon_saver.tres":
				$PlayerSpawn.global_position=Vector2(48,272)
			"res://resources/levels/character_changer_1.tres":
				$PlayerSpawn.global_position=Vector2(32,96)
			"res://resources/levels/character_changer_2.tres":
				$PlayerSpawn.global_position=Vector2(608,96)
		$ChooseBetween3.queue_free()
	for i in $Zoo.get_children():
		i.spawn_zoo()
	$PlayerSpawn.spawn_player()

func change_level_to(body,this_level:String):
	if body is Player_Unit:
		GLOBAL.last_level=GLOBAL.this_level
		var tree=get_tree().current_scene
		tree.change_level(load(this_level))	

func _on_mhz_body_entered(body: Node2D) -> void:
	change_level_to(body,"res://resources/levels/mon_saver.tres")


func _on_cc_1_body_entered(body: Node2D) -> void:
	change_level_to(body,"res://resources/levels/character_changer_1.tres")


func _on_cc_2_body_entered(body: Node2D) -> void:
	change_level_to(body,"res://resources/levels/character_changer_2.tres")
