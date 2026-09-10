extends HBoxContainer
class_name ButtonActionID

@export var id: String

@onready var text_desc: Button = $TextDesc
@onready var time_texture: TextureRect = $TimeTexture

signal button_pressed()

func _ready() -> void:
	text_desc.pressed.connect(_on_pressed)

func setup_symptom(symptom: Symptom, character: Character):
	
	var value = _find_symptoms(character)
	if value: time_texture.texture = null
	if !value: time_texture.texture = symptom.cost_time_texture

	if value.is_empty():
		text_desc.text = "%s: ? =" % [tr(symptom.display_name_key)]
	
	elif value.result == true:
		text_desc.text = "%s: %s" % [tr(symptom.display_name_key),tr(symptom.result_true)]
	
	elif value.result == false:
		text_desc.text = "%s: %s" % [tr(symptom.display_name_key),tr(symptom.result_false)]
	
func setup_elimination(parasite: ParasiteType ,character: Character):
	var value = _find_elimination(character)
	if value: time_texture.texture = null
	if !value: time_texture.texture = parasite.cost_texture_elimination
	
	if value.is_empty():
		text_desc.text = "%s: ? =" % [tr(parasite.way_to_kill_name)]
	
	elif value.result == true:
		text_desc.text = "%s: %s" % [tr(parasite.way_to_kill_name),tr(parasite.result_true)]
	
	elif value.result == false:
		text_desc.text = "%s: %s" % [tr(parasite.way_to_kill_name),tr(parasite.result_false)]

func _find_symptoms(character: Character) -> Dictionary:
	for s in character.symptoms_consulted_ids:
		if s.id == id:
			return s
	return {}

func _find_elimination(character: Character) -> Dictionary:
	for e in character.elimination_consulted_ids:
		if e.id == id:
			return e
	return {}

func _on_pressed():
	button_pressed.emit()
