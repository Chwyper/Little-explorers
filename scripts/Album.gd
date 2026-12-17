extends Control

const WORLD_LABELS := {
    "animal": "Hewan",
    "alphabet": "Huruf",
    "shape": "Warna dan Bentuk",
}


func _ready() -> void:
    Game.add_bg(self)
    var title := Game.make_label("Album Stiker", 56)
    add_child(title)
    title.position = Vector2(240, 18)
    title.size = Vector2(800, 80)

    var back := Game.make_button("Kembali", Color(0.95, 0.55, 0.2), Vector2(190, 68), 30)
    add_child(back)
    back.position = Vector2(24, 20)
    back.pressed.connect(func(): Game.goto("res://scenes/WorldSelect.tscn"))

    var row_top := 108.0
    for world in Game.STICKERS:
        var ids: Array = Game.STICKERS[world]
        var owned: Dictionary = Game.stickers[world]
        var heading := Game.make_label("%s  (%d/%d)" % [WORLD_LABELS[world], owned.size(), ids.size()], 30)
        add_child(heading)
        heading.position = Vector2.ZERO + Vector2(0, row_top)
        heading.size = Vector2(1280, 42)

        var side := 88.0
        var step := 110.0
        var row_width := (ids.size() - 1) * step + side
        var x := (1280.0 - row_width) / 2.0
        for id in ids:
            var card: Panel = Game.sticker_card(world, id, int(owned.get(id, 0)), side)
            add_child(card)
            card.position = Vector2(x, row_top + 45.0)
            x += step
        row_top += 190.0
