extends Control
## Mini-game generik: dipakai oleh ketiga dunia (data dibedakan lewat ITEMS).
## animal   : "Mana yang bernama X?"      -> pilih gambar
## alphabet : "X diawali huruf apa?"       -> pilih huruf
## shape    : "Pilih bentuk/warna X!"      -> pilih gambar

const ITEMS := {
    "animal": [
        {"name": "Kucing", "img": "cat"}, {"name": "Anjing", "img": "dog"}, {"name": "Sapi", "img": "cow"},
        {"name": "Singa", "img": "lion"}, {"name": "Kelinci", "img": "rabbit"}, {"name": "Gajah", "img": "elephant"},
        {"name": "Babi", "img": "pig"}, {"name": "Bebek", "img": "duck"}, {"name": "Katak", "img": "frog"},
    ],
    "alphabet": [
        {"name": "Apel", "img": "apple", "letter": "A"}, {"name": "Bola", "img": "ball", "letter": "B"},
        {"name": "Kucing", "img": "cat", "letter": "K"}, {"name": "Ikan", "img": "fish", "letter": "I"},
        {"name": "Sapi", "img": "cow", "letter": "S"}, {"name": "Gajah", "img": "elephant", "letter": "G"},
    ],
    "shape": [
        {"name": "Lingkaran", "img": "circle", "kind": "shape"}, {"name": "Persegi", "img": "square", "kind": "shape"},
        {"name": "Segitiga", "img": "triangle", "kind": "shape"}, {"name": "Bintang", "img": "star", "kind": "shape"},
        {"name": "Merah", "img": "red", "kind": "color"}, {"name": "Biru", "img": "blue", "kind": "color"},
        {"name": "Kuning", "img": "yellow", "kind": "color"}, {"name": "Hijau", "img": "green", "kind": "color"},
    ],
}
const TITLES := {"animal": "Animal Kingdom", "alphabet": "Alphabet Adventure", "shape": "Color & Shape"}
const PRAISE := ["Hebat!", "Pintar sekali!", "Bagus!", "Keren!", "Yeay, benar!"]
const PRAISE_CLIPS := ["hebat", "pintar_sekali", "bagus", "keren", "yeay_benar"]   # assets/audio/voice/
const LETTER_COLORS := [Color(0.92, 0.3, 0.3), Color(0.25, 0.55, 0.92), Color(0.3, 0.72, 0.38), Color(0.95, 0.6, 0.15)]

var world := "animal"
var questions: Array = []
var idx := 0
var stars := 0
var tries := 0
var locked := false

@onready var prompt_label: Label = %Prompt
@onready var feedback_label: Label = %Feedback
@onready var progress_label: Label = %Progress
@onready var options_box: HBoxContainer = %OptionsBox
@onready var image_holder: TextureRect = %Image
var correct_button: Button
var options: Array = []
var option_correct: Array = [false, false, false]
var hint_tween: Tween


func _ready() -> void:
    world = Game.current_world
    var items: Array = ITEMS[world].duplicate()
    items.shuffle()
    questions = items.slice(0, Game.round_size)
    %Title.text = TITLES[world]
    Game.wire(%BackButton)
    %BackButton.pressed.connect(func(): Game.goto("res://scenes/WorldSelect.tscn"))
    Game.wire(%SpeakButton)
    %SpeakButton.pressed.connect(func(): Game.say(_prompt_clips(questions[idx])))
    Game.bounce(%Mascot, 8, 0.6)
    for c in options_box.get_children():
        options.append(c)
    for i in options.size():
        Game.wire(options[i])
        options[i].pressed.connect(_on_option.bind(i))
    _show_question()


func _show_question() -> void:
    locked = false
    tries = 0
    correct_button = null
    feedback_label.text = ""
    if hint_tween:
        hint_tween.kill()
        hint_tween = null
    for b in options:
        b.disabled = false
        b.modulate = Color.WHITE
        b.scale = Vector2.ONE
        b.rotation_degrees = 0.0
    var q: Dictionary = questions[idx]
    progress_label.text = "%d / %d" % [idx + 1, questions.size()]
    if world == "alphabet":
        _build_letter_question(q)
    else:
        _build_image_question(q)
    Game.say(_prompt_clips(q), 0.35)


func _on_option(i: int) -> void:
    _on_answer(options[i], option_correct[i])


func _prompt_for(q: Dictionary) -> String:
    if world == "animal":
        return "Mana yang bernama %s?" % q["name"]
    if q["kind"] == "color":
        return "Pilih warna %s!" % q["name"]
    return "Pilih bentuk %s!" % q["name"]


## Klip narasi untuk soal (urutan diputar berurutan)
func _prompt_clips(q: Dictionary) -> Array:
    var n: String = q["name"].to_lower()
    # utamakan rekaman satu kalimat utuh (lebih mulus daripada menyambung dua klip)
    var jenis := "mana"
    if world == "alphabet":
        jenis = "huruf"
    elif world == "shape":
        jenis = "warna" if q["kind"] == "color" else "bentuk"
    var utuh := "voice/kalimat/%s_%s" % [jenis, n]
    if Game.has_clip(utuh):
        return [utuh]
    if world == "animal":
        return ["mana_yang_bernama", n]
    if world == "alphabet":
        return [n, "diawali_huruf_apa"]
    return ["pilih_warna" if q["kind"] == "color" else "pilih_bentuk", n]


## Klip setelah jawaban benar: pujian + (hewan: suara hewan) / (huruf: "A untuk Apel")
func _celebrate_clips(q: Dictionary, praise: String) -> Array:
    var n: String = q["name"].to_lower()
    if world == "animal":
        return [praise, "animal/" + n]
    if world == "alphabet":
        return [praise, "%s_untuk_%s" % [String(q["letter"]).to_lower(), n]]
    return [praise, n]


func _build_image_question(q: Dictionary) -> void:
    image_holder.visible = false
    prompt_label.text = _prompt_for(q)
    options_box.position = Vector2(0, 230)
    options_box.size = Vector2(1280, 270)
    feedback_label.position = Vector2(240, 530)
    var pool: Array = []
    for it in ITEMS[world]:
        if it["name"] != q["name"] and it.get("kind", "") == q.get("kind", ""):
            pool.append(it)
    pool.shuffle()
    var opts: Array = [q]
    opts.append_array(pool.slice(0, options.size() - 1))
    opts.shuffle()
    for i in options.size():
        var o: Dictionary = opts[i]
        var b: Button = options[i]
        b.get_node("Icon").visible = true
        b.get_node("Icon").texture = Game.tex("res://assets/img/%s.png" % o["img"])
        b.get_node("Letter").visible = false
        option_correct[i] = o["name"] == q["name"]
        if option_correct[i]:
            correct_button = b


func _build_letter_question(q: Dictionary) -> void:
    prompt_label.text = "%s diawali huruf apa?" % q["name"]
    image_holder.visible = true
    image_holder.texture = Game.tex("res://assets/img/%s.png" % q["img"])
    options_box.position = Vector2(0, 430)
    options_box.size = Vector2(1280, 190)
    feedback_label.position = Vector2(240, 630)
    var letters: Array = []
    for it in ITEMS["alphabet"]:
        if it["letter"] != q["letter"]:
            letters.append(it["letter"])
    letters.shuffle()
    var opts: Array = [q["letter"]]
    opts.append_array(letters.slice(0, options.size() - 1))
    opts.shuffle()
    for i in options.size():
        var ch: String = opts[i]
        var b: Button = options[i]
        b.custom_minimum_size = Vector2(200, 170)
        b.size = Vector2(200, 170)
        b.pivot_offset = Vector2(100, 85)
        Game.style_color_button(b, LETTER_COLORS[i % LETTER_COLORS.size()])
        b.get_node("Icon").visible = false
        var l: Label = b.get_node("Letter")
        l.visible = true
        l.text = ch
        l.position = Vector2.ZERO
        l.size = Vector2(200, 170)
        option_correct[i] = ch == q["letter"]
        if option_correct[i]:
            correct_button = b


func _on_answer(b: Button, is_correct: bool) -> void:
    if locked:
        return
    if is_correct:
        locked = true
        if hint_tween:
            hint_tween.kill()
            hint_tween = null
        b.scale = Vector2.ONE
        if tries == 0:
            stars += 1
        Game.play("correct")
        var pi := randi() % PRAISE.size()
        feedback_label.text = PRAISE[pi]
        var t := b.create_tween()
        t.tween_property(b, "scale", Vector2(1.15, 1.15), 0.15)
        t.tween_property(b, "scale", Vector2.ONE, 0.15)
        Game.star_burst(self, b.global_position + b.size / 2.0)
        Game.say(_celebrate_clips(questions[idx], PRAISE_CLIPS[pi]), 0.45)
        await get_tree().create_timer(0.9).timeout
        await Game.wait_voice(5.0)
        if not is_inside_tree():
            return
        await get_tree().create_timer(0.4).timeout
        if is_inside_tree():
            _next()
    else:
        tries += 1
        Game.play("wrong")
        b.disabled = true
        var t := b.create_tween()
        for r in [-8.0, 8.0, -6.0, 6.0, 0.0]:
            t.tween_property(b, "rotation_degrees", r, 0.06)
        if tries == 1:
            feedback_label.text = "Belum tepat, coba lagi ya!"
            Game.say(["belum_tepat"], 0.3)
        else:
            feedback_label.text = "Petunjuk: lihat yang bergoyang!"
            Game.say(["petunjuk"], 0.3)
            _hint(correct_button)


func _hint(b: Button) -> void:
    if b == null:
        return
    hint_tween = b.create_tween().set_loops()
    hint_tween.tween_property(b, "scale", Vector2(1.1, 1.1), 0.3)
    hint_tween.tween_property(b, "scale", Vector2.ONE, 0.3)


func _next() -> void:
    idx += 1
    if idx >= questions.size():
        Game.round_correct = stars
        Game.round_total = questions.size()
        Game.goto("res://scenes/Match.tscn")
    else:
        _show_question()
