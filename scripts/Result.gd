extends Control
## Halaman hasil. Tampilan ada di scenes/Result.tscn.


func _ready() -> void:
    Game.play("win")
    var earned: int = Game.star_rating(Game.last_stars, Game.last_total)
    var all_done := true
    for k in Game.world_stars:
        if Game.world_stars[k] <= 0:
            all_done = false
    if all_done:
        %Title.text = "Semua Dunia Selesai!"
        %Title.add_theme_font_size_override("font_size", 64)   # judul panjang: kecilkan agar tidak keluar layar
        %Sub.text = "Kamu adalah Little Explorer Hebat!"
    %Score.text = "Benar tanpa salah: %d dari %d" % [Game.last_stars, Game.last_total]

    for s in 3:
        var star: TextureRect = get_node("%%Star%d" % (s + 1))
        star.texture = Game.tex("res://assets/img/star_gold.png" if s < earned else "res://assets/img/star_gray.png")
        Game.pop_in(star, 0.3 + s * 0.3)
    Game.pop_in(%Title)
    Game.bounce(%Mascot, 18, 0.45)

    Game.wire(%AgainButton)
    Game.wire(%WorldsButton)
    %AgainButton.pressed.connect(func(): Game.goto("res://scenes/Quiz.tscn"))
    %WorldsButton.pressed.connect(func(): Game.goto("res://scenes/WorldSelect.tscn"))

    # narasi setelah jingle kemenangan
    if all_done:
        Game.say(["semua_dunia"], 1.7)
    elif earned >= 3:
        Game.say(["hebat"], 1.7)
    elif earned > 0:
        Game.say(["bagus"], 1.7)

    if earned > 0:
        for i in 3:
            Game.star_burst(self, Vector2(300 + i * 340, 150), 20)
