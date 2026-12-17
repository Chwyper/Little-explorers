# Little Explorers - Dunia Belajar Ceria (Final v0.4)
Godot 4.3+ (GDScript). Gunakan Godot 4 versi Standard (BUKAN .NET, BUKAN Godot 3).

## Menjalankan
1. Ekstrak zip. Buka Godot -> Import -> pilih `project.godot` -> Import & Edit.
2. Tunggu import selesai (progress kanan-bawah; pertama kali agak lama karena folder `.godot` dibuat ulang). Tekan F5 (atau tombol Play di kanan atas).
3. Nyalakan speaker/volume - game punya narasi suara dan suara hewan.

## Melihat & mengedit tampilan tanpa Play
Panel FileSystem (kiri-bawah) -> folder `scenes` -> double-click `Menu.tscn` / `WorldSelect.tscn` / `Quiz.tscn` / `Result.tscn` / `Album.tscn`.
Pilih tab **2D** di tengah atas. Semua gambar, teks, tombol bisa digeser & diubah di editor.
Menjalankan scene yang sedang dibuka saja: F6.

## Struktur
scenes/ (tampilan) | scripts/ (logika) | assets/ (img, audio, fonts, voice) | tools/ (generator suara)
Ubah soal: scripts/Quiz.gd -> konstanta ITEMS. Suara: Game.say([...]) di scripts/Game.gd.
Ganti font: taruh .ttf di assets/fonts/, lalu Project > Project Settings > GUI > Theme > Custom Font.

## Suara (baru di v0.4)
- **Suara hewan** (`assets/audio/animal/`): diputar saat jawaban benar di Animal Kingdom (kuis dan seret-letakkan).
  Kucing, anjing, sapi, babi, katak = rekaman asli; singa, gajah, bebek, kelinci = sintesis (boleh ditimpa rekaman asli, nama file sama).
- **Narasi** (`assets/audio/voice/`): soal dibacakan ("Mana yang bernama Kucing?"), tombol **Dengar** mengulang soal,
  pujian, "belum tepat, coba lagi", petunjuk, dan "A untuk Apel" di dunia huruf. Musik latar otomatis dipelankan saat narasi.
- Semua klip bisa diganti rekaman sendiri: timpa file dengan nama yang sama (.wav/.ogg/.mp3). Klip yang tidak ada dilewati.
- Font default: Fredoka One (`assets/fonts/font.ttf`). Kredit & lisensi aset: `CREDITS.md`.
- `tools/make_audio.py` membuat ulang semua suara (opsional; butuh espeak-ng, mbrola-id1, ffmpeg).

## Alur game
Menu -> Pilih Dunia -> Kuis (5 soal) -> Seret & Letakkan (drag-and-drop) -> Hasil (stiker) -> Album Stiker
Koleksi stiker tiap dunia (termasuk stiker berkilau) dan musik tersimpan otomatis di user://progress.json.
Untuk reset: hapus file tersebut (Godot: menu Project > Open User Data Folder).

## Mengubah isi mini-game
- Kuis: scripts/Quiz.gd -> ITEMS
- Drag & drop: scripts/Match.gd -> FARM, FOREST, LETTERS, SHAPES
- Tampilan Match: scenes/Match.tscn (bagian item/target dibuat saat game berjalan)

## Apa yang bisa diedit di editor (tanpa Play)
Buka scene lewat FileSystem -> scenes -> double-click, lalu pilih tab 2D.
- Menu.tscn, WorldSelect.tscn, Result.tscn, Album.tscn : semua elemen.
- Quiz.tscn  : Option1-3 (kartu jawaban), Image, Prompt, tombol, maskot. (Mode huruf memakai node "Letter" di dalam tiap Option.)
- Match.tscn : Item1-4 (yang diseret) dan Target1-4 (kotak tujuan, beserta Icon & Label di dalamnya).
Yang diatur script saat game jalan: isi gambar/teks, serta posisi & jumlah Item/Target (menyesuaikan dunia).
Mau ubah warna/ukuran/gaya: pilih node -> panel Inspector -> Theme Overrides.
Mau mengubah posisi Item/Target: ubah di scripts/Match.gd (fungsi _build).
