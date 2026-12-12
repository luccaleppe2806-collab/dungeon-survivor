extends CharacterBody2D

signal health_lost(current: int, maximum: int)
signal health_restored(heal_value: int, current: int, maximun:int)
signal character_died()

@export_group("Characters")
@export var player_name: String = "Adventurer" #character name
@export var max_health: int = 200 #character max health
@export var attack_damage: int = 15 #character damage value
@export var defense: int = 5 #character defense value
@export var movement_speed: float = 200.0 #character movement speed value


var experience: int = 0
var level: int = 1
var is_alive: bool = true


var current_health: int:
		set(value):
			current_health = clampi(value, 0, max_health)


func _ready() -> void:

	current_health = max_health
	
	health_lost.connect(_on_health_lost)
	health_restored.connect(_on_health_increased)
	character_died.connect(_on_chracter_dead)
	
	take_damage(15)
	take_damage(3)
	heal(50)
	heal(25)
	heal(-10)
	take_damage(-10)
	take_damage(300)
	heal(25)


func take_damage(dmg: int) -> void:
	var previous_health: int = current_health
	print("Damage: ", dmg) 
	if _is_dead(): # 1. Consulta si ya estaba muerto
		return
	if dmg < 0: 
		print("There can't be negative damage values")
		return
	var effective_dmg: int = maxi(dmg - defense, 0) 	
	print("Effective Damage: ", effective_dmg)
	current_health -= effective_dmg
	if previous_health != current_health:
		health_lost.emit(current_health, max_health)
	print("Health: ", current_health)
	
	if current_health == 0:
		_die() # 2. Ejecuta la muerte
		


func heal(amount: int) -> void:
	var previous_health: int = current_health
	print("Heal value: ", amount)
	if _is_dead(): # 1. Consulta si está muerto antes de curar
		print("Cannot heal while dead!")
		return	
	if amount < 0:
		print("There can't be negative heal values")
		return
	var effective_heal: int = max_health - previous_health
	if amount > effective_heal:
		amount = effective_heal
	current_health += amount
	if previous_health != current_health:
		health_restored.emit(amount, current_health, max_health)
	print("Health: ", current_health)


# Responsabilidad 1: Solo verificar estado
func _is_dead() -> bool:
	return not is_alive


# Responsabilidad 2: Solo ejecutar acciones de muerte
func _die() -> void:
	if _is_dead():
		return

	is_alive = false
	character_died.emit()
	
func _on_chracter_dead() -> void:
	print("You are dead!")	
func _on_health_lost(current: int, maximum: int) -> void:
	print("You lost health, current HP: ", current, "/", maximum)
func _on_health_increased(heal_value: int, current: int, maximum:int) -> void:
	print("You're being healed: ", heal_value, " points Your current HP: ", current,
			 "/", maximum)
	
	
	
	
	
