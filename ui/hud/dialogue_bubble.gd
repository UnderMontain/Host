extends PanelContainer
class_name DialogueBubble

@onready var speaker_label: Label = $VBoxContainer/SpeakerLabel
@onready var text_label: RichTextLabel = $VBoxContainer/TextLabel

func setup(entry: Dictionary):
	if entry.is_empty():
		return
	speaker_label.text = tr(entry.speaker_name) + ": "
	text_label.text = tr(entry.text)
