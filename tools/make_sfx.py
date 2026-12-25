import os
import random
import struct
import wave

from sfx_music import MUSIC_RATE, build_music
from sfx_sounds import (
    SFX_RATE,
    build_boss,
    build_buy,
    build_death,
    build_egg,
    build_heal,
    build_hit,
    build_hurt,
    build_lose,
    build_merge,
    build_sell,
    build_surge,
    build_tap,
    build_whoosh,
    build_win,
)
from sfx_synth import apply_fades, normalize, write_wav

SOUNDS = (
    ("tap", 0.06, SFX_RATE, 0.8, build_tap),
    ("buy", 0.25, SFX_RATE, 0.8, build_buy),
    ("sell", 0.25, SFX_RATE, 0.8, build_sell),
    ("merge", 0.45, SFX_RATE, 0.8, build_merge),
    ("hit", 0.12, SFX_RATE, 0.8, build_hit),
    ("hurt", 0.18, SFX_RATE, 0.8, build_hurt),
    ("death", 0.45, SFX_RATE, 0.8, build_death),
    ("heal", 0.5, SFX_RATE, 0.8, build_heal),
    ("surge", 0.9, SFX_RATE, 0.8, build_surge),
    ("win", 1.2, SFX_RATE, 0.8, build_win),
    ("lose", 1.0, SFX_RATE, 0.8, build_lose),
    ("egg", 0.3, SFX_RATE, 0.8, build_egg),
    ("whoosh", 0.15, SFX_RATE, 0.8, build_whoosh),
    ("boss", 0.9, SFX_RATE, 0.8, build_boss),
    ("music_theme", 24.0, MUSIC_RATE, 0.5, build_music),
)


def sfx_dir():
    tools_dir = os.path.dirname(os.path.abspath(__file__))
    return os.path.join(os.path.dirname(tools_dir), "sfx")


def generate(out_dir):
    random.seed(1729)
    for name, max_dur, rate, peak, builder in SOUNDS:
        actual_rate, samples = builder()
        assert actual_rate == rate, name
        assert len(samples) <= sample_limit(max_dur, rate), name
        apply_fades(samples, rate)
        normalize(samples, peak)
        write_wav(os.path.join(out_dir, name + ".wav"), rate, samples)


def sample_limit(max_dur, rate):
    return int(round(max_dur * rate))


def read_wav(path):
    with open(path, "rb") as handle:
        header = handle.read(12)
    assert header[:4] == b"RIFF" and header[8:12] == b"WAVE", path
    with wave.open(path, "rb") as reader:
        assert reader.getnchannels() == 1, path
        assert reader.getsampwidth() == 2, path
        rate = reader.getframerate()
        frames = reader.getnframes()
        raw = reader.readframes(frames)
    values = struct.unpack("<%dh" % (len(raw) // 2), raw)
    return rate, frames, values


def verify(out_dir):
    print("%-12s %6s %7s %10s %6s" % ("name", "rate", "dur", "bytes", "peak"))
    for name, max_dur, rate, peak_target, builder in SOUNDS:
        path = os.path.join(out_dir, name + ".wav")
        assert os.path.isfile(path), path
        actual_rate, frames, values = read_wav(path)
        assert actual_rate == rate, (name, actual_rate)
        peak = max(abs(v) for v in values) / 32767.0
        duration = frames / float(rate)
        size = os.path.getsize(path)
        print("%-12s %6d %7.3f %10d %6.3f" % (name, rate, duration, size, peak))
        assert duration <= max_dur + 0.001, (name, duration)
        assert 0.3 <= peak <= 0.95, (name, peak)
        assert abs(peak - peak_target) < 0.01, (name, peak)
        if name == "music_theme":
            first = abs(values[0]) / 32767.0
            last = abs(values[-1]) / 32767.0
            assert first < 0.02 and last < 0.02, (first, last)
            assert size < 1.5 * 1024 * 1024, size
        else:
            assert size < 150 * 1024, size
    print("verified %d files" % len(SOUNDS))


def main():
    out_dir = sfx_dir()
    os.makedirs(out_dir, exist_ok=True)
    generate(out_dir)
    verify(out_dir)


if __name__ == "__main__":
    main()
