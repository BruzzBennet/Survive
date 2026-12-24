extends Node2D

@export var character: Equipment
var buff_values=[]

func _ready() -> void:
	$Sprite/Head/color.modulate=Color(0,0.5,0.5,0.5)
	$Sprite/Body/color.modulate=Color(0,0.5,0.5,0.5)
	set_character(character)

func set_character(this_character:Equipment):
	character=this_character
	$Sprite/Head.texture=character.helmet
	var this_name=this_character.mon_name
	var this_one_item=this_character
	description(this_name,stat_shwocase(this_one_item.stat_boost)+this_one_item.equipment_description)

func description(item_name:String, desc:String):
	$Label.text=item_name + ":\n" + desc

func stat_shwocase(equipment:Stat_Boost):
		var desc=""
		buff_values=[]
		if equipment.bullet_speed_boost!=0:
			desc="SPD " + ifplus(equipment.bullet_speed_boost) + ". "
			order_buff(equipment.bullet_speed_boost,desc)
		if equipment.stamina_boost!=0:
			desc="AMO " + ifplus(equipment.stamina_boost) + ". "
			order_buff(equipment.stamina_boost,desc)
		if equipment.bullet_power_boost!=0:
			desc="PRC " + ifplus(equipment.bullet_power_boost) + ". "
			order_buff(equipment.bullet_power_boost,desc)
		if equipment.bullet_reach_boost!=0:
			desc="RCH " + ifplus(equipment.bullet_reach_boost) + ". "
			order_buff(equipment.bullet_reach_boost,desc)
		if equipment.defense_boost!=0:
			desc="DEF " + ifplus(equipment.defense_boost) + ". "
			order_buff(equipment.defense_boost,desc)
		if buff_desc() == "":
			return buff_desc()
		else:
			return buff_desc() + "\n"

func order_buff(value:int, desc:String):
	var boost={
		"value":value,
		"desc":desc
	}
	buff_values.append(boost)
	buff_values.sort_custom(func(a,b): return a["value"] > b["value"])

func buff_desc():
	var desc=""
	for i in buff_values:
		desc+=str(i.desc)
	return desc

func ifplus(value:int):
	if value>0:
		return "+" + str(value)
	else:
		return str(value)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player_Unit:
		var base_suit=GLOBAL.base_suit
		var base_weapon=GLOBAL.base_weapon
		GLOBAL.base_suit=character
		GLOBAL.base_weapon=character
		if GLOBAL.weapon == base_weapon:
			GLOBAL.weapon=GLOBAL.base_weapon
		if GLOBAL.suit==base_suit:
			body.equip_suit(character)		
		body.stats_setup()
		get_tree().current_scene.get_node("HM/HenshinMenu").show_details(true)
		var this_world=get_parent().get_parent().get_parent()
		body.global_position=this_world.get_node("Door").global_position
		PLAYSFX.equip()
		body.explode_fx()
		set_character(base_suit)

