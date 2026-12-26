extends Node2D
class_name MonCard

@export var item: Equipment
@export var duplicated:=false
var view_ammo:=false
var saved_index: int = -1
var mon_pod:=false
var buff_values=[]
var item_type=""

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

	if GLOBAL.specific_card:
		assign_type(this_one_item)
	
	description(this_name,stat_shwocase(this_one_item.stat_boost)+this_one_item.equipment_description)

func description(item_name:String, desc:String):
	$PanelContainer/Label.text=item_name + ":\n" + desc

func stat_shwocase(equipment:Stat_Boost):
		var boost_name=""
		if equipment.bullet_speed_boost!=0 or item_type=="boot":
			boost_name=buff_name("Bullet Speed ","SPD ")
			get_stat_desc(boost_name,equipment.bullet_speed_boost,"boot")
		if equipment.stamina_boost!=0 or item_type=="arm":
			boost_name=buff_name("Ammo ","AMO ")
			get_stat_desc(boost_name,equipment.stamina_boost,"arm")
		if equipment.bullet_power_boost!=0 or item_type=="blade":
			boost_name=buff_name("Bullet Size ","SYZ ")
			get_stat_desc(boost_name,equipment.bullet_power_boost,"blade")
		if equipment.bullet_reach_boost!=0 or item_type=="gun":
			boost_name=buff_name("Bullet Reach ","RCH ")
			get_stat_desc(boost_name,equipment.bullet_reach_boost,"gun")
		if equipment.defense_boost!=0:
			boost_name=buff_name("Defense ","DEF ")
			get_stat_desc(boost_name,equipment.defense_boost)
		if buff_desc() == "":
			return buff_desc()
		else:
			return buff_desc() + "\n"

func get_stat_desc(stat_name:String, stat_value:int, _boost_weapon:String=" "):
	# if item_type==boost_weapon:
	# 	stat_value+=1
	var desc=stat_name + ifplus(stat_value) + ". "
	order_buff(stat_value,desc)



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

func assign_type(this_one_item: Equipment):
	item_type=get_type(this_one_item)
	var new_stat_boost=this_one_item.stat_boost.duplicate()
	var item_type_icon: String
	if item_type!="":
		match item_type:
			"blade":
				this_one_item.equipment_type=Equipment.type.blade
				new_stat_boost.bullet_power_boost+=1
			"gun":
				this_one_item.equipment_type=Equipment.type.gun
				new_stat_boost.bullet_reach_boost+=1
			"boot":
				this_one_item.equipment_type=Equipment.type.boot
				new_stat_boost.bullet_speed_boost+=1
			"suit":
				this_one_item.equipment_type=Equipment.type.suit
			"arm":
				this_one_item.equipment_type=Equipment.type.arm
				new_stat_boost.ammo_boost+=1
		this_one_item.stat_boost = new_stat_boost
		item_type_icon = "res://assets/cards/icons/"+item_type+".png"
		$CardNode/Type.texture=load(item_type_icon)

func get_type(this_item:Equipment):
	var equipment_available=[]
	var has_suit:=false
	if this_item.helmet:
		equipment_available.append("suit")
		has_suit=true
	if this_item.blade_sprite:
		equipment_available.append("blade")
	if this_item.gun_sprite:
		equipment_available.append("gun")
	if this_item.boot_sprite:
		equipment_available.append("boot")
	if this_item.arm_sprite:
		equipment_available.append("arm")

	if equipment_available.size() > 0:
		if has_suit and randi_range(0,3)==0:
			return "suit"
		return equipment_available.pick_random()
	else:
		return "none"


func _on_area_2d_body_entered(body) -> void:
	if body is Player_Unit:
		if GLOBAL.specific_card:
			switch_equipment(body)
		else:
			add_card()

func add_card():
	if GLOBAL.deck.size() < GLOBAL.deck_size:
			PLAYSFX.get_card()
			GLOBAL.add_card(item)
			if saved_index>=0:
				SCORE.remove_mon(saved_index)				
			queue_free()

func switch_equipment(body):
	var weapon_type=""
	PLAYSFX.equip()
	match item_type:
		"suit":
			body.equip(item,GLOBAL.weapon)
		"blade":
			weapon_type=GLOBAL.slasher
		"gun":
			weapon_type=GLOBAL.shooter
		"boot":
			weapon_type=GLOBAL.dasher
	if item_type!="suit":
		call_deferred("switch_weapon",item, weapon_type, body)
	queue_free()

func switch_weapon(weapon,type,body):
	var player_scene=load(type)
	var this_player = player_scene.instantiate()
	get_tree().current_scene.add_child(this_player)
	this_player.position = body.global_position
	body.queue_free()
	this_player.equip(GLOBAL.suit,weapon)
	GLOBAL.player_type=player_scene
	GLOBAL.player=this_player
