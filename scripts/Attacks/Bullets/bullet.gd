extends CharacterBody2D

var base_speed: = 250.0
var speed=base_speed
var time_on_field: float = 0.0
var max_time_on_field: float = 0.4
var enemies_pierced: int = 0
var max_enemies_pierced: int = 1
var direction: Vector2 
var damage_done:= 1.0
var reach
var reach_check
var player
var bounce:=false
var bounced:=false
signal limit_reached
signal hit_enemy
signal shot
var shot_check:=0
var active := true

func bounces():
	bounce=true

func new_pierce(amount:int):
	max_enemies_pierced=amount

func new_speed(amount:float):
	speed=amount

func new_time(amount:float):
	max_time_on_field=amount

func set_player(node:Node2D):
	player=node

func _ready():
	reach=base_speed*max_time_on_field
	$HitBox.area_entered.connect(_on_area_entered)
	add_to_group("bullet")
	$HitBox.attack.damage_done=damage_done

func _on_area_entered(body):
	if body is HurtBox_Component and body.get_parent() is not Player_Unit:
		hit_enemy.emit()
		if body.get_parent().is_in_group("enemies"):
			# enemies_pierced+=1
			if bounce:
				var enemy = body.get_parent()
				direction = (global_position - enemy.global_position).normalized()
				bounced = true
	
func _physics_process(delta):
	if shot_check==0:
		shot.emit()
		shot_check+=1
	if not active:
		return
	time_on_field += delta
	if bounce:
		var collision = move_and_collide(direction * speed * delta)

		if collision:
			direction = direction.bounce(collision.get_normal()).normalized()

		if bounced:
			bounced = false

		velocity = direction * speed
	else:
		velocity = direction * speed
		move_and_slide()
	reach_check=speed*time_on_field
	if get_slide_collision_count()>0 and !bounce \
	# or enemies_pierced>=max_enemies_pierced \
	or reach<=reach_check:
		limit_reached.emit()
		queue_free()

func deactivate():
	active = false

	visible = false
	set_physics_process(false)
	set_process(false)

	$HitBox.set_deferred("monitoring", false)

func activate():
	active = true

	visible = true
	set_physics_process(true)
	set_process(true)

	$HitBox.set_deferred("monitoring", true)