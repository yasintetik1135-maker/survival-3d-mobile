extends Control

func _ready():
    var background = ColorRect.new()
    background.color = Color(0.055, 0.085, 0.075)
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var center = CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var layout = VBoxContainer.new()
    layout.custom_minimum_size = Vector2(350, 220)
    layout.add_theme_constant_override("separation", 24)
    center.add_child(layout)

    var title = Label.new()
    title.text = "SURVIVAL 3D"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 42)
    layout.add_child(title)

    var subtitle = Label.new()
    subtitle.text = "Açık Dünya Hayatta Kalma"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 18)
    layout.add_child(subtitle)

    var play_button = Button.new()
    play_button.text = "OYNA"
    play_button.custom_minimum_size = Vector2(0, 65)
    play_button.add_theme_font_size_override("font_size", 24)
    layout.add_child(play_button)

    play_button.pressed.connect(_on_play_pressed)

func _on_play_pressed():
    get_tree().change_scene_to_file("res://scenes/test_world.tscn")
