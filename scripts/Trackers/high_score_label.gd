extends Label


func _ready() -> void:
	self.text= "High Score: " + str(SCORE.highest)

	
