extends Node
class_name Main

@onready var fade: Panel = $FadeLayer/Fade
@onready var current_scene_container: Node = $CurrentSceneContainer

@export var characters: Array[Character]
@export var parasites_type: Array[ParasiteType]
@export var symptoms: Array[Symptom] 

@export var cursor_normal: Texture
@export var cursor_click: Texture

func _ready() -> void:
	GameManager.data_base = self
	GameManager.all_parasite_types = parasites_type.duplicate(true)
	GameManager.all_symptom_types = symptoms.duplicate(true)
	
	Input.set_custom_mouse_cursor(cursor_normal, Input.CURSOR_ARROW,Vector2(16,16))
	
	SceneManager.scene_container = current_scene_container
	SceneManager.fade_panel = fade
	SceneManager.change_scene("res://ui/main_menu/main_menu.tscn")
	
