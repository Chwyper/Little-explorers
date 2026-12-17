extends Control
## Pilih dunia. Kartu (Card1..Card3) ada di scenes/WorldSelect.tscn.

const KEYS := ["animal", "alphabet", "shape"]


func _ready() -> void:
    Game.wire(%BackButton)
    %BackButton.pressed.connect(func(): Game.goto("res://scenes/Menu.tscn"))
    var album := Game.make_button("Album", Color(0.55, 0.4, 0.85), Vector2(190, 68), 30)
    add_child(album)
    album.position = Vector2(1060, 20)
    album.pressed.connect(func(): Game.goto("res://scenes/Album.tscn"))
    for i in KEYS.size():
        var card: Button = get_node("Card%d" % (i + 1))
        Game.wire(card)
        card.pressed.connect(_open_world.bind(KEYS[i]))
        for s in 3:
            card.get_node("Star%d" % (s + 1)).hide()
        var world: String = KEYS[i]
        var count := Game.make_label("Stiker: %d / %d" % [Game.stickers[world].size(), Game.STICKERS[world].size()], 26)
        card.add_child(count)
        count.position = Vector2(0, card.get_node("Star1").position.y)
        count.size = Vector2(card.size.x, 50)
        Game.pop_in(card, 0.12 * i)


func _open_world(key: String) -> void:
    Game.current_world = key
    Game.goto("res://scenes/Quiz.tscn")
