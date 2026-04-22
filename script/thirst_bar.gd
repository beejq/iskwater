extends ProgressBar

var parent
var max_value_amount
var min_value_amount

func _ready():
	parent = get_parent()
	max_value_amount = parent.thirst_max
	min_value_amount = parent.thirst_min
	
func _process(delta):
	self.value = parent.thirst
	if parent.thirst != max_value_amount:
		self.visible = true
		if parent.thirst == min_value_amount:
			self.visible = false
	else:
		self.visible = false
