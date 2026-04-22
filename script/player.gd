extends CharacterBody2D

class_name playerclass
@export var inv: Inv

signal survival_time_updated(time)

var survival_time = 0.0 # Time the player has survived
var score = 0
@onready var survival_timer = $SurvivalTimer

var speed = 200 #Old value 60
var player_state
var currency: int = 20
var bow_equipped = false
var bow_cooldown = true
var arrow = preload("res://scene/arrow.tscn")
var mouse_loc_from_player = null
var is_sprinting = false

var health = 100
var health_max = 100
var health_min = 0
var stamina = 100
var stamina_max = 100
var stamina_min = 0
var thirst = 100
var thirst_max = 100
var thirst_min = 0
var hunger = 100
var hunger_max = 100
var hunger_min = 0

var enemy_inattack_range = false
var enemy_attack_cooldown = true
var player_alive = true
var is_stamina_debuffed = false

var attack_ip = false

var is_boosted = false

func _ready():
	survival_timer.start()
	print("Player Ready")

func _physics_process(delta):
	enemy_attack()
	mouse_loc_from_player = get_global_mouse_position() - self.position
	
	var direction = Input.get_vector("left", "right", "up", "down")
	

	if player_alive:

		survival_time += delta
		score = int(survival_time)
		emit_signal("survival_time_updated", survival_time)
			
	if health <= 0:
		player_alive = false #add end screen
		health = 0
		print("player died")
		get_tree().change_scene_to_file("res://scene/game over menu.tscn")
		game_over()
	
	if direction.x == 0 and direction.y == 0:
		player_state = "idle"
	elif direction.x != 0 or direction.y != 0:
		player_state = "walking"
				
	velocity = direction * speed
	move_and_slide()
		
	if Input.is_action_just_pressed("e"):
			bow_equipped = !bow_equipped
			if !bow_equipped:
				if is_boosted:
					speed = 200
				else:
					speed = 60			
	
	var mouse_pos = get_global_mouse_position()
	$Marker2D.look_at(mouse_pos)
	
	if Input.is_action_just_pressed("left_click") and bow_equipped and bow_cooldown:
		bow_cooldown = false
		var arrow_instance = arrow.instantiate()
		arrow_instance.rotation = $Marker2D.rotation
		arrow_instance.global_position = $Marker2D.global_position
		add_child(arrow_instance)
		
		await get_tree().create_timer(0.4).timeout
		bow_cooldown = true
		
	#if Input.is_action_pressed("shift") and stamina > 0 and !bow_equipped:
		#speed = 90
		#stamina = stamina - 30 * delta
		#stamina = max(stamina, 0)
	#else:
		#speed = 60 #Old Value 60
		#stamina = min(stamina + 10 * delta, stamina_max)
		
	if Input.is_action_pressed("shift") and stamina > 0 and !bow_equipped:
		if !is_boosted:
			speed = 90
		stamina = stamina - 30 * delta
		stamina = max(stamina, 0)
	else:
		if !is_boosted:
			speed = 60
		stamina = min(stamina + 10 * delta, stamina_max)
		
	play_anim(direction)
	
	thirst = max(thirst - 1 * delta, 0) #0.5
	hunger = max(hunger - 1 * delta, 0)
	
	if thirst <= 0:
		health = health - 1 * delta
	
	if hunger <= 0:
		health = health - 1 * delta
	
	if (thirst <= 0 or hunger <= 0) and !is_stamina_debuffed:
		health = health - 55 * delta
		stamina_debuff()
		is_stamina_debuffed = true

	if thirst > 20 and hunger > 20 and is_stamina_debuffed:
		remove_stamina_debuff()
		is_stamina_debuffed = false
		
	if thirst == 0 and hunger == 0:
		health = 0
		
	if Input.is_action_just_pressed("left_click"):
		melee(direction)
		
	if Input.is_action_just_pressed("t"):
		if inv.has_item_by_name("sting"):
			print("Drank Sting! Speed boosted!")
			sting_boost()
			inv.remove_item_by_name("sting")
		else:
			print("No Sting left!")

	if Input.is_action_just_pressed("2"):
		var cookedpagpag_slot = inv.slots.filter(func(slot):
			return slot.item != null and slot.item.name.to_lower() == "cookedpagpag"
		)
		if !cookedpagpag_slot.is_empty():
			print("ate pagpag")
			health = min(health - 10, health_max)
			hunger = min(hunger + 10, thirst_max)
			inv.remove_item_by_name("cookedpagpag")
		else:
			print("no cookedpagpag")
	
func play_anim(dir):
	if !bow_equipped:
		if attack_ip == false:
			if player_state == "idle":
				$AnimatedSprite2D.play("idle")
			if player_state == "walking":
				if dir.y == -1:
					$AnimatedSprite2D.play("n-walk")
				if dir.x == 1:
					$AnimatedSprite2D.play("e-walk")
				if dir.y == 1:
					$AnimatedSprite2D.play("s-walk")			
				if dir.x == -1:
					$AnimatedSprite2D.play("w-walk")	
				
				if dir.x > 0.5 and dir.y < -0.5:
					$AnimatedSprite2D.play("ne-walk")		
				if dir.x > 0.5 and dir.y > 0.5:
					$AnimatedSprite2D.play("se-walk")		
				if dir.x < -0.5 and dir.y > 0.5:
					$AnimatedSprite2D.play("sw-walk")		
				if dir.x < -0.5 and dir.y < -0.5:
					$AnimatedSprite2D.play("nw-walk")
	if bow_equipped:
		speed = 0
		if mouse_loc_from_player.x >= -25 and mouse_loc_from_player.x <= 25 and mouse_loc_from_player.y < 0:
			$AnimatedSprite2D.play("n-attack")
		if mouse_loc_from_player.y >= -25 and mouse_loc_from_player.y <= 25 and mouse_loc_from_player.x > 0:
			$AnimatedSprite2D.play("e-attack")
		if mouse_loc_from_player.x >= -25 and mouse_loc_from_player.x <= 25 and mouse_loc_from_player.y > 0:
			$AnimatedSprite2D.play("s-attack")
		if mouse_loc_from_player.y >= -25 and mouse_loc_from_player.y <= 25 and mouse_loc_from_player.x < 0:
			$AnimatedSprite2D.play("w-attack")
			
		if mouse_loc_from_player.x >= 25 and mouse_loc_from_player.y <= -25:
			$AnimatedSprite2D.play("ne-attack")
		if mouse_loc_from_player.x >= 0.5 and mouse_loc_from_player.y >= 25:
			$AnimatedSprite2D.play("se-attack")
		if mouse_loc_from_player.x <= -0.5 and mouse_loc_from_player.y >= 25:
			$AnimatedSprite2D.play("sw-attack")
		if mouse_loc_from_player.x <= -25 and mouse_loc_from_player.y <= -25:
			$AnimatedSprite2D.play("nw-attack")
			
	if Input.is_action_just_pressed("1"):
		#print("Checking for apples before healing:")
		#for slot in inv.slots:
			#if slot.item != null:
				#print(slot.item.name + " x" + str(slot.amount))

		# Find an apple slot by name instead of object reference
		var apple_slot = inv.slots.filter(func(slot): return slot.item != null and slot.item.name.to_lower() == "apple")
		
		if !apple_slot.is_empty():
			print("Player healed 10 health and filled 10 hunger")
			health = min(health + 10, health_max)
			hunger = min(hunger + 20, thirst_max)
			inv.remove_item_by_name("apple")
		else:
			print("No apples left to heal!")
		

func player():
	pass		

func collect(item: InvItem):
	inv.insert(item)
	print("Collected " + item.name)

func cook(item: InvItem):
	
	var pagpag_slot = inv.slots.filter(func(slot):
		return slot.item != null and slot.item.name.to_lower() == "pagpag"
	)
	if !pagpag_slot.is_empty():
		print("Cooked " + item.name)
		inv.insert(item)
		inv.remove_item_by_name("pagpag") # reuse this since it removes item by name
	else:
		print("No pagpag left!")
	

func buy(item: InvItem):
	if inv.money >= item.cost:
		inv.insert(item)
		inv.money -= item.cost
		print("Bought " + item.name + " for " + str(item.cost) + ". Remaining money: " + str(inv.money))
	else:
		print("Not enough money to buy " + item.name)
		return  # Prevent buying

func sell(item):
	inv.sell(item)
	currency = inv.money
	print("Player current money: " + str(currency))
	
func remove_apple(item):
	inv.remove_apple(item)


func _on_player_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("enemy"):
		enemy_inattack_range = true


func _on_player_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("enemy"):
		enemy_inattack_range = false	
		
func enemy_attack():
	if enemy_inattack_range and enemy_attack_cooldown == true:
		health = health - 5
		enemy_attack_cooldown = false
		$attack_cooldown.start()
		print(health)

func _on_attack_cooldown_timeout() -> void:
	enemy_attack_cooldown = true
	
func drink():
	thirst = min(thirst + 0.02, thirst_max)
	
func stamina_debuff():
	print("stamina debuff due to hunger/thirst")
	stamina_max = max(stamina_max - 30, 20)

func remove_stamina_debuff():
	print("stamina restored after eating")
	stamina_max = 100

func melee(dir):
	global.player_current_attack = true
	attack_ip = true
	if dir.x == 0 and dir.y == 0:
		$AnimatedSprite2D.play("s-mel")	
		$melee_cooldown_timer.start()		
	if dir.y == -1:
		$AnimatedSprite2D.play("n-mel")
		$melee_cooldown_timer.start() 
	if dir.x == 1:
		$AnimatedSprite2D.play("e-mel")
		$melee_cooldown_timer.start()
	if dir.y == 1:
		$AnimatedSprite2D.play("s-mel")	
		$melee_cooldown_timer.start()		
	if dir.x == -1:
		$AnimatedSprite2D.play("w-mel")	
		$melee_cooldown_timer.start()
		
	if dir.x > 0.5 and dir.y < -0.5:
		$AnimatedSprite2D.play("ne-mel")
		$melee_cooldown_timer.start()	
	if dir.x > 0.5 and dir.y > 0.5:
		$AnimatedSprite2D.play("se-mel")
		$melee_cooldown_timer.start()		
	if dir.x < -0.5 and dir.y > 0.5:
		$AnimatedSprite2D.play("sw-mel")
		$melee_cooldown_timer.start()		
	if dir.x < -0.5 and dir.y < -0.5:
		$AnimatedSprite2D.play("nw-mel")	
		$melee_cooldown_timer.start()
		
func _on_melee_cooldown_timeout() -> void:
	$melee_cooldown_timer.stop()
	global.player_current_attack = false
	attack_ip = false
	
func sting_boost():
	is_boosted = true
	speed = 200
	print("Speed boosted to " + str(speed))

	await get_tree().create_timer(10.0).timeout

	is_boosted = false
	speed = 60
	print("Speed boost ended. Back to " + str(speed))

func game_over():
	GameState.final_score = score
	print("Game Over!")
	print("Final Score: " + str(score))
	
func reset_inventory():
	inv.money = 20
	for slot in inv.slots:
		slot.item = null
		slot.amount = 0
	inv.update.emit()
