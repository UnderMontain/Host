extends TextureButton
class_name DesktopButton

@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(_pressed_button)
	mouse_entered.connect(_mouse_enter_button)
	mouse_exited.connect(_mouse_exit_button)
	
	var tex: Texture2D = texture_normal
	var img: Image = tex.get_image()
	
	var bitmap := BitMap.new()
	bitmap.create_from_image_alpha(img,0.1)
	texture_click_mask = bitmap
	
func _pressed_button():
	if texture_pressed:
		animation_player.stop()
		animation_player.play("press_button")
	
func _mouse_enter_button():
	modulate = Color(1.825, 1.825, 1.825)

func _mouse_exit_button():
	modulate = Color(1.0, 1.0, 1.0, 1.0)
