extends Resource
class_name Character

@export var id: String
@export var normal_portrait: Texture2D

@export var age: int
@export var blood_type: String # "A+" "O-" "A-"
@export var sex: String  # "M", "F"

## RUNTIME - Hacia abajo son todas las variables que character tiene durante la partida

@export var name_key: String
var is_alive: bool = true
var is_infected: bool = false
var actived_symptoms_ids: Array[String]
var symptoms_consulted_ids: Array[Dictionary]
var elimination_consulted_ids: Array[Dictionary]
var conversation_log: Array = []
