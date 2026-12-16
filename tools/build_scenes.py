# Generator file .tscn (supaya semua node tampil di editor Godot). Jalankan: python3 tools/build_scenes.py
import os
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "..", "scenes")
DEEP = (0.16, 0.22, 0.38)
def C(c, a=1.0): return "Color(%.3f, %.3f, %.3f, %.2f)" % (c[0], c[1], c[2], a)
def lighten(c, a): return tuple(x + (1-x)*a for x in c)
def darken(c, a): return tuple(x*(1-a) for x in c)

class Scene:
    def __init__(s, name, script):
        s.name, s.script = name, script; s.ext = {}; s.sub = []; s.nodes = []; s.n = 0
    def tex(s, p):
        p = "res://assets/img/%s.png" % p
        if p not in s.ext: s.ext[p] = "t%d" % (len(s.ext) + 2)
        return 'ExtResource("%s")' % s.ext[p]
    def box(s, color, kind):
        s.n += 1; i = "sb%d" % s.n
        if kind == "btn":
            L = ["bg_color = " + C(color), "border_width_bottom = 8", "border_color = " + C(darken(color, .3)),
                 "content_margin_left = 16.0", "content_margin_right = 16.0"] + ["corner_radius_%s = 24" % k for k in ("top_left", "top_right", "bottom_right", "bottom_left")]
        else:
            L = ["bg_color = " + C(color), "border_color = " + C((0.95, 0.65, 0.2))] + ["border_width_%s = 6" % k for k in ("left", "top", "right", "bottom")] + \
                ["corner_radius_%s = 32" % k for k in ("top_left", "top_right", "bottom_right", "bottom_left")] + \
                ["shadow_color = Color(0, 0, 0, 0.2)", "shadow_size = 8", "shadow_offset = Vector2(0, 5)"]
        s.sub.append('[sub_resource type="StyleBoxFlat" id="%s"]\n' % i + "\n".join(L) + "\n")
        return 'SubResource("%s")' % i
    def node(s, name, typ, parent, props):
        h = '[node name="%s" type="%s"' % (name, typ) + (' parent="%s"' % parent if parent else "") + "]"
        s.nodes.append(h + "\n" + "\n".join(props) + "\n")
    def save(s):
        txt = "[gd_scene load_steps=%d format=3]\n\n" % (len(s.ext) + len(s.sub) + 2)
        txt += '[ext_resource type="Script" path="res://scripts/%s" id="1"]\n' % s.script
        for p, i in s.ext.items(): txt += '[ext_resource type="Texture2D" path="%s" id="%s"]\n' % (p, i)
        txt += "\n" + "\n".join(s.sub) + "\n" + "\n".join(s.nodes)
        open(os.path.join(OUT, s.name + ".tscn"), "w").write(txt)

def rect(x, y, w, h): return ["layout_mode = 0", "offset_left = %g" % x, "offset_top = %g" % y, "offset_right = %g" % (x+w), "offset_bottom = %g" % (y+h), "pivot_offset = Vector2(%g, %g)" % (w/2, h/2)]
def root(s): s.node(s.name, "Control", None, ["layout_mode = 3", "anchors_preset = 15", "anchor_right = 1.0", "anchor_bottom = 1.0", "grow_horizontal = 2", "grow_vertical = 2", 'script = ExtResource("1")'])
def bg(s): s.node("Background", "TextureRect", ".", ["layout_mode = 1", "anchors_preset = 15", "anchor_right = 1.0", "anchor_bottom = 1.0", "grow_horizontal = 2", "grow_vertical = 2", "mouse_filter = 2", "texture = " + s.tex("bg"), "expand_mode = 1"])
def img(s, name, parent, tex, x, y, w, h): s.node(name, "TextureRect", parent, rect(x, y, w, h) + ["mouse_filter = 2", "unique_name_in_owner = true", "texture = " + s.tex(tex), "expand_mode = 1", "stretch_mode = 5"])
def label(s, name, parent, text, x, y, w, h, fs, color=(1, 1, 1), outline=DEEP):
    s.node(name, "Label", parent, rect(x, y, w, h) + ["mouse_filter = 2", "unique_name_in_owner = true", 'text = "%s"' % text, "horizontal_alignment = 1", "vertical_alignment = 1",
        "theme_override_colors/font_color = " + C(color), "theme_override_colors/font_outline_color = " + C(outline), "theme_override_constants/outline_size = %d" % max(4, fs // 8), "theme_override_font_sizes/font_size = %d" % fs])
def button(s, name, parent, text, color, x, y, w, h, fs, box=False):
    lay = ["layout_mode = 2", "custom_minimum_size = Vector2(%g, %g)" % (w, h), "pivot_offset = Vector2(%g, %g)" % (w/2, h/2)] if box else rect(x, y, w, h)
    p = lay + ["unique_name_in_owner = true", "focus_mode = 0", 'text = "%s"' % text, "theme_override_font_sizes/font_size = %d" % fs,
        "theme_override_colors/font_outline_color = " + C(DEEP), "theme_override_constants/outline_size = %d" % max(3, fs // 10)]
    for k in ("font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"): p.append("theme_override_colors/%s = Color(1, 1, 1, 1)" % k)
    for st, col in (("normal", color), ("hover", lighten(color, .15)), ("pressed", darken(color, .15)), ("disabled", (.6, .6, .65))):
        p.append("theme_override_styles/%s = %s" % (st, s.box(col, "btn")))
    s.node(name, "Button", parent, p)

# ---------------- Menu ----------------
s = Scene("Menu", "Menu.gd"); root(s); bg(s)
img(s, "Cat", ".", "cat", 40, 470, 150, 150); img(s, "Rabbit", ".", "rabbit", 1090, 480, 150, 150); img(s, "Lion", ".", "lion", 1110, 270, 130, 130)
img(s, "Mascot", ".", "mascot", 110, 190, 400, 440)
label(s, "Title", ".", "Little Explorers", 480, 50, 760, 120, 92, (1, .87, .25)); label(s, "Subtitle", ".", "Dunia Belajar Ceria", 480, 165, 760, 70, 46)
s.node("Buttons", "VBoxContainer", ".", rect(620, 290, 360, 320) + ["theme_override_constants/separation = 22"])
button(s, "StartButton", "Buttons", "Mulai", (.25, .75, .3), 0, 0, 360, 96, 46, True)
button(s, "MusicButton", "Buttons", "Musik: Hidup", (.95, .6, .15), 0, 0, 360, 84, 38, True)
button(s, "QuitButton", "Buttons", "Keluar", (.9, .3, .3), 0, 0, 360, 84, 38, True)
label(s, "Footer", ".", "Untuk anak TK usia 4-6 tahun", 340, 670, 600, 40, 26); s.save()

# ---------------- WorldSelect ----------------
s = Scene("WorldSelect", "WorldSelect.gd"); root(s); bg(s)
button(s, "BackButton", ".", "Kembali", (.9, .3, .3), 24, 20, 190, 66, 30)
label(s, "Title", ".", "Pilih Dunia", 340, 20, 600, 90, 70, (1, .87, .25)); label(s, "Sub", ".", "Ayo jelajahi dunia dan belajar bersama!", 290, 105, 700, 50, 32)
for i, (t, sub, icon, col) in enumerate([("Animal Kingdom", "Kenali hewan", "lion", (.25, .72, .35)), ("Alphabet Adventure", "Kenali huruf", "abc", (.58, .38, .88)), ("Color & Shape", "Warna dan bentuk", "shapes_icon", (.96, .6, .15))]):
    c = "Card%d" % (i+1)
    s.node(c, "Button", ".", rect(70 + i*380, 190, 340, 440) + ["focus_mode = 0", "theme_override_styles/normal = " + s.box((1, 1, 1), "card"), "theme_override_styles/hover = " + s.box((1, .97, .8), "card"),
        "theme_override_styles/pressed = " + s.box((1, .92, .6), "card"), "theme_override_styles/disabled = " + s.box((.85, .85, .88), "card")])
    s.node("Icon", "TextureRect", c, rect(40, 25, 260, 230) + ["mouse_filter = 2", "texture = " + s.tex(icon), "expand_mode = 1", "stretch_mode = 5"])
    s.node("Name", "Label", c, rect(0, 262, 340, 50) + ["mouse_filter = 2", 'text = "%s"' % t, "horizontal_alignment = 1", "vertical_alignment = 1", "theme_override_colors/font_color = " + C(col), "theme_override_colors/font_outline_color = Color(1, 1, 1, 1)", "theme_override_constants/outline_size = 4", "theme_override_font_sizes/font_size = 30"])
    s.node("Desc", "Label", c, rect(0, 312, 340, 40) + ["mouse_filter = 2", 'text = "%s"' % sub, "horizontal_alignment = 1", "vertical_alignment = 1", "theme_override_colors/font_color = Color(0.3, 0.3, 0.4, 1)", "theme_override_font_sizes/font_size = 26"])
    for k in range(3): s.node("Star%d" % (k+1), "TextureRect", c, rect(80 + k*62, 365, 56, 56) + ["mouse_filter = 2", "texture = " + s.tex("star_gray"), "expand_mode = 1", "stretch_mode = 5"])
s.save()

# ---------------- Quiz ----------------
s = Scene("Quiz", "Quiz.gd"); root(s); bg(s)
button(s, "BackButton", ".", "Kembali", (.9, .3, .3), 24, 20, 190, 66, 30)
label(s, "Title", ".", "Animal Kingdom", 340, 18, 600, 70, 48, (1, .87, .25))
img(s, "StarIcon", ".", "star_gold", 1030, 24, 56, 56); label(s, "Progress", ".", "1 / 5", 1090, 24, 150, 56, 40)
label(s, "Prompt", ".", "Mana yang bernama Kucing?", 100, 105, 900, 90, 50)
button(s, "SpeakButton", ".", "Dengar", (.25, .6, .95), 1030, 115, 170, 70, 30)
img(s, "Image", ".", "apple", 520, 190, 240, 230); s.nodes[-1] = s.nodes[-1].replace("offset_top", "offset_top")
s.node("OptionsBox", "HBoxContainer", ".", rect(0, 230, 1280, 270) + ["unique_name_in_owner = true", "theme_override_constants/separation = 40", "alignment = 1"])
for k, tx in enumerate(["elephant", "lion", "dog"]):
    n = "Option%d" % (k+1)
    s.node(n, "Button", "OptionsBox", ["layout_mode = 2", "custom_minimum_size = Vector2(240, 260)", "pivot_offset = Vector2(120, 130)", "focus_mode = 0",
        "theme_override_styles/normal = " + s.box((1, 1, 1), "card"), "theme_override_styles/hover = " + s.box((1, .97, .8), "card"),
        "theme_override_styles/pressed = " + s.box((1, .92, .6), "card"), "theme_override_styles/disabled = " + s.box((.85, .85, .88), "card")])
    s.node("Icon", "TextureRect", "OptionsBox/" + n, rect(20, 20, 200, 220) + ["mouse_filter = 2", "texture = " + s.tex(tx), "expand_mode = 1", "stretch_mode = 5"])
    s.node("Letter", "Label", "OptionsBox/" + n, rect(0, 0, 240, 260) + ["visible = false", "mouse_filter = 2", 'text = "A"', "horizontal_alignment = 1", "vertical_alignment = 1",
        "theme_override_colors/font_color = Color(1, 1, 1, 1)", "theme_override_colors/font_outline_color = " + C(DEEP), "theme_override_constants/outline_size = 12", "theme_override_font_sizes/font_size = 110"])
label(s, "Feedback", ".", "", 240, 530, 800, 70, 52, (1, .87, .25))
img(s, "Mascot", ".", "mascot", 10, 545, 160, 170); s.save()

# ---------------- Result ----------------
s = Scene("Result", "Result.gd"); root(s); bg(s)
img(s, "Mascot", ".", "mascot", 60, 200, 420, 460)
label(s, "Title", ".", "Hebat!", 440, 50, 800, 110, 80, (1, .87, .25)); label(s, "Sub", ".", "Kamu telah menyelesaikan level ini!", 440, 165, 800, 60, 38)
for k in range(3): img(s, "Star%d" % (k+1), ".", "star_gold", 520 + k*190, 250, 170, 170)
label(s, "Score", ".", "Benar tanpa salah: 0 dari 5", 440, 440, 800, 50, 34)
button(s, "AgainButton", ".", "Main Lagi", (.25, .75, .3), 500, 520, 300, 90, 40); button(s, "WorldsButton", ".", "Menu Dunia", (.95, .6, .15), 830, 520, 300, 90, 40)
s.save()

# ---------------- Match (drag & drop) ----------------
s = Scene("Match", "Match.gd"); root(s); bg(s)
button(s, "BackButton", ".", "Kembali", (.9, .3, .3), 24, 20, 190, 66, 30)
label(s, "Title", ".", "Seret dan Letakkan", 340, 18, 600, 70, 48, (1, .87, .25))
img(s, "StarIcon", ".", "star_gold", 1030, 24, 56, 56); label(s, "Progress", ".", "0 / 4", 1090, 24, 150, 56, 40)
label(s, "Prompt", ".", "Seret hewan ke rumahnya!", 100, 105, 1000, 90, 50)
label(s, "Feedback", ".", "", 240, 650, 800, 60, 46, (1, .87, .25))
img(s, "Mascot", ".", "mascot", 1110, 100, 150, 160)
for k, tx in enumerate(["star", "circle", "square", "triangle"]):
    s.node("Item%d" % (k+1), "TextureRect", ".", rect(280 + k*190, 215, 150, 150) + ["mouse_filter = 0", "texture = " + s.tex(tx), "expand_mode = 1", "stretch_mode = 5"])
for k, tx in enumerate(["star_hole", "circle_hole", "square_hole", "triangle_hole"]):
    n = "Target%d" % (k+1)
    s.node(n, "Panel", ".", rect(65 + k*300, 400, 250, 230) + ["mouse_filter = 2", "theme_override_styles/panel = " + s.box((1, 1, 1), "card")])
    s.node("Icon", "TextureRect", n, rect(20, 12, 210, 206) + ["mouse_filter = 2", "texture = " + s.tex(tx), "expand_mode = 1", "stretch_mode = 5"])
    s.node("Label", "Label", n, rect(0, 168, 250, 50) + ["visible = false", "mouse_filter = 2", 'text = "Teks"', "horizontal_alignment = 1", "vertical_alignment = 1",
        "theme_override_colors/font_color = Color(0.3, 0.3, 0.4, 1)", "theme_override_colors/font_outline_color = Color(1, 1, 1, 1)", "theme_override_constants/outline_size = 6", "theme_override_font_sizes/font_size = 36"])
s.save(); print("scene selesai")
