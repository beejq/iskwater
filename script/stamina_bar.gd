extends ProgressBar

var parent
var max_value_amount
var min_value_amount

func _ready():
	parent = get_parent()
	max_value_amount = parent.stamina_max
	min_value_amount = parent.stamina_min
	
func _process(delta):
	self.value = parent.stamina
	if parent.stamina != max_value_amount:
		self.visible = true
		if parent.stamina == min_value_amount:
			self.visible = false
	else:
		self.visible = false
