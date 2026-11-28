extends Node2D

var card=preload("res://scenes/items/Mon_card_item.tscn")
@onready var save_spots = $SaveSpots
@onready var card_saver = $CardSaver

func _ready() -> void:
	BGM.playMenuMusic()
	match GLOBAL.last_scene:
		"res://scenes/worlds/character_changer_world.tscn":
			$PlayerSpawn.global_position=Vector2(576,64)
	$PlayerSpawn.spawn_player()
	block_new_saves()
	show_saved_mons()

func block_new_saves():
	if SCORE.saved_mons.all(func(value): return value != null):
		card_saver.hide()
		card_saver.set_process(false)
		card_saver.add=false
	else:
		card_saver.show()
		card_saver.set_process(true)
		card_saver.add=true
	
func _process(_delta: float):
	block_new_saves()

func show_saved_mons():
	var saved_mons = SCORE.saved_mons
	for i in range(save_spots.get_child_count()):
		var spot = save_spots.get_child(i)

		for child in spot.get_children():
			child.queue_free()

		if i >= saved_mons.size():
			continue

		var mon = saved_mons[i]

		if mon == null:
			continue

		spot.add_child(create_card(mon,i))

func create_card(mon:Equipment,index_num:int):
	var mon_card = card.instantiate()
	mon_card.item=mon
	mon_card.view_ammo=true
	mon_card.saved_index=index_num
	return mon_card
