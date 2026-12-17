extends Control
## Halaman hasil: tampilkan stiker yang didapat setelah satu ronde.


func _ready() -> void:
    Game.play("win")
    for node in [%Star1, %Star2, %Star3, %Score]:
        node.hide()

    var world: String = Game.current_world
    var level := int(Game.stickers[world].get(Game.new_sticker, 0))
    %Title.text = "Hebat!"
    %Sub.text = "Stikermu jadi berkilau!" if level >= 2 else "Kamu dapat stiker baru!"
    var card: Panel = Game.sticker_card(world, Game.new_sticker, level, 180.0)
    add_child(card)
    card.position = Vector2(750, 240)
    Game.pop_in(card, 0.4)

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

    Game.say(["hebat"], 1.7)
    for i in 3:
        Game.star_burst(self, Vector2(300 + i * 340, 150), 20)
