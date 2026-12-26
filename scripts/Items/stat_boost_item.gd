extends Node2D

@export var item:Stat_Boost
@export var weapon:=true
var human_only:=GLOBAL.specific_card

func _ready() -> void:
	build(item)

func build(this_boost:Stat_Boost):
	# if boost.mon_sprite:
	# 	$MonSpirit.build_Mon(boost.mon_sprite)
	item=this_boost
	var item_is = "to equipped Weapon"
	var term="Give "
	if human_only:
		item_is=""
		term="Get "
	elif !weapon:
		item_is="to equipped Suit"
	$Label.text= "LEVEL UP!\n" + term + stat_shwocase(this_boost) + item_is
	
func stat_shwocase(equipment:Stat_Boost):
	var desc=""
	if equipment:
		if equipment.bullet_speed_boost!=0:
			desc+="Bullet Speed " + ifplus(equipment.bullet_speed_boost) + ". " + "\n"
		if equipment.stamina_boost!=0:
			desc+="Ammo " + ifplus(equipment.stamina_boost) + ". " + "\n"
		if equipment.bullet_power_boost!=0:
			desc+="Bullet Size " + ifplus(equipment.bullet_power_boost) + ". " + "\n"
		if equipment.bullet_reach_boost!=0:
			desc+="Bullet Reach " + ifplus(equipment.bullet_reach_boost) + ". " + "\n"
		if equipment.defense_boost!=0:
			desc+="Defense " + ifplus(equipment.defense_boost) + ". " + "\n"
		return desc

func ifplus(value:int):
	if value>0:
		return "+" + str(value)
	else:
		return str(value)

func _on_area_2d_body_entered(body: Node2D) -> void:
	var equipment
	if body is Player_Unit:
		if human_only:
			GLOBAL.base_suit=boost(GLOBAL.base_suit)
			await body.stats_setup()
		else:
			if weapon:
				if GLOBAL.weapon==GLOBAL.base_weapon:
					extra_points()
					return
				equipment=body.weapon
			else:
				if GLOBAL.suit==GLOBAL.base_suit:
					extra_points()
					return
				equipment=body.suit

			if equipment.mon_level<equipment.mon_max_level:	
				equipment=boost(equipment)
				if weapon:
					await body.stats_setup(GLOBAL.suit,equipment)
				else:
					await body.stats_setup(equipment,GLOBAL.weapon)
			else:
				extra_points()
		queue_free()
		
func boost(equipment:Equipment):
	var stat_boost=item
	var boost_this=equipment.stat_boost.duplicate()
	if stat_boost.bullet_speed_boost!=0:
		boost_this.bullet_speed_boost+=stat_boost.bullet_speed_boost
	if stat_boost.stamina_boost!=0:
		boost_this.stamina_boost+=stat_boost.stamina_boost
	if stat_boost.bullet_power_boost!=0:
		boost_this.bullet_power_boost+=stat_boost.bullet_power_boost
	if stat_boost.bullet_reach_boost!=0:
		boost_this.bullet_reach_boost+=stat_boost.bullet_reach_boost
	if stat_boost.defense_boost!=0:
		boost_this.defense_boost+=stat_boost.defense_boost
	
	equipment.stat_boost=boost_this
	if !human_only:
		equipment.mon_level+=1

	PLAYSFX.recover()
	return equipment

func extra_points():
	PLAYSFX.pick_coin()
	SCORE.actual+=250
