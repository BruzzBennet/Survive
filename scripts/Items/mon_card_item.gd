extends Node2D
class_name MonCard

@export var item: Equipment
@export var duplicated:=false
var view_ammo:=false
var saved_index: int = -1
var mon_pod:=false
var buff_values=[]

func _ready() -> void:
	if duplicated:
		new_item(item)
	build_w_Mon(item)
	if view_ammo:
		show_ammo(item)
		
func show_ammo(equipment:Equipment):
	var ammo=$Ammo
	ammo.visible=true
	ammo.set_process(true)
	var max_ammo
	var current_ammo
	max_ammo=equipment.max_ammo
	current_ammo=equipment.current_ammo
	ammo.max_value=max_ammo
	ammo.value=current_ammo
	if current_ammo >= (max_ammo*6/10):
		set_color(Color(0.0,0.5,0.65,1.0))
	elif current_ammo >= (max_ammo*3/10):
		set_color(Color.YELLOW)
	else:
		set_color(Color.RED)
	
func set_color(color):
	var sb = $Ammo.get_theme_stylebox("fill") as StyleBoxFlat
	sb.bg_color=color

func build_w_Mon(this_one_item: Equipment):
	if GLOBAL.this_level=="res://resources/levels/mon_saver.tres":
		mon_pod=true

	if this_one_item.mon_sprite:
			$MonSpirit.build_Mon(this_one_item.mon_sprite)
	
	var this_name=this_one_item.mon_name
	if mon_pod:
		this_name+= "\nLevel " +  str(this_one_item.mon_level) + "/" + str(this_one_item.mon_max_level)
	
	description(this_name,stat_shwocase(this_one_item.stat_boost)+this_one_item.equipment_description)

func description(item_name:String, desc:String):
	$PanelContainer/Label.text=item_name + ":\n" + desc

func stat_shwocase(equipment:Stat_Boost):
		var desc=""
		var boost_name=""
		if equipment.bullet_speed_boost!=0:
			boost_name=buff_name("Bullet_Speed ","SPD ")
			desc=boost_name + ifplus(equipment.bullet_speed_boost) + ". "
			order_buff(equipment.bullet_speed_boost,desc)
		if equipment.stamina_boost!=0:
			boost_name=buff_name("Ammo ","AMO ")
			desc=boost_name + ifplus(equipment.stamina_boost) + ". "
			order_buff(equipment.stamina_boost,desc)
		if equipment.bullet_power_boost!=0:
			boost_name=buff_name("Bullet Pierce ","PRC ")
			desc=boost_name + ifplus(equipment.bullet_power_boost) + ". "
			order_buff(equipment.bullet_power_boost,desc)
		if equipment.bullet_reach_boost!=0:
			boost_name=buff_name("Bullet Reach ","RCH ")
			desc=boost_name + ifplus(equipment.bullet_reach_boost) + ". "
			order_buff(equipment.bullet_reach_boost,desc)
		if equipment.defense_boost!=0:
			boost_name=buff_name("Defense ","DEF ")
			desc=boost_name + ifplus(equipment.defense_boost) + ". "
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

func buff_name(normal_name:String,boost_name:String):
	var this_name = normal_name
	if mon_pod:
		this_name=boost_name
	return this_name

func ifplus(value:int):
	if value>0:
		return "+" + str(value)
	else:
		return str(value)

func new_item(this_one_item: Equipment):
	item=this_one_item.duplicate()

func item_icon_is(this_one_item: Item):
	var item_type: String
	var item_type_icon: String
	match this_one_item.item_is:
		this_one_item.item_type.normal_item:
			item_type="item"
		this_one_item.item_type.weapon:
			match this_one_item.weapon.weapon_type:
				Weapon.type.boot:
					item_type="boot"
				Weapon.type.gun:
					item_type="gun"
				Weapon.type.blade:
					item_type="blade"
		this_one_item.item_type.suit:
			item_type="suit"
	if item_type!="item":
		item_type_icon = "res://assets/cards/icons/"+item_type+".png"
		$CardNode/Type.texture=load(item_type_icon)

func _on_area_2d_body_entered(body) -> void:
	if body is Player_Unit:
		add_card()

func add_card():
	if GLOBAL.deck.size() < GLOBAL.deck_size:
			PLAYSFX.get_card()
			GLOBAL.add_card(item)
			if saved_index>=0:
				SCORE.remove_mon(saved_index)				
			queue_free()

func switch_weapon_to_item(body):
		match item.item_is:
			item.item_type.weapon:
				PLAYSFX.equip()
				if GLOBAL.weapon.weapon_type != item.weapon.weapon_type \
				# or GLOBAL.weapon==preload("res://resources/characters/Weapons/weaponless.tres")
				:
					call_deferred("switch_weapon", item.weapon, body)
				else:
					body.equip(GLOBAL.suit,item.weapon)
			item.item_type.suit:
				PLAYSFX.equip()
				body.equip(item.suit,GLOBAL.weapon)
		get_parent().get_parent().done()
