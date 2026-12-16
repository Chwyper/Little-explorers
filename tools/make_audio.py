#!/usr/bin/env python3
"""Generator aset suara Little Explorers (opsional - hasilnya sudah ada di assets/audio).

Dipakai untuk membuat ulang:
  1. assets/audio/animal/*.wav  -> suara hewan
       kucing, anjing, sapi, babi, katak : rekaman asli ESC-50 (lihat CREDITS.md), diberi argumen --esc
       singa, gajah, bebek, kelinci      : sintesis (numpy), bisa diganti rekaman asli kapan saja
  2. assets/audio/voice/*.wav   -> narasi suara bahasa Indonesia (espeak-ng + mbrola-id1)

Pemakaian (dari folder project):
  python3 tools/make_audio.py --esc /path/ke/ESC-50/audio
Butuh: python3, numpy, scipy, espeak-ng, mbrola, mbrola-id1, ffmpeg.
Mengganti suara: cukup taruh file .wav/.ogg dengan nama yang sama di assets/audio/animal atau voice.
"""
import argparse, os, subprocess, tempfile
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

SR = 44100
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
ANIMAL_DIR = os.path.join(ROOT, "assets", "audio", "animal")
VOICE_DIR = os.path.join(ROOT, "assets", "audio", "voice")
rng = np.random.default_rng(7)


# ------------------------------------------------------------------ util
def save(path, x, peak=0.8):
    x = np.asarray(x, dtype=np.float64)
    m = np.max(np.abs(x)) or 1.0
    x = x / m * peak
    os.makedirs(os.path.dirname(path), exist_ok=True)
    wavfile.write(path, SR, (x * 32767).astype(np.int16))


def fade(x, a=0.01, b=0.06):
    x = x.copy()
    na, nb = int(a * SR), int(b * SR)
    x[:na] *= np.linspace(0, 1, na)
    x[-nb:] *= np.linspace(1, 0, nb)
    return x


def bp(x, lo, hi, order=2):
    return sosfilt(butter(order, [lo, hi], btype="band", fs=SR, output="sos"), x)


def lp(x, f, order=2):
    return sosfilt(butter(order, f, btype="low", fs=SR, output="sos"), x)


def hp(x, f, order=2):
    return sosfilt(butter(order, f, btype="high", fs=SR, output="sos"), x)


def saw(freq):
    """Gelombang gigi gergaji dari kurva frekuensi (per sampel)."""
    phase = np.cumsum(freq) / SR
    return 2 * (phase % 1.0) - 1


def formants(x, fs_list, bws, gains):
    out = np.zeros_like(x)
    for f, bw, g in zip(fs_list, bws, gains):
        out += g * bp(x, max(f - bw / 2, 20), f + bw / 2)
    return out


def env(n, attack, release):
    e = np.ones(n)
    na, nr = int(attack * SR), int(release * SR)
    e[:na] = np.linspace(0, 1, na)
    e[-nr:] = np.linspace(1, 0, nr) ** 1.5
    return e


# ------------------------------------------------------------------ hewan asli (ESC-50)
def esc_clip(esc_dir, name, start=None, end=None, max_len=2.0):
    sr, x = wavfile.read(os.path.join(esc_dir, name + ".wav"))
    x = x.astype(np.float64) / 32768
    if x.ndim > 1:
        x = x.mean(1)
    assert sr == SR
    if start is None:  # potong bagian aktif saja
        w = int(0.02 * SR)
        n = len(x) // w
        e = np.sqrt((x[: n * w].reshape(n, w) ** 2).mean(1))
        idx = np.where(e > e.max() * 0.04)[0]
        start, end = idx[0] * 0.02, (idx[-1] + 1) * 0.02
    x = x[int(start * SR): int(end * SR)]
    x = x[: int(max_len * SR)]
    return fade(hp(x, 70), 0.01, 0.08)


def frog_two_croaks(esc_dir):
    sr, x = wavfile.read(os.path.join(esc_dir, "1-15689-A-4.wav"))
    x = x.astype(np.float64) / 32768
    w = int(0.02 * SR)
    n = len(x) // w
    e = np.sqrt((x[: n * w].reshape(n, w) ** 2).mean(1))
    act = e > e.max() * 0.25
    segs, i = [], 0
    while i < n and len(segs) < 2:
        if act[i]:
            j = i
            while j < n and (act[j] or act[min(j + 5, n - 1)]):
                j += 1
            segs.append((max(i - 5, 0) * w, min(j + 8, n) * w))
            i = j + 10
        else:
            i += 1
    parts = [fade(hp(x[a:b], 150), 0.01, 0.05) for a, b in segs]
    gap = np.zeros(int(0.12 * SR))
    return np.concatenate([parts[0], gap, parts[1]])


def make_real(esc_dir):
    save(f"{ANIMAL_DIR}/kucing.wav", esc_clip(esc_dir, "4-120160-A-5"))
    save(f"{ANIMAL_DIR}/anjing.wav", esc_clip(esc_dir, "5-231762-A-0"))
    save(f"{ANIMAL_DIR}/sapi.wav", esc_clip(esc_dir, "2-103426-A-3"))
    save(f"{ANIMAL_DIR}/babi.wav", esc_clip(esc_dir, "5-103416-A-2"))
    save(f"{ANIMAL_DIR}/katak.wav", frog_two_croaks(esc_dir))


# ------------------------------------------------------------------ hewan sintesis
def duck():
    """Kwek kwek: sumber glotal + formant sengau."""
    def quack(dur, f0):
        n = int(dur * SR)
        t = np.linspace(0, 1, n)
        f = f0 * (1.15 - 0.35 * t) * (1 + 0.03 * np.sin(2 * np.pi * 38 * t * dur))
        src = saw(f) + 0.15 * rng.standard_normal(n)
        y = formants(src, [520, 1250, 2300, 3300], [260, 420, 600, 800], [1.0, 0.9, 0.6, 0.3])
        y = np.tanh(2.2 * y)
        # envelope: serangan cepat, buntut pendek
        e = np.minimum(1, t * 18) * np.exp(-3.2 * t)
        return y * e
    a = quack(0.22, 380)
    b = quack(0.2, 350)
    gap = np.zeros(int(0.11 * SR))
    return fade(np.concatenate([a, gap, b]), 0.003, 0.03)


def lion():
    """Raungan singa: pulsa frekuensi rendah + geraman, naik lalu turun."""
    dur = 2.6
    n = int(dur * SR)
    t = np.linspace(0, 1, n)
    f0 = 75 + 55 * np.sin(np.pi * np.clip(t * 1.25, 0, 1)) ** 1.5 - 25 * t   # nada naik lalu turun
    f0 *= 1 + 0.02 * np.sin(2 * np.pi * 6 * t * dur)
    pulse = 0.55 + 0.45 * np.sin(2 * np.pi * np.cumsum(28 - 10 * t) / SR) ** 2   # getaran geraman
    src = saw(f0) * pulse
    src += 0.5 * hp(rng.standard_normal(n), 120) * pulse
    y = formants(src, [260, 620, 1250, 2400], [180, 320, 500, 900], [1.0, 1.1, 0.6, 0.25])
    y = np.tanh(2.5 * y)
    e = np.minimum(1, t * 7) * np.where(t < 0.55, 1.0, np.exp(-3.4 * (t - 0.55)))
    e *= 0.85 + 0.15 * np.sin(2 * np.pi * 3 * t * dur)
    y = lp(y * e, 5000)
    return fade(y, 0.03, 0.25)


def elephant():
    """Terompet gajah: nada tinggi naik-turun, kasar, dengan getaran."""
    dur = 2.0
    n = int(dur * SR)
    t = np.linspace(0, 1, n)
    base = 430 + 330 * np.sin(np.pi * np.clip(t * 1.1, 0, 1)) ** 0.8 - 90 * t
    f = base * (1 + 0.025 * np.sin(2 * np.pi * 9 * t * dur) + 0.012 * rng.standard_normal(n).cumsum() / np.sqrt(n) * 8)
    src = saw(f) + 0.35 * saw(f * 2.01)
    src += 0.25 * rng.standard_normal(n)
    y = formants(src, [700, 1500, 2800, 4200], [300, 500, 800, 1200], [1.0, 1.0, 0.7, 0.35])
    y = np.tanh(2.8 * y)
    e = np.minimum(1, t * 9) * np.where(t < 0.62, 1.0, np.exp(-5 * (t - 0.62)))
    e *= 0.8 + 0.2 * np.sin(2 * np.pi * 14 * t * dur)
    return fade(y * e, 0.02, 0.2)


def rabbit():
    """Kelinci hampir tidak bersuara - dibuat cicitan lembut 'ciit-ciit'."""
    def squeak(dur, f0):
        n = int(dur * SR)
        t = np.linspace(0, 1, n)
        f = f0 * (1 + 0.45 * t - 0.5 * t ** 2) * (1 + 0.02 * np.sin(2 * np.pi * 22 * t * dur))
        y = np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.35 * np.sin(2 * np.pi * np.cumsum(2 * f) / SR)
        y += 0.03 * rng.standard_normal(n)
        return y * np.sin(np.pi * t) ** 0.7
    parts = [squeak(0.16, 1500), np.zeros(int(0.07 * SR)), squeak(0.2, 1700)]
    return fade(np.concatenate(parts), 0.005, 0.04)


def make_synth():
    for name, fn in [("bebek", duck), ("singa", lion), ("gajah", elephant), ("kelinci", rabbit)]:
        save(f"{ANIMAL_DIR}/{name}.wav", fn(), peak=0.8)


# ------------------------------------------------------------------ narasi (TTS)
WORDS = {
    # kata benda (nama file = nama kata huruf kecil, sesuai Quiz.gd)
    "kucing": "Kucing", "anjing": "Anjing", "sapi": "Sapi", "singa": "Singa", "kelinci": "Kelinci",
    "gajah": "Gajah", "babi": "Babi", "bebek": "Bebek", "katak": "Katak",
    "apel": "Apel", "bola": "Bola", "ikan": "Ikan",
    "lingkaran": "Lingkaran", "persegi": "Persegi", "segitiga": "Segitiga", "bintang": "Bintang",
    "merah": "Merah", "biru": "Biru", "kuning": "Kuning", "hijau": "Hijau",
    # instruksi
    "mana_yang_bernama": "Mana yang bernama",
    "diawali_huruf_apa": "diawali huruf apa?",
    "pilih_bentuk": "Pilih bentuk",
    "pilih_warna": "Pilih warna",
    "seret_hewan": "Seret hewan ke rumahnya!",
    "seret_gambar": "Seret gambar ke huruf awalnya!",
    "seret_bentuk": "Seret bentuk ke bayangannya!",
    # umpan balik
    "hebat": "Hebat!", "pintar_sekali": "Pintar sekali!", "bagus": "Bagus!", "keren": "Keren!",
    "yeay_benar": "Yeay, benar!",
    "belum_tepat": "Belum tepat, coba lagi ya!",
    "petunjuk": "Lihat yang bergoyang!",
    "semua_benar": "Hebat! Semua benar!",
    "selamat_datang": "Selamat datang di Little Explorers!",
    "semua_dunia": "Kamu adalah Little Explorer hebat!",
    # huruf
    "a_untuk_apel": "A untuk Apel", "b_untuk_bola": "Be untuk Bola", "k_untuk_kucing": "Ka untuk Kucing",
    "i_untuk_ikan": "I untuk Ikan", "s_untuk_sapi": "Es untuk Sapi", "g_untuk_gajah": "Ge untuk Gajah",
}


def tts(text, out_path):
    with tempfile.TemporaryDirectory() as d:
        raw = os.path.join(d, "raw.wav")
        subprocess.run(["espeak-ng", "-v", "mb-id1", "-s", "125", "-p", "60", "-w", raw, text], check=True)
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        # normalisasi, hilangkan hening panjang, nada sedikit lebih tinggi agar ramah anak, 44.1 kHz mono
        subprocess.run([
            "ffmpeg", "-y", "-loglevel", "error", "-i", raw,
            "-af", "silenceremove=start_periods=1:start_threshold=-45dB,areverse,"
                   "silenceremove=start_periods=1:start_threshold=-45dB,areverse,"
                   "aresample=44100,asetrate=49392,aresample=44100,atempo=0.8929,loudnorm=I=-16:TP=-2",
            "-ac", "1", "-ar", str(SR), out_path], check=True)


def make_voice():
    for fname, text in WORDS.items():
        tts(text, f"{VOICE_DIR}/{fname}.wav")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--esc", help="folder audio ESC-50 (untuk kucing/anjing/sapi/babi/katak)")
    ap.add_argument("--espeak-voice", action="store_true",
                    help="timpa narasi dengan suara eSpeak lama (bawaan: tidak)")
    a = ap.parse_args()
    if a.esc:
        make_real(a.esc)
    make_synth()
    if a.espeak_voice:
        make_voice()
    print("selesai")
