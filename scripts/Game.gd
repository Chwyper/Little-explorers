extends Node
## Autoload "Game": data global, audio, transisi scene, dan helper UI.

const FONT_PATH := "res://assets/fonts/font.ttf"   # taruh font Google Fonts di sini (mis. Baloo2)
const DEEP := Color(0.16, 0.22, 0.38)

const SAVE_PATH := "user://progress.json"
const STICKERS := {
    "animal": ["cat", "dog", "cow", "lion", "rabbit", "elephant", "pig", "duck", "frog"],
    "alphabet": ["apple", "ball", "cat", "fish", "cow", "elephant"],
    "shape": ["circle", "square", "triangle", "star", "red", "blue", "yellow", "green"],
}
const LETTER_OF := {"apple": "A", "ball": "B", "cat": "K", "fish": "I", "cow": "S", "elephant": "G"}

var world_stars := {"animal": 0, "alphabet": 0, "shape": 0}   # bintang terbaik per dunia (0-3)
var stickers := {"animal": {}, "alphabet": {}, "shape": {}}   # id -> 1 biasa, 2 berkilau
var new_sticker := ""
var round_correct := 0   # benar tanpa salah di kuis
var round_total := 5
var last_total := 9
var current_world := "animal"
var last_stars := 0
var round_size := 5
var music_on := true
var welcomed := false      # sapaan suara di menu hanya sekali per sesi
var ui_font: Font = null

const BGM_DB := -10.0
const BGM_DUCK_DB := -19.0   # musik dipelankan saat narasi berbicara

var _sfx := {}   # satu pemutar per efek, supaya efek tidak saling memotong
var _voice: AudioStreamPlayer
var _bgm: AudioStreamPlayer
var _streams := {}
var _fade: ColorRect
var _busy := false
var _voice_queue: Array = []
var _say_id := 0
var _pending := false
var _bgm_tween: Tween
var _audio_cache := {}


func _ready() -> void:
    randomize()
    load_progress()
    if ResourceLoader.exists(FONT_PATH):
        ui_font = load(FONT_PATH)
    for n in ["click", "correct", "wrong", "win"]:
        _streams[n] = load("res://assets/audio/%s.wav" % n)
        var p := AudioStreamPlayer.new()
        p.stream = _streams[n]
        p.max_polyphony = 3
        add_child(p)
        _sfx[n] = p
    _voice = _new_voice_player()
    _bgm = AudioStreamPlayer.new()
    _bgm.stream = load("res://assets/audio/bgm.wav")
    _bgm.volume_db = BGM_DB
    _bgm.finished.connect(_on_bgm_finished)
    add_child(_bgm)
    if music_on:
        _bgm.play()
    var layer := CanvasLayer.new()
    layer.layer = 100
    add_child(layer)
    _fade = ColorRect.new()
    _fade.color = Color(1, 1, 1, 0)
    _fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(_fade)
    _fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _on_bgm_finished() -> void:
    if music_on:
        _bgm.play()


func toggle_music() -> void:
    music_on = not music_on
    if music_on:
        _bgm.play()
    else:
        _bgm.stop()
    save_progress()


## Pasang suara klik ke tombol yang sudah ada di scene
func wire(b: BaseButton) -> void:
    b.pressed.connect(play.bind("click"))


func play(sfx_name: String) -> void:
    if _sfx.has(sfx_name):
        _sfx[sfx_name].play()


func _new_voice_player() -> AudioStreamPlayer:
    var p := AudioStreamPlayer.new()
    p.finished.connect(_next_voice)
    add_child(p)
    return p


## Hentikan narasi dengan fade singkat (berhenti mendadak menimbulkan bunyi "tek")
func _fade_out_voice() -> void:
    if not _voice.playing:
        return
    var old := _voice
    old.finished.disconnect(_next_voice)
    _voice = _new_voice_player()
    var t := create_tween()
    t.tween_property(old, "volume_db", -50.0, 0.12)
    t.tween_callback(old.queue_free)


func has_clip(clip: String) -> bool:
    return _find_audio(clip) != ""


## Cari file audio res://assets/audio/<folder>/<nama>.(wav|ogg|mp3). Mengembalikan "" bila tidak ada.
func _find_audio(clip: String) -> String:
    var base := "res://assets/audio/%s" % (clip if clip.contains("/") else "voice/" + clip)
    for ext in ["wav", "ogg", "mp3"]:
        var p := "%s.%s" % [base, ext]
        if ResourceLoader.exists(p):
            return p
    return ""


## Putar beberapa klip berurutan. Klip tanpa "/" diambil dari assets/audio/voice (mis. "kucing"),
## klip dengan "/" dari folder lain (mis. "animal/kucing" = suara hewan kucing).
## Klip yang filenya tidak ada dilewati begitu saja. delay = jeda sebelum mulai (detik).
func say(clips: Array, delay: float = 0.0) -> void:
    _say_id += 1
    var my_id := _say_id
    _fade_out_voice()
    _voice_queue = clips.duplicate()
    _pending = true
    if delay > 0.0:
        await get_tree().create_timer(delay).timeout
        if my_id != _say_id:
            return   # digantikan oleh say() yang lebih baru
    _pending = false
    _next_voice()


func _next_voice() -> void:
    while not _voice_queue.is_empty():
        var p := _find_audio(String(_voice_queue.pop_front()).to_lower())
        if p == "":
            continue
        if not _audio_cache.has(p):
            _audio_cache[p] = load(p)
        _voice.stream = _audio_cache[p]
        _voice.play()
        _duck_music(true)
        return
    _duck_music(false)


func _duck_music(on: bool) -> void:
    if _bgm_tween:
        _bgm_tween.kill()
    _bgm_tween = create_tween()
    _bgm_tween.tween_property(_bgm, "volume_db", BGM_DUCK_DB if on else BGM_DB, 0.25)


func stop_voice() -> void:
    _say_id += 1
    _pending = false
    _voice_queue.clear()
    _fade_out_voice()
    _duck_music(false)


func is_speaking() -> bool:
    return _pending or _voice.playing or not _voice_queue.is_empty()


## Tunggu narasi selesai (maksimal max_time detik, supaya game tidak macet).
func wait_voice(max_time: float = 5.0) -> void:
    var t := 0.0
    while is_speaking() and t < max_time:
        await get_tree().process_frame
        t += get_process_delta_time()


## Putar satu kata narasi (mis. "kucing" -> assets/audio/voice/kucing.wav)
func speak(word: String) -> void:
    say([word])


func star_rating(correct_first_try: int, total: int) -> int:
    return ceili(3.0 * correct_first_try / float(maxi(total, 1)))


func award_sticker(world: String) -> void:
    if not STICKERS.has(world):
        return
    var owned: Dictionary = stickers[world]
    var pool: Array = []
    for id in STICKERS[world]:
        if not owned.has(id):
            pool.append(id)
    if pool.is_empty():
        for id in STICKERS[world]:
            if int(owned.get(id, 0)) < 2:
                pool.append(id)
    if pool.is_empty():
        pool = STICKERS[world].duplicate()
    new_sticker = String(pool.pick_random())
    owned[new_sticker] = mini(int(owned.get(new_sticker, 0)) + 1, 2)
    save_progress()


func sticker_card(world: String, id: String, level: int, side: float) -> Panel:
    var panel := Panel.new()
    panel.size = Vector2(side, side)
    panel.pivot_offset = panel.size / 2.0
    panel.add_theme_stylebox_override("panel", _box_card(Color(1, 0.86, 0.3) if level >= 2 else Color.WHITE))
    if level <= 0:
        var unknown := make_label("?", int(side * 0.5))
        panel.add_child(unknown)
        unknown.size = panel.size
        return panel
    panel.add_child(make_image("res://assets/img/%s.png" % id, panel.size * 0.1, panel.size * 0.8))
    if world == "alphabet":
        var letter := make_label(LETTER_OF.get(id, ""), int(side * 0.3))
        panel.add_child(letter)
        letter.size = panel.size * 0.4
    return panel


func save_progress() -> void:
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify({"stars": world_stars, "stickers": stickers, "music": music_on}))


func load_progress() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
    if typeof(data) != TYPE_DICTIONARY:
        return
    if data.has("stars") and typeof(data["stars"]) == TYPE_DICTIONARY:
        for k in world_stars:
            if data["stars"].has(k):
                world_stars[k] = clampi(int(data["stars"][k]), 0, 3)
    if typeof(data.get("stickers", {})) == TYPE_DICTIONARY:
        var saved_stickers: Dictionary = data.get("stickers", {})
        for world in stickers:
            var saved_world: Variant = saved_stickers.get(world, {})
            if typeof(saved_world) != TYPE_DICTIONARY:
                continue
            for id in saved_world:
                if id in STICKERS[world]:
                    stickers[world][id] = clampi(int(saved_world[id]), 1, 2)
    music_on = bool(data.get("music", true))


func goto(path: String) -> void:
    if _busy:
        return
    _busy = true
    stop_voice()
    var t := create_tween()
    t.tween_property(_fade, "color:a", 1.0, 0.2)
    await t.finished
    get_tree().change_scene_to_file(path)
    await get_tree().process_frame
    var t2 := create_tween()
    t2.tween_property(_fade, "color:a", 0.0, 0.25)
    await t2.finished
    _busy = false


# ---------------------------------------------------------------- helper UI
func tex(path: String) -> Texture2D:
    return load(path)


func add_bg(parent: Control) -> void:
    var bg := TextureRect.new()
    bg.texture = tex("res://assets/img/bg.png")
    bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bg.stretch_mode = TextureRect.STRETCH_SCALE
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func make_label(text: String, font_size: int = 40, color: Color = Color.WHITE) -> Label:
    var l := Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", font_size)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_outline_color", DEEP)
    l.add_theme_constant_override("outline_size", maxi(4, int(font_size / 8.0)))
    if ui_font:
        l.add_theme_font_override("font", ui_font)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l


func make_image(path: String, pos: Vector2, size: Vector2) -> TextureRect:
    var t := TextureRect.new()
    t.texture = tex(path)
    t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    t.mouse_filter = Control.MOUSE_FILTER_IGNORE
    t.position = pos
    t.size = size
    t.pivot_offset = size / 2.0
    return t


func _box(color: Color, radius: int = 24) -> StyleBoxFlat:
    var sb := StyleBoxFlat.new()
    sb.bg_color = color
    sb.set_corner_radius_all(radius)
    sb.border_width_bottom = 8
    sb.border_color = color.darkened(0.3)
    sb.content_margin_left = 16
    sb.content_margin_right = 16
    return sb


func make_button(text: String, color: Color, min_size: Vector2 = Vector2(280, 84), font_size: int = 38) -> Button:
    var b := Button.new()
    b.text = text
    b.custom_minimum_size = min_size
    b.focus_mode = Control.FOCUS_NONE
    b.pivot_offset = min_size / 2.0
    b.add_theme_font_size_override("font_size", font_size)
    for c in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
        b.add_theme_color_override(c, Color.WHITE)
    b.add_theme_color_override("font_outline_color", DEEP)
    b.add_theme_constant_override("outline_size", maxi(3, int(font_size / 10.0)))
    if ui_font:
        b.add_theme_font_override("font", ui_font)
    b.add_theme_stylebox_override("normal", _box(color))
    b.add_theme_stylebox_override("hover", _box(color.lightened(0.15)))
    b.add_theme_stylebox_override("pressed", _box(color.darkened(0.15)))
    b.add_theme_stylebox_override("disabled", _box(Color(0.6, 0.6, 0.65)))
    b.pressed.connect(play.bind("click"))
    return b


func style_color_button(b: Button, color: Color) -> void:
    b.add_theme_stylebox_override("normal", _box(color))
    b.add_theme_stylebox_override("hover", _box(color.lightened(0.15)))
    b.add_theme_stylebox_override("pressed", _box(color.darkened(0.15)))
    b.add_theme_stylebox_override("disabled", _box(Color(0.6, 0.6, 0.65)))


func style_card(b: Button, color: Color = Color.WHITE) -> void:
    b.add_theme_stylebox_override("normal", _box_card(color))
    b.add_theme_stylebox_override("hover", _box_card(Color(1, 0.97, 0.8)))
    b.add_theme_stylebox_override("pressed", _box_card(Color(1, 0.92, 0.6)))
    b.add_theme_stylebox_override("disabled", _box_card(Color(0.85, 0.85, 0.88)))


func _box_card(color: Color) -> StyleBoxFlat:
    var sb := StyleBoxFlat.new()
    sb.bg_color = color
    sb.set_corner_radius_all(32)
    sb.set_border_width_all(6)
    sb.border_color = Color(0.95, 0.65, 0.2)
    sb.shadow_color = Color(0, 0, 0, 0.2)
    sb.shadow_size = 8
    sb.shadow_offset = Vector2(0, 5)
    return sb


func bounce(node: Control, amp: float = 12.0, time: float = 0.8, delay: float = 0.0) -> void:
    var y0 := node.position.y
    var t := node.create_tween().set_loops()
    if delay > 0.0:
        t.tween_interval(delay)
    t.tween_property(node, "position:y", y0 - amp, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    t.tween_property(node, "position:y", y0, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func pop_in(node: Control, delay: float = 0.0) -> void:
    node.scale = Vector2.ZERO
    var t := node.create_tween()
    t.tween_interval(delay)
    t.tween_property(node, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func star_burst(parent: Node, pos: Vector2, amount: int = 16) -> void:
    var p := CPUParticles2D.new()
    p.texture = tex("res://assets/img/star_gold.png")
    p.position = pos
    p.amount = amount
    p.one_shot = true
    p.explosiveness = 1.0
    p.lifetime = 1.1
    p.direction = Vector2(0, -1)
    p.spread = 180.0
    p.initial_velocity_min = 180.0
    p.initial_velocity_max = 380.0
    p.gravity = Vector2(0, 500)
    p.scale_amount_min = 0.15
    p.scale_amount_max = 0.35
    p.emitting = true
    parent.add_child(p)
    get_tree().create_timer(1.6).timeout.connect(p.queue_free)
