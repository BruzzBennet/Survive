extends Node2D

@export var max_lvl: int = 5
@export var max_lvl_n = [13,31,17,18]
var grid_height=GLOBAL.map_v_size
var grid_width=GLOBAL.map_h_size
var map_texture
var tile_maps =[
			"res://assets/Tiles/Tiles.png",
			"res://assets/Tiles/Tiles1.png",
			"res://assets/Tiles/Tiles2.png",
			"res://assets/Tiles/Tiles3.png",
			"res://assets/Tiles/Tiles4.png",
			"res://assets/Tiles/Tiles5.png"
		]
var base_section=preload("res://assets/maps/Sections/Level0_0.tscn")
var spawn_points = []
var enemies = []
var portal_points = []
var level_treshold = 3

func _ready() -> void:
	map_texture=load(tile_maps[randi_range(0, tile_maps.size() - 1)])
	# $Map.tile_set.get_source(4).texture = map_texture
	create_map()
	spawn(1,GLOBAL.starting_enemy_amount,[],[])

func create_map():
	for h_tile in grid_height: for w_tile in grid_width:
		var grid_section=Vector2(w_tile*128,h_tile*128)
		var difficulty = randi_range(0,(12))
		var lvl
		if difficulty < 8:
			lvl = 0
		elif difficulty < 10:
			lvl = 1
		elif difficulty < 11:
			lvl = 2
		else:
			lvl=3
		var lvl_n = max_lvl_n[lvl]
		var n = randi_range(0,lvl_n)
		var section_path="res://assets/maps/Sections/Level" + str(lvl) + "_" + str(n) + ".tscn"
		var section=load(section_path)
		if !section:
			section=base_section
	
		var instance = section.instantiate()
		instance.position = grid_section
		add_child(instance)
		instance.tile_set.get_source(4).texture=map_texture
		spawn_points.append(instance)

func spawn(players: int, enemy_amount: int, spawned_already: Array, items_spawned:Array):
	var times: = 0
	var max_current_level=round((GLOBAL.current_level+level_treshold)/(level_treshold*2))
	for instance in spawn_points:	
		var spawner = instance.get_node_or_null("Spawner")
		if spawner:
			if times == ((spawn_points.size()/2)):
				if players > 0:
					spawner.spawn_player()
					players -= 1
					spawned_already.append(spawner)
				portal_points.append(spawner.global_position)
			times +=1
			var type = randi_range(0,2)		
			if type == 0 && enemy_amount>0:
			# and spawned_already.size()<(grid_height*grid_width)-1:
				spawn_enemy(spawner,enemy_amount,max_current_level)
				enemy_amount -= 1
				spawned_already.append(spawner)
		else:
			print("Spawner not found")
		var item = instance.get_node_or_null("Item")
		if item && items_spawned.size()<3:
			if randi_range(0,1) == 0:
				item.spawn_item()	
		if players <= 0 and enemy_amount <= 0:
			break

func next_level():
	GLOBAL.current_level += 1
	# var enemy_amount=GLOBAL.starting_enemy_amount + (GLOBAL.current_level/level_treshold)
	if randi_range(0,1) == 0:
		spawn_points.pick_random().get_node("Spawner").spawn_item()
	spawn_enemy(spawn_points.pick_random().get_node("Spawner"), 1, GLOBAL.current_level)

func spawn_enemy(spawner,enemy_amount,max_current_level):
	var enemy_level=0
	if GLOBAL.current_level < (level_treshold*2):
		enemy_level=1
	else:
		var max_level=clamp(max_current_level,1,max_lvl)
		enemy_level= randi_range(1, max_level)
		if enemy_level > enemy_amount:
			enemy_level=enemy_level-enemy_amount	
	spawner.spawn_enemy(enemy_level)
