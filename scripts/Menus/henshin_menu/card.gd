extends Node2D

@export var item_summoned: Equipment
var item_name
var item_description
var item_type:= ""
var item_type_icon: String
var current_level:=1

func _ready():
	# print("ready to setup item!")
	if item_summoned:
		setup(item_summoned)

func _process(_delta):
	if item_summoned and item_summoned.mon_level!=current_level:
		show_level(item_summoned)

func get_item():
	return item_summoned

func setup(item:Equipment):
	item_summoned=item
	if get_node_or_null("Mon") and item.mon_sprite:
		$Mon.texture=item.mon_sprite
	item_name = item.mon_name
	item_description = item.equipment_description
	show_level(item)
	# show_icon(item)
	if get_node_or_null("Ammo"):
		setup_ammo(item)

func show_level(item:Equipment):
	current_level=item.mon_level
	var max_level=item.mon_max_level
	var level_text=str(current_level) + "/" + str(max_level)
	# if current_level>=max_level:
	# 	level_text= " MAX LVL"
	$Label.text=level_text

func show_icon(equipment:String):
	item_icon(equipment)
	$Type.visible=true
	$Ammo.visible=false

func show_ammo():
	$Mon.position=Vector2(0,-1)
	$Type.visible=false
	$Ammo.visible=true

func setup_ammo(item:Equipment):
	var max_ammo
	var current_ammo
	max_ammo=item.max_ammo
	current_ammo=item.current_ammo
	$Ammo.max_value=max_ammo
	$Ammo.value=current_ammo
	if current_ammo >= (max_ammo*6/10):
		set_color(Color(0.0,0.5,0.65,1.0))
	elif current_ammo >= (max_ammo*3/10):
		set_color(Color.YELLOW)
	else:
		set_color(Color.RED)

func update_ammo():
	var current_ammo=item_summoned.current_ammo
	var max_ammo=item_summoned.max_ammo
	$Ammo.value=current_ammo
	if current_ammo >= (max_ammo*6/10):
		set_color(Color(0.0,0.5,0.65,1.0))
	elif current_ammo >= (max_ammo*3/10):
		set_color(Color.YELLOW)
	else:
		# if current_ammo <= (max_ammo*3/10) and current_ammo >= (max_ammo*2/10):
		# PLAYSFX.alert()
		set_color(Color.RED)		

func set_color(color):
	var sb = $Ammo.get_theme_stylebox("fill") as StyleBoxFlat
	sb.bg_color=color

func item_icon(item:String):
	if item!="":
		$Mon.position=Vector2(0,-3)
		item_type_icon = "res://assets/cards/icons/"+item+".png"
		if item_type_icon:
			$Type.texture=load(item_type_icon)

func item_icon_is(item: Equipment):
	match item.equipment_type:
		Equipment.type.suit:
			item_type="suit"
		Equipment.type.blade:
			item_type="blade"
		Equipment.type.gun:
			item_type="gun"
		Equipment.type.boot:
			item_type="boot"
		Equipment.type.arm:
			item_type="arm"
	if item_type!="":
		item_type_icon = "res://assets/cards/icons/"+item_type+".png"
		if item_type_icon:
			$Type.texture=load(item_type_icon)
