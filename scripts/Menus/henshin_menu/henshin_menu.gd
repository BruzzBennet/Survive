extends Control

var was_pressed := true
var current_focused_button = null
var current_weapon
var current_suit
var ui
var located_in
var deck_size
var card_item_drop=preload("res://scenes/items/Mon_card_item.tscn")
var consume: PackedScene = preload("res://scenes/DiedExplosion.tscn")
var suit_stat_boost=GLOBAL.suit.stat_boost
var weapon_stat_boost=GLOBAL.weapon.stat_boost
var stats=GLOBAL.base_suit.stat_boost	
var unequip:=false
var buff_values:=[]
var no_manual_equip=GLOBAL.specific_card
# var total_level:=0

func _ready() -> void:
	deck_size=GLOBAL.deck.size()
	ui=get_tree().current_scene.get_node("HM/HenshinMenu/UI")
	update_deck()
	show_details(true)
	if !no_manual_equip:
		refresh_icons()	
		for child in %Panel.get_children():
			if child is Button:
				located_in=child.get_child(0).position.y
				child.focus_entered.connect(display_info.bind(child))
				child.focus_entered.connect(take_card.bind(child))
				child.focus_exited.connect(take_card.bind(child,false))

func refresh_icons():
	for child in %Panel.get_children():
		if child is Button:
			var card = child.get_child(0)
			if card.item_summoned == GLOBAL.weapon:
				current_weapon=card
				show_icon(card,"tool")
			elif card.item_summoned == GLOBAL.suit:
				current_suit=card
				show_icon(card,"suit")
			else:
				card.show_ammo()

func check_for_update():
	var suit=GLOBAL.suit.stat_boost
	var weapon=GLOBAL.weapon.stat_boost
	var current_stats=GLOBAL.base_suit.stat_boost
	if suit_stat_boost != suit \
	or weapon_stat_boost!=weapon\
	or stats != current_stats:
		show_details(true)
		stats=current_stats
		suit_stat_boost=suit
		weapon_stat_boost=weapon
	if GLOBAL.deck.size()!=deck_size:
		update_deck()
		refresh_icons()	
		deck_size=GLOBAL.deck.size()
		SCORE.save_deck()

func show_details(total:=false):
	if total:
		description("Level "+overall_level(),global_stat_showcase())
		if !unequip and $Screen.can_process()==true:
			$Screen.hide()
			$Screen.set_process(false)
	else:
		$Screen.set_process(true)
		$Screen.show()

func overall_level():
	var suit_level=0
	var weapon_level=0
	var suit=GLOBAL.suit
	var weapon=GLOBAL.weapon
	if suit not in [GLOBAL.base_weapon,GLOBAL.base_suit]:
		suit_level=suit.mon_level
	if weapon not in [GLOBAL.base_weapon,GLOBAL.base_suit]:
		weapon_level=weapon.mon_level
	var total_level=1+suit_level+weapon_level
	return str(total_level)

func global_stat_showcase():
		reset_buff_list()
		var desc=""
		var this_desc=""
		var suit=GLOBAL.show_stats_of(GLOBAL.suit)
		var weapon=GLOBAL.show_stats_of(GLOBAL.weapon)
		var base=GLOBAL.current_character()
		var bullet_speed_boost=weapon.bullet_speed_boost+suit.bullet_speed_boost+base.bullet_speed_boost
		var stamina_boost=weapon.stamina_boost+suit.stamina_boost+base.stamina_boost
		var bullet_power_boost=weapon.bullet_power_boost+suit.bullet_power_boost+base.bullet_power_boost
		var bullet_reach_boost = weapon.bullet_reach_boost+suit.bullet_reach_boost+base.bullet_reach_boost
		var defense_boost=weapon.defense_boost+suit.defense_boost+base.defense_boost
		# if get_player():
		# var check_this=GLOBAL.player_type.resource_path
		# match check_this:
		# 	GLOBAL.slasher:
		# 		bullet_power_boost+=1
		# 	GLOBAL.shooter:
		# 		bullet_reach_boost+=1
		# 	GLOBAL.dasher:
		# 		bullet_speed_boost+=1
		if bullet_speed_boost!=0:
			this_desc="SPD " + ifplus(bullet_speed_boost) + ".  "
			order_buff(bullet_speed_boost,this_desc)
		if stamina_boost!=0:
			this_desc="AMO " + ifplus(stamina_boost) + ".  "
			order_buff(stamina_boost,this_desc)
		if bullet_power_boost!=0:
			this_desc="SYZ " + ifplus(bullet_power_boost) + ".  "
			order_buff(bullet_power_boost,this_desc)
		if bullet_reach_boost!=0:
			this_desc="RCH " + ifplus(bullet_reach_boost) + ".  "
			order_buff(bullet_reach_boost,this_desc)
		if defense_boost!=0:
			this_desc="DEF " + ifplus(defense_boost) + ".  "
			order_buff(defense_boost,this_desc)
		if GLOBAL.suit.equipment_description:
			desc+="("+GLOBAL.suit.mon_name+") "+GLOBAL.suit.equipment_description + "\n"
		if GLOBAL.weapon.equipment_description:
			desc+="("+GLOBAL.weapon.mon_name+") "+GLOBAL.weapon.equipment_description + "\n"
		if buff_desc()=="" and desc=="":
			return "(NO Stat Boosts)"
		return buff_desc()+"\n"+desc

func reset_buff_list():
	buff_values=[]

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
		

func _physics_process(_delta: float):
	if !get_tree().paused:
		if !no_manual_equip:
			screen()
			for child in %Panel.get_children():
				if child is Button and child.has_focus():
					_play_or_discard(child)
		check_for_update()

func screen():
	# update_deck()
	if Input.is_action_just_pressed("henshin_menu"):
		if was_pressed:
			open_menu()
		else:
			close_menu()
			PLAYSFX.MenuSelect()

func open_menu():
	# update_deck()
	BGM.standBy()
	# show_ammo()
	%Panel/Card1.grab_focus()
	GLOBAL.about_to_henshin=true
	was_pressed=false
	show_details()

func close_menu():
	BGM.stop_standBy()
	# show_ammo(false)
	for i in %Panel.get_children():
		i.release_focus()
	GLOBAL.about_to_henshin=false
	was_pressed=true
	unequip=false
	show_details(true)
	
func take_card(button:Button,up=true):
	var card =  button.get_child(0)
	var dist = 6
	if up:
		tween_it(card,located_in-dist)
		# card.position.y = card.position.y-dist
	else:
		tween_it(card,located_in)
		# card.position.y=card.position.y+dist

func tween_it(node:Node,dist:int):
	var tween = create_tween()
	tween.tween_property(node, "position:y", dist, 0.25)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)

func _play_or_discard(button:Button):
	if button.get_child(0).visible == true:	
		var equipment =  button.get_child(0).item_summoned
		if Input.is_action_just_pressed("attack"):
			if GLOBAL.weapon == equipment:
				equip_weapon(button,false)
			if GLOBAL.suit != equipment:
				equip_suit(button)
				close_menu()
		elif Input.is_action_just_pressed("shoot"):
			if GLOBAL.suit == equipment:
				equip_suit(button,false)
			if GLOBAL.weapon != equipment:
				equip_weapon(button)
				close_menu()
		if Input.is_action_just_pressed("dash"):
			if GLOBAL.weapon == equipment:
				equip_weapon(button,false,false)
				update_deck()
				unequip=true
			elif GLOBAL.suit == equipment:
				equip_suit(button,false,false)
				update_deck()
				unequip=true
			else:
				discard(button)
				

func refresh_ammo_show(button,icon:String):
	button.show_ammo()
	var check
	match icon:
		"suit":
			check=GLOBAL.suit
		"tool":
			check=GLOBAL.weapon
		_:
			return
	if button.item_summoned == check:
		show_icon(button,icon)

func show_icon(button,icon:String):
	var equipment =  button.item_summoned
	var equipment_check
	match icon:
		"suit":
			equipment_check=GLOBAL.base_suit
		"tool":
			equipment_check=GLOBAL.base_weapon
		_:
			return
	if equipment==equipment_check:
		button.show_ammo()
	else:
		button.show_icon(icon)

func discard(button: Button):
		var body = get_player()
		var item =  button.get_child(0).item_summoned
		if GLOBAL.weapon == item:
			ui.set_weapon()
			unequip_weapon(body,GLOBAL.base_suit)
		if GLOBAL.suit == item:
			ui.set_suit()
			body.equip(GLOBAL.base_suit,GLOBAL.weapon)
		drop_card(item)
		GLOBAL.deck.erase(item)
		SCORE.save_deck()
		PLAYSFX.unequip()
		button.get_child(0).visible = false	


func drop_card(item_dropped:Equipment):
	var card_drop = card_item_drop.instantiate()
	card_drop.global_position=get_player().global_position
	var dist_1 = randi_range(1,30)
	var dist_x=plus_or_minus()
	var pos_x=card_drop.global_position.x+(dist_1*dist_x)
	var pos_y=card_drop.global_position.y+(45)
	var new_position=Vector2(pos_x,pos_y)
	card_drop.item=item_dropped
	card_drop.global_position=new_position
	get_tree().current_scene.add_child(card_drop)
	tween_drop(card_drop,new_position)
	GLOBAL.dropped_cards.append(card_drop)

func tween_drop(node:Node,dist:Vector2):
	var duration=0.25
	var tween_movement = create_tween()
	var sprite=node.get_node("CardNode")
	tween_movement.tween_property(sprite, "global_position", dist, duration)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)


func plus_or_minus():
	var dist = randi_range(0,1)
	if dist==0:
		dist=-1
	return dist
				

func get_player():
	for child in get_tree().current_scene.get_children():
		if child is Player_Unit:
			return child

func display_info(button: Button):
	if button.get_child(0).visible == true:
		var item =  button.get_child(0).item_summoned
		stat_info(item)
	else:
		description("","",-1,5,true)

func stat_info(item:Equipment):
	var desc = stat_shwocase(item.stat_boost)+item.equipment_description
	description(item.mon_name,desc,item.mon_level,item.mon_max_level, true)

func stat_shwocase(equipment:Stat_Boost):
		reset_buff_list()
		var desc=""
		if equipment.bullet_speed_boost!=0:
			desc="Bullet Speed " + ifplus(equipment.bullet_speed_boost) + ". "
			order_buff(equipment.bullet_speed_boost,desc)
		if equipment.stamina_boost!=0:
			desc="Ammo " + ifplus(equipment.stamina_boost) + ". "
			order_buff(equipment.stamina_boost,desc)
		if equipment.bullet_power_boost!=0:
			desc="Bullet Size " + ifplus(equipment.bullet_power_boost) + ". "
			order_buff(equipment.bullet_power_boost,desc)
		if equipment.bullet_reach_boost!=0:
			desc="Bullet Reach " + ifplus(equipment.bullet_reach_boost) + ". "
			order_buff(equipment.bullet_reach_boost,desc)
		if equipment.defense_boost!=0:
			desc="Defense " + ifplus(equipment.defense_boost) + ". "
			order_buff(equipment.defense_boost,desc)
		if buff_desc() == "":
			return ""
		else:
			return buff_desc() + "\n"

func ifplus(value:int):
	if value>0:
		return "+" + str(value)
	else:
		return str(value)

func description(item_name:String, desc:String,mon_level:int=-1,max_level:int=5,card=false):
	var title=$Label
	var desc_label=$Label2
	if card:
		title=$Screen/Label
		desc_label=$Screen/Label2
	if item_name=="" && desc=="":
		title.text=""
		desc_label.text=""
	elif mon_level<0:
		title.text=item_name
		desc_label.text=desc
	else:
		var level_text=" - Level " + str(mon_level) + "/" + str(max_level)
		if mon_level>=max_level:
			level_text= " MAX LEVEL"
		title.text=item_name + level_text
		desc_label.text=desc

func equip_suit(button,non_global:=true,redo:=true):
	if current_suit:
		refresh_ammo_show(current_suit,"tool")
	var body = get_player()
	show_icon(button.get_child(0),"suit")
	var equipment =  button.get_child(0).item_summoned
	current_suit=button.get_child(0)
	if !non_global:
		button.get_child(0).show_ammo()
		equipment=GLOBAL.base_suit
		if redo:
			equipment=GLOBAL.weapon
			current_suit=current_weapon
	if GLOBAL.suit != equipment:
		if equipment==GLOBAL.base_suit:
			PLAYSFX.unequip()
			ui.set_suit()
		else:
			henshin(body)
			ui.set_suit(equipment)
		ui.suit_ammo_setup(equipment)
	else:
		ui.set_suit()
		equipment = GLOBAL.base_suit
		PLAYSFX.unequip()
		ui.suit_ammo_setup(GLOBAL.base_suit)
		current_suit=null
	body.equip(equipment,GLOBAL.weapon)	


func equip_weapon(button,non_global:=true,redo:=true):
	if current_weapon:
		refresh_ammo_show(current_weapon,"suit")
	var body = get_player()
	var reset_weapon=false
	show_icon(button.get_child(0),"tool")
	var equipment =  button.get_child(0).item_summoned
	current_weapon=button.get_child(0)
	if !non_global:
		button.get_child(0).show_ammo()
		equipment=GLOBAL.base_suit
		if redo:
			equipment=GLOBAL.suit
			current_weapon=current_suit
	match GLOBAL.player_type:
		GLOBAL.base_player_type:
			if equipment==GLOBAL.base_suit:
				equipment=GLOBAL.base_weapon
				reset_weapon=true
				ui.set_weapon()
			else:
				ui.set_weapon(equipment)
			call_deferred("switch_weapon", equipment, body, GLOBAL.player_type2)
			henshin(body)
		GLOBAL.player_type2:
			if GLOBAL.weapon == equipment:
				# reset_weapon=true
				unequip_weapon(body,GLOBAL.base_weapon)
			else:
				if equipment==GLOBAL.base_suit:
					reset_weapon=true
					unequip_weapon(body,GLOBAL.base_weapon)
				else:
					if equipment==GLOBAL.base_suit:
						equipment=GLOBAL.base_weapon
					ui.set_weapon(equipment)
					body.equip(GLOBAL.suit,equipment)
					henshin(body)
	if reset_weapon:
		current_weapon=null
		

func unequip_weapon(body,template_weapon):
	ui.set_weapon()
	call_deferred("switch_weapon", template_weapon, body, GLOBAL.base_player_type)
	unequip=true
	PLAYSFX.unequip()


func switch_weapon(weapon,body,type):
	var player_scene=type
	var this_player = player_scene.instantiate()
	get_tree().current_scene.add_child(this_player)
	this_player.position = body.global_position
	body.queue_free()
	this_player.equip(GLOBAL.suit,weapon)
	GLOBAL.weapon=weapon
	GLOBAL.player_type=player_scene
	GLOBAL.player=this_player
	show_details(true)
	

func henshin(body):
	PLAYSFX.equip()
	explode(body)

func update_deck():
	var panel = %Panel
	var inventory = $Inventory
	var index_num=0
	for child in panel.get_children():
		if child is Button:
			child.get_child(0).visible = false

	for child in inventory.get_children():
		child.visible = false

	if GLOBAL.deck.size() > 0:
		for i in GLOBAL.deck:
			index_num+=1
			var card = panel.get_node("Card"+str(index_num)).get_child(0)
			card.visible=true
			card.setup(GLOBAL.deck[index_num-1])
			inventory.get_child(index_num-1).visible=true
	

func explode(here):
	var fx = consume.instantiate()
	if here:
		fx.global_position = here.global_position
		get_tree().current_scene.add_child(fx)
	# queue_free()
