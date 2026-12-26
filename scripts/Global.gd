extends Node

var map_h_size:=9
var map_v_size:=7
var specific_card:=true
var starting_level="res://scenes/worlds/start_world.tscn"

var base_weapon=preload("res://resources/Mons/sergyo.tres")
var base_suit=base_weapon
var base_stats=base_suit.stat_boost.duplicate()
var base_health:=100
var base_enemy_amount: = 9
var base_ammo: = 0.65
var base_defense:=14.0
# var mon_max_level:=7

var weaponless = "res://scenes/PlayerTypes/weaponless.tscn"
var shooter= "res://scenes/PlayerTypes/Shooter.tscn"
var dasher = "res://scenes/PlayerTypes/Dasher.tscn"
var slasher = "res://scenes/PlayerTypes/Slasher.tscn"
var base_player_type=load(weaponless)

var player_type=base_player_type
var player_type2=load(slasher)
var weapon: Equipment = base_weapon
var suit: Equipment = base_suit
var current_level:= 0
var starting_enemy_amount= base_enemy_amount
var increase_dificulty: float = 0.0
var max_speed: float = 200
var health=base_health
var melee_damage = 2.0
var defense = base_defense
var ammo = base_ammo
var about_to_henshin:=false
var weapon_item
var suit_item
var music_on:=true
var sfx_on:=true
var last_level=null
var this_level="res://resources/levels/tutorial.tres"
var player=null
var dropped_cards=[]

func mute_music():
	var bus_index = AudioServer.get_bus_index("Music")
	if GLOBAL.music_on:
		AudioServer.set_bus_mute(bus_index, true)
		GLOBAL.music_on=false
	else:
		AudioServer.set_bus_mute(bus_index, false)
		GLOBAL.music_on=true

func mute_sfx():
	var bus_index = AudioServer.get_bus_index("SFX")
	if GLOBAL.sfx_on:
		AudioServer.set_bus_mute(bus_index, true)
		GLOBAL.sfx_on=false
	else:
		AudioServer.set_bus_mute(bus_index, false)
		GLOBAL.sfx_on=true

var deck: Array[Equipment]
var deck_size:= 3

func current_character():
		return base_suit.stat_boost

func show_stats_of(equipment:Equipment):
	if equipment in [base_suit, base_weapon]:
		return Stat_Boost.new()
	return equipment.stat_boost

func add_card(this_card:Equipment):
	if deck.size() < deck_size:
		deck.append(this_card)
		SCORE.save_deck()

func remove_dropped_cards():
	if dropped_cards.size()>0:
		for i in dropped_cards:
			if is_instance_valid(i):
				i.queue_free()
		dropped_cards.clear()

func restart():
	SCORE.heal_mons()
	SCORE.actual=0
	player_type=base_player_type
	weapon = base_weapon
	suit= base_suit
	suit.stat_boost=base_stats
	weapon.stat_boost=base_stats
	starting_enemy_amount= base_enemy_amount
	increase_dificulty = 0.0
	max_speed = 200
	health=base_health
	melee_damage = 2.0
	defense = base_defense
	ammo = base_ammo
	current_level= 0
	about_to_henshin=false
	last_level=null


var items=[
	preload("res://scenes/items/coin.tscn"),
	preload("res://scenes/items/recharge_item.tscn")
	]

var zoo=[
	preload("res://scenes/enemies/icie.tscn"),
	preload("res://scenes/enemies/chomwing.tscn"),
	preload("res://scenes/enemies/Minole.tscn"),
	preload("res://scenes/enemies/pucklam.tscn"),
	preload("res://scenes/pozzap.tscn"),
	preload("res://scenes/enemies/Bombry.tscn"),
	preload("res://scenes/enemies/clamik.tscn"),
	preload("res://scenes/enemies/bubbler.tscn"),
	preload("res://scenes/opozzap.tscn")
]

var mimin=[
	preload("res://scenes/enemies/miminrage.tscn"),
	preload("res://scenes/enemies/miminfast.tscn"),
	preload("res://scenes/enemies/miminzombie.tscn"),
	preload("res://scenes/enemies/miminflyer.tscn"),
	preload("res://scenes/enemies/mimintank.tscn")
]

var human=[
	preload("res://resources/humans/Grayce.tres"),
	preload("res://resources/humans/Zamuel.tres"),
	preload("res://resources/humans/Aphis.tres"),
	preload("res://resources/humans/Lyanne.tres"),
	preload("res://resources/humans/Zalma.tres"),
	preload("res://resources/humans/Aryth.tres"),
	preload("res://resources/humans/Lyan.tres"),
	preload("res://resources/humans/Bowry.tres"),
	preload("res://resources/humans/Lexann.tres"),
	preload("res://resources/humans/Eslie.tres"),
	preload("res://resources/humans/Bryden.tres"),
	preload("res://resources/humans/Zamantha.tres"),
	preload("res://resources/humans/Zamatha.tres"),
	preload("res://resources/humans/Daviel.tres"),
	preload("res://resources/humans/Valila.tres"),
	preload("res://resources/humans/Leoh.tres"),
	preload("res://resources/humans/Trey.tres"),
	preload("res://resources/humans/Flix.tres"),
	preload("res://resources/humans/Lya.tres"),
	preload("res://resources/humans/Tati.tres")
]

func get_movement_limits():
	var margin=12
	var limit_right = 640
	var limit_bottom = 320
	if get_tree().current_scene.scene_file_path == "res://scenes/worlds/rng_world.tscn":
		limit_right = GLOBAL.map_h_size * 128 
		limit_bottom = GLOBAL.map_v_size * 128
	return [Vector2(margin, margin), Vector2(limit_right - margin, limit_bottom - margin)]
	
var died_fx:= preload("res://scenes/DiedExplosion.tscn")
var hurt_fx:= preload("res://scenes/hurtParticles.tscn")
var card:=preload("res://scenes/items/Mon_card_item.tscn")
var stat_boost:=preload("res://scenes/items/boost_item.tscn")
