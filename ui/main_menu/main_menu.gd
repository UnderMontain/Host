extends CanvasLayer
class_name MainMenu

@export var opcion_menu: Control
@export var music_volumen_slider: HSlider
@export var sfx_volumen_slider: HSlider
const DEFAULT_BUS_LAYOUT = preload("uid://bac5x2d05dil7")
const CANCION_MENU_LOOP = preload("uid://d0kqpmlyqikbg")
@onready var option_button: OptionButton = $OpcionMenu/OptionButton

var _starting := false


func _ready() -> void:
	AudioManager.play_soundtrack(CANCION_MENU_LOOP)
	var supported = ["en","es"]
	var locale = OS.get_locale_language()
	
	if locale not in supported:
		locale = "en"
	
	TranslationServer.set_locale(locale)
	
	if locale == "en":
		option_button.select(0)
	else:
		option_button.select(1)

func _on_start_pressed():
	if _starting:
		return
	_starting = true
	GameManager.start_new_game()

func _on_option_pressed():
	opcion_menu.visible = !opcion_menu.visible

func _exit_game():
	get_tree().quit()


func _on_translation_selected(index: int) -> void:
	if index == 0:
		TranslationServer.set_locale("en")
	if index == 1:
		TranslationServer.set_locale("es")
