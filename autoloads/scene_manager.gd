extends Node

var fade_panel:Panel

var scene_container: Node
var current_scene:Node = null
var _is_changing := false

# Devuelve true si la transición se ejecutó (cargó bien),
# false si la rechazó el candado o falló la carga.
func change_scene(path: String) -> bool:
	if _is_changing:
		return false
	_is_changing = true

	if current_scene:
		fade_out()
		current_scene.queue_free()
		current_scene = null
	
	ResourceLoader.load_threaded_request(path)
	
	var status:= ResourceLoader.load_threaded_get_status(path)
	
	while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
		status = ResourceLoader.load_threaded_get_status(path)
	
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		var new_scene = ResourceLoader.load_threaded_get(path).instantiate()
		scene_container.add_child(new_scene)
		current_scene = new_scene
	else:
		push_error("Error de carga: " + str(path))
		_is_changing = false
		fade_in()
		return false

	_is_changing = false
	fade_in()
	return true

func fade_out():
	fade_panel.modulate.a = 1.0

func fade_in():
	var tween = get_tree().create_tween()
	tween.tween_property(fade_panel,"modulate:a", 0.0, 1.0)
