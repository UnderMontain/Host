extends Control
class_name Level

var current_character: Character
const LOOP_CANCION_JUEGO = preload("uid://disgvgt5nge8p")

const DIALOGUE_BUBBLE = preload("uid://dkqakw6762ekq")
@export var bubble_logs_container: VBoxContainer
@export var portrait: TextureRect

#RegionAnimation
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var is_libreta_open: bool = false
@onready var pause_control: Control = $PauseControl
@onready var game_over_screen: Control = $GameOverScreen
@onready var text_game_over: RichTextLabel = $GameOverScreen/PanelContainer/MarginContainer/TextGameOver
#RegionShaders
@export var ctr_shaders: Array[SubViewportContainer]

@onready var dead_panel: Panel = $CharacterDetailPanel/SubViewportContainer/SubViewport/Panel

@onready var count_character: Label = $CharacterDetailPanel/SubViewportContainer/SubViewport/Count_character

#RegionPanels
@export var time_clock_texture: TextureRect
@export var panels: Array[Control]
@export var syntom_panel: VBoxContainer
@export var elimination_panel: VBoxContainer
@onready var tutorial: TextureRect = $Tutorial
var _index_panel = 0

#RegionBookParasite
@export var parasite_name_label: Label
@export var parasite_pattner_label: RichTextLabel
@export var symptom_desc_label: RichTextLabel
@export var elimination_desc_label: RichTextLabel
@export var texture_parasite: TextureRect

#Region Description
@export var name_label: Label
@export var age_label: Label
@export var sex_label: Label
@export var blood_label: Label

const BOTON = preload("uid://dx8q07jk84oxu")
const PAPEL = preload("uid://cw4uv72hbusou")
const RUIDO_BLANCO = preload("uid://uxbhox8ycmsa")
const TECLA = preload("uid://dumn1p845jgjc")


func _ready() -> void:
	GameManager.character_changed.connect(load_character)
	AudioManager.play_soundtrack(LOOP_CANCION_JUEGO)
	_set_up()
	GameManager.updated_clock.connect(_update_clock)
	GameManager._on_elimination_is.connect(func(value: bool):
		if value:
			pause_control.show()
		else: pause_control.hide()
		)
	GameManager.game_over.connect(_game_over)

func _set_up():
	var childs_panels = syntom_panel.get_children()
	for child in childs_panels:
		if child is ButtonActionID:
			child.button_pressed.connect(func(): GameManager.consult_symptom(child.id))
	
	childs_panels = elimination_panel.get_children()
	for child in childs_panels:
		if child is ButtonActionID:
			child.button_pressed.connect(func(): GameManager.try_elimination(child.id))

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("back") and is_libreta_open:
		animation_player.play("close_libreta")
		is_libreta_open = false

func load_character(character: Character):
	current_character = character
	portrait.texture = character.normal_portrait
	if !character.is_alive: 
		var current_style = dead_panel.get_theme_stylebox("panel")
		if current_style:
			var new_style = current_style.duplicate()
			new_style.bg_color = Color("e3110078")
			dead_panel.add_theme_stylebox_override("panel", new_style)
	else:
		var current_style = dead_panel.get_theme_stylebox("panel")
		if current_style:
			var new_style = current_style.duplicate()
			new_style.bg_color = Color("858c5123")
			dead_panel.add_theme_stylebox_override("panel", new_style)
	
	count_character.text = str(GameManager.get_count_die_character()) + "/9"
	glitch_channel_change()
	_build_attributes_text()
	_build_syntom_text()
	_build_elimination_text()
	_render_dialogue()
	
	AudioManager.play_sfx(RUIDO_BLANCO)

func _render_dialogue():
	var childs = bubble_logs_container.get_children()
	if not childs.is_empty():
		for c in childs:
			c.queue_free()
	
	if current_character.conversation_log.is_empty():
		return
	
	
	var chat_bubles = current_character.conversation_log
	chat_bubles.reverse()
	for entry in chat_bubles:
		var dialogue_bubble = DIALOGUE_BUBBLE.instantiate() as DialogueBubble
		bubble_logs_container.add_child(dialogue_bubble)
		dialogue_bubble.setup(entry)
	chat_bubles.reverse()

func glitch_channel_change():
	for viewport in ctr_shaders:
		var mat = viewport.material
		mat.set_shader_parameter("static_noise_intensity", 1)
		var tween = create_tween()
		tween.tween_method(
			func(v): mat.set_shader_parameter("static_noise_intensity", v),
			1,
			0.06,
			0.5    # duración bajada
		)

func _build_attributes_text():
	name_label.text = tr("UI_DESC_LABEL_NAME") + ": " + tr(current_character.name_key)
	age_label.text = tr("UI_DESC_LABEL_AGE") + ": " + str(current_character.age)
	if current_character.sex == "F":
		sex_label.text = tr("UI_DESC_LABEL_SEX") + ": " + tr("UI_SEX_F_LABEL")
	elif current_character.sex == "M":
		sex_label.text = tr("UI_DESC_LABEL_SEX") + ": " + tr("UI_SEX_M_LABEL")
	blood_label.text = tr("UI_DESC_LABEL_BLOODTYPE") + ": " + str(current_character.blood_type)

func _build_syntom_text():
	var symptoms = GameManager.all_symptom_types
	var childs_panels = syntom_panel.get_children()
	for child in childs_panels:
		if child is ButtonActionID:
			for symptom in symptoms:
				if child.id == symptom.id:
					child.setup_symptom(symptom, current_character)
	pass

func _build_elimination_text():
	var parasites = GameManager.all_parasite_types
	var childs_panels = elimination_panel.get_children()
	for child in childs_panels:
		if child is ButtonActionID:
			for parasite in parasites:
				if child.id == parasite.way_to_kill_id:
					child.setup_elimination(parasite, current_character)

func _update_clock(time: int):
	var clock_atlas:AtlasTexture = time_clock_texture.texture
	var new_region: Rect2 = clock_atlas.region
	new_region.position.x = 31 * time
	clock_atlas.region = new_region

func _build_page_parasite(index: int):
	if index < 0 or index >= GameManager.all_parasite_types.size():
		push_error("_build_page_parasite: índice fuera de rango: %d" % index)
		return
	var parasite: = GameManager.all_parasite_types[index]
	
	texture_parasite.texture = parasite.texture_icon
	parasite_name_label.text = parasite.display_name_key 
	#Patron
	parasite_pattner_label.text = "%s: %s" % [tr("UI_PATTNER"),tr(parasite.kill_pattern_description)]
	#Sintomas
	var text_builded : Array = []
	for id in parasite.guaranteed_symptom_ids:
		var page_symptom: Symptom = GameManager.get_symptom_by_id(id)
		if page_symptom == null:
			push_error("_build_page_parasite: id de síntoma desconocido: " + id)
			continue
		text_builded.append(tr(page_symptom.description_book))
	symptom_desc_label.text = "%s" % [", ".join(text_builded)]
	#Elimination
	elimination_desc_label.text = tr(parasite.way_to_kill_description)


func _turn_off_panels():
	for panel in panels:
		panel.hide()

func _on_press_next_character():
	GameManager.change_character(1)
	AudioManager.play_sfx(BOTON)

func _on_press_last_character():
	GameManager.change_character(-1)
	AudioManager.play_sfx(BOTON)

func _on_open_libreta():
	_build_page_parasite(0)
	animation_player.play("open_libreta")
	is_libreta_open = true

func _on_next_page():
	animation_player.play("next_page")
	AudioManager.play_sfx(PAPEL)

func _change(index:int):
	_on_next_page()
	_build_page_parasite(index)

func _on_next_panel():
	_turn_off_panels()
	if _index_panel >= panels.size() - 1:
		_index_panel = 0
	else: _index_panel += 1
	AudioManager.play_sfx(TECLA)
	panels[_index_panel].show()

func _on_tutorial_pressed():
	if tutorial.visible:
		tutorial.hide()
	else: tutorial.show()

func _close_libreta():
	if is_libreta_open:
		animation_player.play("close_libreta")
		is_libreta_open = false

func _game_over(value:bool):
	if value:
		text_game_over.text = "%s: %s %s" % [tr("UI_GAME_OVER_T"),tr(GameManager.current_parasite.display_name_key),tr("UI_GAME_OVER_T_DESC")]
	else:
		text_game_over.text = "%s: %s %s" % [tr("UI_GAME_OVER_F"),tr(GameManager.current_parasite.display_name_key),tr("UI_GAME_OVER_F_DESC")]
	game_over_screen.show()
