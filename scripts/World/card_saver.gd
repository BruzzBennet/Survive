extends Area2D

var add:=true

func _on_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if add:
		var card=area.get_parent()
		SCORE.save_mon(card.item)
		get_parent().show_saved_mons.call_deferred()
		card.queue_free()
