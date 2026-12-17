extends Control
## Mini-game drag-and-drop. Item (atas) diseret ke target (bawah).
## animal   : hewan -> rumahnya (peternakan / hutan)
## alphabet : gambar -> huruf awalnya
## shape    : bentuk -> bayangannya

const FARM := [["cow", "Sapi"], ["pig", "Babi"], ["duck", "Bebek"], ["dog", "Anjing"]]
const FOREST := [["lion", "Singa"], ["elephant", "Gajah"], ["frog", "Katak"], ["rabbit", "Kelinci"]]
const LETTERS := [["apple", "A"], ["ball", "B"], ["cat", "K"], ["fish", "I"], ["cow", "S"], ["elephant", "G"]]
const SHAPES := ["circle", "square", "triangle", "star"]
const LETTER_COLORS := [Color(0.92, 0.3, 0.3), Color(0.25, 0.55, 0.92), Color(0.3, 0.72, 0.38), Color(0.95, 0.6, 0.15)]
const PRAISE := ["Hebat!", "Pintar sekali!", "Bagus!", "Keren!", "Yeay, benar!"]
const PRAISE_CLIPS := ["hebat", "pintar_sekali", "bagus", "keren", "yeay_benar"]   # assets/audio/voice/
# klip suara yang diputar saat item diletakkan dengan benar (nama file tanpa ekstensi)
const ANIMAL_CLIP := {"cow": "sapi", "pig": "babi", "duck": "bebek", "dog": "anjing",
    "lion": "singa", "elephant": "gajah", "frog": "katak", "rabbit": "kelinci"}
const LETTER_CLIP := {"apple": "a_untuk_apel", "ball": "b_untuk_bola", "cat": "k_untuk_kucing",
    "fish": "i_untuk_ikan", "cow": "s_untuk_sapi", "elephant": "g_untuk_gajah"}
const SHAPE_CLIP := {"circle": "lingkaran", "square": "persegi", "triangle": "segitiga", "star": "bintang"}
const ITEM_SIZE := 150.0

var world := "animal"
var targets: Array = []     # [{node, key, slots, used}]
var items: Array = []
var dragging: Control = null
var grab := Vector2.ZERO
var solved := 0
var first_try := 0
var locked := false

@onready var prompt_label: Label = %Prompt
@onready var feedback_label: Label = %Feedback
@onready var progress_label: Label = %Progress


func _ready() -> void:
    world = Game.current_world
    Game.wire(%BackButton)
    %BackButton.pressed.connect(func(): Game.goto("res://scenes/WorldSelect.tscn"))
    Game.bounce(%Mascot, 8, 0.6)
    match world:
        "animal":
            _setup_animal()
        "alphabet":
            _setup_alphabet()
        _:
            _setup_shape()
    _update_progress()


# ------------------------------------------------------------------ setup
func _pick(arr: Array, n: int) -> Array:
    var a := arr.duplicate()
    a.shuffle()
    return a.slice(0, n)


func _setup_animal() -> void:
    prompt_label.text = "Seret hewan ke rumahnya!"
    Game.say(["seret_hewan"], 0.4)
    var defs: Array = []
    for a in _pick(FARM, 2):
        defs.append({"img": a[0], "key": "farm"})
    for a in _pick(FOREST, 2):
        defs.append({"img": a[0], "key": "forest"})
    var tdefs := [
        {"key": "farm", "img": "barn", "text": "Peternakan", "slots": 2},
        {"key": "forest", "img": "tree", "text": "Hutan", "slots": 2},
    ]
    _build(defs, tdefs, 420.0)


func _setup_alphabet() -> void:
    prompt_label.text = "Seret gambar ke huruf awalnya!"
    Game.say(["seret_gambar"], 0.4)
    var chosen := _pick(LETTERS, 3)
    var defs: Array = []
    var tdefs: Array = []
    for i in chosen.size():
        defs.append({"img": chosen[i][0], "key": chosen[i][1]})
        tdefs.append({"key": chosen[i][1], "text": chosen[i][1], "color": LETTER_COLORS[i], "slots": 1})
    _build(defs, tdefs, 260.0)


func _setup_shape() -> void:
    prompt_label.text = "Seret bentuk ke bayangannya!"
    Game.say(["seret_bentuk"], 0.4)
    var defs: Array = []
    var tdefs: Array = []
    for sname in SHAPES:
        defs.append({"img": sname, "key": sname})
        tdefs.append({"key": sname, "img": sname + "_hole", "slots": 1})
    _build(defs, tdefs, 250.0)


func _build(defs: Array, tdefs: Array, tw: float) -> void:
    tdefs.shuffle()
    defs.shuffle()
    # target (bawah) - node Target1..4 ada di scenes/Match.tscn
    var th := 230.0
    var gap := 50.0
    var total_w := tdefs.size() * tw + (tdefs.size() - 1) * gap
    var x0 := (1280.0 - total_w) / 2.0
    for k in 4:
        var node: Panel = get_node("Target%d" % (k + 1))
        if k >= tdefs.size():
            node.queue_free()
            continue
        var d: Dictionary = tdefs[k]
        node.position = Vector2(x0 + k * (tw + gap), 400)
        _setup_target(node, d, Vector2(tw, th))
        targets.append({"node": node, "key": d["key"], "slots": d["slots"], "used": 0})
    # item (atas) - node Item1..4
    var ix := (1280.0 - (defs.size() * (ITEM_SIZE + 40.0) - 40.0)) / 2.0
    for k in 4:
        var it: TextureRect = get_node("Item%d" % (k + 1))
        if k >= defs.size():
            it.queue_free()
            continue
        var d: Dictionary = defs[k]
        it.texture = Game.tex("res://assets/img/%s.png" % d["img"])
        it.position = Vector2(ix + k * (ITEM_SIZE + 40.0), 215)
        it.mouse_filter = Control.MOUSE_FILTER_STOP
        it.set_meta("key", d["key"])
        it.set_meta("tries", 0)
        it.set_meta("done", false)
        it.set_meta("home", it.position)
        it.set_meta("clip", _clip_for(d["img"]))
        it.gui_input.connect(_item_input.bind(it))
        items.append(it)
        Game.pop_in(it, 0.08 * k)


## Klip suara untuk item yang berhasil dicocokkan (suara hewan / "A untuk Apel" / nama bentuk)
func _clip_for(img: String) -> String:
    match world:
        "animal":
            return "animal/" + ANIMAL_CLIP.get(img, img)
        "alphabet":
            return LETTER_CLIP.get(img, "")
        _:
            return SHAPE_CLIP.get(img, "")


func _setup_target(node: Panel, d: Dictionary, size: Vector2) -> void:
    node.size = size
    var icon: TextureRect = node.get_node("Icon")
    var label: Label = node.get_node("Label")
    var has_text: bool = d.has("text")
    var has_img: bool = d.has("img")
    icon.visible = has_img
    if has_img:
        icon.texture = Game.tex("res://assets/img/%s.png" % d["img"])
        icon.position = Vector2(20, 12)
        icon.size = Vector2(size.x - 40.0, size.y - (70.0 if has_text else 24.0))
    label.visible = has_text
    if has_text:
        label.text = d["text"]
        if has_img:
            label.add_theme_font_size_override("font_size", 36)
            label.add_theme_color_override("font_color", Color(0.3, 0.3, 0.4))
            label.position = Vector2(0, size.y - 62.0)
            label.size = Vector2(size.x, 50)
        else:
            label.add_theme_font_size_override("font_size", 140)
            label.add_theme_color_override("font_color", d.get("color", Color(0.3, 0.3, 0.4)))
            label.add_theme_constant_override("outline_size", 10)
            label.position = Vector2.ZERO
            label.size = size


# ------------------------------------------------------------------ drag
func _item_input(event: InputEvent, item: Control) -> void:
    if locked or dragging != null or item.get_meta("done"):
        return
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        if item.has_meta("tw") and item.get_meta("tw") is Tween:
            (item.get_meta("tw") as Tween).kill()
        dragging = item
        grab = event.position * item.scale   # posisi klik di dalam item
        item.move_to_front()
        item.scale = Vector2(1.12, 1.12)
        Game.play("click")


func _input(event: InputEvent) -> void:
    if dragging == null:
        return
    if event is InputEventMouseMotion:
        dragging.global_position = event.global_position - grab
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
        _drop()


func _drop() -> void:
    var item := dragging
    dragging = null
    item.scale = Vector2.ONE
    var center := item.global_position + item.size / 2.0
    var hit: Dictionary = {}
    for t in targets:
        if (t["node"] as Control).get_global_rect().has_point(center):
            hit = t
    if hit.is_empty():
        _go_home(item)
    elif hit["key"] == item.get_meta("key"):
        _solve(item, hit)
    else:
        _wrong(item)


func _go_home(item: Control) -> void:
    var tw := item.create_tween()
    tw.tween_property(item, "position", item.get_meta("home"), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    item.set_meta("tw", tw)


func _wrong(item: Control) -> void:
    item.set_meta("tries", int(item.get_meta("tries")) + 1)
    Game.play("wrong")
    feedback_label.text = "Belum tepat, coba lagi ya!"
    Game.say(["belum_tepat"], 0.3)
    _go_home(item)


func _solve(item: Control, hit: Dictionary) -> void:
    item.set_meta("done", true)
    item.mouse_filter = Control.MOUSE_FILTER_IGNORE
    if int(item.get_meta("tries")) == 0:
        first_try += 1
    Game.play("correct")
    var pi := randi() % PRAISE.size()
    feedback_label.text = PRAISE[pi]
    var node: Control = hit["node"]
    var slots: int = hit["slots"]
    var offs := (float(hit["used"]) - (slots - 1) / 2.0) * 120.0
    hit["used"] = int(hit["used"]) + 1
    var shrink := Vector2(0.8, 0.8) if slots > 1 else Vector2.ONE
    var dest := node.global_position + node.size / 2.0 - item.size / 2.0 + Vector2(offs, 20.0 if slots > 1 else 0.0)
    var tw := item.create_tween().set_parallel(true)
    tw.tween_property(item, "global_position", dest, 0.2)
    tw.tween_property(item, "scale", shrink, 0.2)
    Game.star_burst(self, dest + item.size / 2.0)
    solved += 1
    _update_progress()
    if solved == items.size():
        locked = true
        feedback_label.text = "Hebat! Semua benar!"
        Game.say([item.get_meta("clip"), "semua_benar"], 0.45)
        await get_tree().create_timer(0.9).timeout
        await Game.wait_voice(7.0)
        if not is_inside_tree():
            return
        await get_tree().create_timer(0.4).timeout
        if is_inside_tree():
            _finish()
    else:
        Game.say([PRAISE_CLIPS[pi], item.get_meta("clip")], 0.45)


func _update_progress() -> void:
    progress_label.text = "%d / %d" % [solved, items.size()]


func _finish() -> void:
    Game.last_stars = Game.round_correct + first_try
    Game.last_total = Game.round_total + items.size()
    var rating := Game.star_rating(Game.last_stars, Game.last_total)
    Game.world_stars[world] = maxi(int(Game.world_stars[world]), rating)
    Game.award_sticker(world)
    Game.goto("res://scenes/Result.tscn")
