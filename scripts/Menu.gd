extends Control
## Menu utama. Semua tampilan ada di scenes/Menu.tscn (bisa dilihat & digeser di editor).


func _ready() -> void:
    for b in [%StartButton, %MusicButton, %QuitButton]:
        Game.wire(b)
    %StartButton.pressed.connect(func(): Game.goto("res://scenes/WorldSelect.tscn"))
    %MusicButton.pressed.connect(func():
        Game.toggle_music()
        %MusicButton.text = _music_text())
    %QuitButton.pressed.connect(func(): get_tree().quit())
    %MusicButton.text = _music_text()

    # animasi
    Game.bounce(%Cat, 10, 0.6, 0.1)
    Game.bounce(%Rabbit, 10, 0.7, 0.3)
    Game.bounce(%Lion, 8, 0.9, 0.2)
    Game.bounce(%Mascot, 14, 0.7)
    Game.pop_in(%Title)
    if not Game.welcomed:
        Game.welcomed = true
        Game.say(["selamat_datang"], 0.8)


func _music_text() -> String:
    return "Musik: Hidup" if Game.music_on else "Musik: Mati"
