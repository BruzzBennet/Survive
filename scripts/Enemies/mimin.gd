extends CharacterBody2D

func _ready():
    $AnimationPlayer.play("Idle_3")
    $EnemyMovement.set_physics_process(false)
    await get_tree().create_timer(1.75).timeout
    $AttackBox.play_attack_sfx()
    $EnemyMovement.set_physics_process(true)