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

    var level := int(Game.stickers[Game.current_world].get(Game.new_sticker, 0))
    var card: Panel = Game.sticker_card(Game.current_world, Game.new_sticker, level, 120.0)
    add_child(card)
    card.position = Vector2(1100, 250)
    Game.pop_in(card, 0.3)
    var reward_text := Game.make_label("Stiker berkilau!" if level >= 2 else "Stiker baru!", 22)
    add_child(reward_text)
    reward_text.position = Vector2(1040, 378)
    reward_text.size = Vector2(220, 45)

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
    var album := Game.make_button("Album Stiker", Color(0.55, 0.4, 0.85), Vector2(220, 68), 28)
    add_child(album)
    album.position = Vector2(530, 630)
    album.pressed.connect(func(): Game.goto("res://scenes/Album.tscn"))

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
