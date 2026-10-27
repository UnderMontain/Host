extends Node

const level_path = "res://scene/level.tscn"
const PERDER = preload("uid://cgge75ejjoicv")

var data_base : Main

var characters: Array[Character] = []
var all_parasite_types: Array[ParasiteType] = []
var all_symptom_types: Array[Symptom] = []

var infected_character: Character
var current_parasite: ParasiteType

signal paused_changed(is_paused: bool)
signal character_changed(character: Character)
signal game_over(won: bool)
signal updated_clock(time: int)
signal _on_elimination_is(value: bool)

var time_remaining: int = 16
var kill_thresholds: Array = [10, 5, 2]
var triggered_thresholds: Array = []


var is_game_active: bool = true

var focus_character_index: int
var is_paused: bool = false

func start_new_game():
	triggered_thresholds.clear()
	focus_character_index = 0
	is_game_active = true
	is_paused = false
	get_tree().paused = false
	time_remaining = 16

	characters.clear()
	pick_randoms_character(9)
	current_parasite = all_parasite_types[randi() % all_parasite_types.size()]
	infected_character = characters[randi() % characters.size()]
	infected_character.is_infected = true

	_assing_symptom()

	kill_survivor()

	var loaded: bool = await SceneManager.change_scene(level_path)
	if not loaded:
		return

	updated_clock.emit(time_remaining)
	character_changed.emit(characters.front())


#func _assing_symptom():
	#for p in current_parasite.guaranteed_symptom_ids:
		#infected_character.actived_symptoms_ids.append(p)
	#
	#var healthy_characters : Array[Character] = characters.filter(func(x): return x != infected_character)
	#var symtomp_discarted: Array[Symptom] = all_symptom_types.filter(func(x): return not infected_character.actived_symptoms_ids.has(x.id))
	#for c in healthy_characters:
		#if symtomp_discarted.is_empty():
			#continue
		#var next_symptom: Symptom = symtomp_discarted.pop_front()
		#c.actived_symptoms_ids.append(next_symptom.id)
func _assing_symptom():
	for p in current_parasite.guaranteed_symptom_ids:
		infected_character.actived_symptoms_ids.append(p)

	var healthy_characters: Array[Character] = characters.filter(func(x): return x != infected_character)
	var symptom_discarted: Array[Symptom] = all_symptom_types.filter(func(x): return not infected_character.actived_symptoms_ids.has(x.id))

	for c in healthy_characters:
		if symptom_discarted.is_empty():
			continue
		var random_symptom: Symptom = symptom_discarted[randi() % symptom_discarted.size()]
		c.actived_symptoms_ids.append(random_symptom.id)

func get_symptom_by_id(id: String)-> Symptom:
	for s in all_symptom_types:
		if s.id == id:
			return s
	return null

func get_parasite_by_elimination_id(id: String)-> ParasiteType:
	for p in all_parasite_types:
		if p.way_to_kill_id == id:
			return p
	return null

func get_count_die_character() -> int:
	var count = 0 
	for c in characters:
		if !c.is_alive:
			count+=1
	return count

func pick_randoms_character(cant: int):
	var characters_database = data_base.characters.duplicate(true)
	characters_database.shuffle()
	
	for i in cant:
		var original = characters_database.pop_front()
		var copy: Character = original.duplicate(true)   # ACÁ es donde se duplica el Resource de verdad
		characters.append(copy)
	
	
	
	#for i in cant:
		#characters.append(characters_database.pop_front())


func set_paused(value: bool):
	if is_paused == value:
		return
	get_tree().paused = value
	paused_changed.emit(value)

func kill_survivor():
	var alive_others = characters.filter(func(c): return c.is_alive and c != infected_character)
	if alive_others.is_empty():
		print_debug("No hay mas personajes vivos")
		return
	
	var victim: Character
	
	match current_parasite.kill_pattern:
		"young":
			alive_others.sort_custom(func(a, b): return a.age < b.age)
			victim = alive_others[0]
		"women":
			var women = alive_others.filter(func(c): return c.sex == "F")
			victim = women[randi() % women.size()] if not women.is_empty() else alive_others[randi() % alive_others.size()]
		"men":
			var men = alive_others.filter(func(c): return c.sex == "M")
			victim = men[randi() % men.size()] if not men.is_empty() else alive_others[randi() % alive_others.size()]
		"boodytype":
			var priority_order = ["A", "B", "O"]
			victim = null

			for blood_letter in priority_order:
				var matches = alive_others.filter(func(c): return c.blood_type.begins_with(blood_letter))
				if not matches.is_empty():
					victim = matches[randi() % matches.size()]
					break

			if victim == null:
				victim = alive_others[randi() % alive_others.size()]
		_:
			push_error("kill_survivor: kill_pattern desconocido: " + str(current_parasite.kill_pattern))
			victim = alive_others[randi() % alive_others.size()]
	
	
	
	if victim == null:
		push_error("kill_survivor: no se pudo elegir víctima, se elige una al azar")
		victim = alive_others.pick_random()

	victim.is_alive = false
	victim.conversation_log.append({
		"speaker_type": "system",
		"speaker_name": "UI_SYSTEM_LABEL",
		"text": tr(victim.name_key) + " " + tr("UI_SYSTEM_DIE_MESSAGE")
	})
	#victim.conversation_log.append({
		#"speaker_type": "system",
		#"speaker_name": tr(victim.name_key),
		#"text": "Creo que tengo parasitos en el orto"
	#})
	

func change_character(dir: int): # -1 izq / 1 derecha
	if not is_game_active:
		return
	focus_character_index = wrapi(focus_character_index + dir, 0, characters.size())
	character_changed.emit(characters[focus_character_index])

func _finish_game(won: bool) -> void:
	if not is_game_active:
		return
	is_game_active = false
	game_over.emit(won)
	if not won:
		AudioManager.play_soundtrack(PERDER)
	await get_tree().create_timer(6.0).timeout
	SceneManager.change_scene("res://ui/main_menu/main_menu.tscn")

func try_elimination(id_elimination: String):
	if not is_game_active:
		return
	var character = characters[focus_character_index]
	for elimination in character.elimination_consulted_ids:
		if id_elimination == elimination.id:
			return
	
	_on_elimination_is.emit(true)
	var parasite = get_parasite_by_elimination_id(id_elimination)
	if parasite == null:
		push_error("try_elimination: id de eliminación desconocido: " + id_elimination)
	else:
		AudioManager.play_sfx(parasite.sound_elimination)
	await get_tree().create_timer(4.0).timeout

	var is_finish_time: bool = avance_time(8)
	var is_elimined:bool = false
	if character == infected_character and id_elimination == current_parasite.way_to_kill_id:
		character.elimination_consulted_ids.append({
		"id": id_elimination,
		"result": true
	})
		is_elimined = true
	else: 
		character.elimination_consulted_ids.append({
		"id": id_elimination,
		"result": false
	})
		
	
	character_changed.emit(characters[focus_character_index])
	
	_on_elimination_is.emit(false)

	if is_elimined:
		_finish_game(true)
	elif is_finish_time:
		_finish_game(false)


func consult_symptom(id_symtom: String):
	if not is_game_active:
		return
	var character = characters[focus_character_index]
	for symtom in character.symptoms_consulted_ids:
		if id_symtom == symtom.id:
			return
	
	var target_symptom: Symptom = get_symptom_by_id(id_symtom)
	if target_symptom == null:
		push_error("consult_symptom: id de síntoma desconocido: " + id_symtom)
		return
	
	var result = id_symtom in character.actived_symptoms_ids
	character.symptoms_consulted_ids.append({
		"id": id_symtom,
		"result": result
	})
	
	if result:
		character.conversation_log.append({
			"speaker_type": "system",
			"speaker_name": "UI_SYSTEM_LABEL",
			"text": tr(target_symptom.description_key_log_true)
		})
	else:
		character.conversation_log.append({
			"speaker_type": "system",
			"speaker_name": "UI_SYSTEM_LABEL",
			"text": tr(target_symptom.description_key_log_false)
		})
	var value: bool = avance_time(1)
	character_changed.emit(characters[focus_character_index])
	if value:
		_finish_game(false)

func avance_time(value: int) -> bool:
	var previous = time_remaining
	time_remaining = max(time_remaining - value, 0)
	updated_clock.emit(time_remaining)
	
	for t in kill_thresholds:
		if previous > t and time_remaining <= t and not triggered_thresholds.has(t):
			triggered_thresholds.append(t)
			kill_survivor()
	
	if time_remaining <= 0:
		return true
	return false
		#await get_tree().create_timer(2.0).timeout
		#SceneManager.change_scene("res://ui/main_menu/main_menu.tscn")
