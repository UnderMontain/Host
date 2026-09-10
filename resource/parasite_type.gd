extends Resource
class_name ParasiteType

@export var id: String

@export var display_name_key: String
@export var texture_icon: Texture2D
@export var kill_pattern: String # young, old, close, far
@export var kill_pattern_description: String 
@export var guaranteed_symptom_ids: Array[String]
@export var way_to_kill_id: String
@export var way_to_kill_name: String
@export var way_to_kill_description: String
@export var way_to_kill_key_log_true: String # Descripcion del sintoma "TRAIT_TEMPHIGH_DESC"
@export var way_to_kill_key_log_false: String
@export var result_true: String
@export var result_false: String
@export var sound_elimination: AudioStream
@export var cost_texture_elimination: Texture2D
