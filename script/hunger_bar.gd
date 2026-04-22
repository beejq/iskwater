extends ProgressBar

var parent
var max_value_amount
var min_value_amount

func _ready():
	parent = get_parent()
	max_value_amount = parent.hunger_max
	min_value_amount = parent.hunger_min
	
func _process(delta):
	self.value = parent.hunger
	if parent.hunger != max_value_amount:
		self.visible = true
		if parent.hunger == min_value_amount:
			self.visible = false
	else:
		self.visible = false
