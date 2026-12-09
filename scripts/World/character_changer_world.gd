extends Node2D

func _ready() -> void:
	BGM.playMenuMusic()
	$PlayerSpawn.spawn_player()
	var index=0
	for i in $SaveSpots.get_children():
		i.get_child(0).set_character(GLOBAL.human[index])
		index+=1
