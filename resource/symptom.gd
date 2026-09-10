extends Resource
class_name Symptom

@export var id: String #id interno del sintoma, no se traduce "temp_high"#
@export var display_name_key: String # Nombre del sintoma "TRAIT_TEMPHIGH_NAME"
@export var description_key_log_true: String # Descripcion del sintoma "TRAIT_TEMPHIGH_DESC"
@export var description_key_log_false: String
@export var result_true: String
@export var result_false: String
@export var description_book: String
@export var cost_time_texture: Texture
