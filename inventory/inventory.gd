extends Resource

class_name Inv

signal update

var money: int = 20

@export var slots: Array[InvSlot]

func insert(item: InvItem):
	var itemslots = slots.filter(func(slot): return slot.item == item) #returns containing slot
	if !itemslots.is_empty():
		itemslots[0].amount += 1
	else:
		var emptyslots = slots.filter(func(slot): return slot.item == null) #returns empty slot
		if !emptyslots.is_empty():
			emptyslots[0].item = item
			emptyslots[0].amount = 1
	update.emit()

func sell(item: InvItem):
	var itemslots = slots.filter(func(slot): return slot.item == item)
	if !itemslots.is_empty():
		itemslots[0].amount -= 1
		money = money + itemslots[0].item.cost
		print("Gained " + str(itemslots[0].item.cost) + ". Total money: " + str(money))
		if itemslots[0].amount == 0:
			slots.erase(itemslots[0])
	else:
		if itemslots.is_empty():
			print("No scraps left...")
	update.emit()
	
func remove_item_by_name(item_name: String):
	var itemslots = slots.filter(func(slot): return slot.item != null and slot.item.name.to_lower() == item_name.to_lower())

	if !itemslots.is_empty():
		itemslots[0].amount -= 1  
		print("Removed 1 " + item_name + ". Remaining: " + str(itemslots[0].amount))
		
		if itemslots[0].amount <= 0:
			print("No more " + item_name + ", clearing slot!")
			itemslots[0].item = null  

		update.emit()
	else:
		print("No " + item_name + " left!")
		
func has_item_by_name(name: String) -> bool:
	for slot in slots:
		if slot.item != null and slot.item.name.to_lower() == name.to_lower():
			return true
	return false

#func remove_apple(item: InvItem):
	#var itemslots = slots.filter(func(slot): return slot.item != null and slot.item.name.to_lower() == "apple") 
	#
	#if !itemslots.is_empty():
		#itemslots[0].amount -= 1  
		#print("Removed 1 apple. Remaining: " + str(itemslots[0].amount))
		#
		#if itemslots[0].amount <= 0:
			#print("No more apples, clearing slot!")
			#itemslots[0].item = null  
#
		#update.emit()
	#else:
		#print("No apples left!")
