import math
import random
import struct
import wave


def sample_count(dur, rate):
    return int(round(dur * rate))


def osc(freq_fn, n, rate, partials=((1.0, 1.0),)):
    out = []
    ph = 0.0
    step_base = 2.0 * math.pi / rate
    for i in range(n):
        s = 0.0
        for mult, amp in partials:
            s += amp * math.sin(mult * ph)
        out.append(s)
        ph += step_base * freq_fn(i / rate)
    return out


def noise(n):
    return [random.uniform(-1.0, 1.0) for _ in range(n)]


def env_perc(n, rate, attack, tau):
    out = []
    for i in range(n):
        t = i / rate
        if t < attack:
            out.append(t / attack)
        else:
            out.append(math.exp((attack - t) / tau))
    return out


def env_note(n, rate, attack, tau, release):
    out = []
    dur = n / rate
    for i in range(n):
        t = i / rate
        a = t / attack if t < attack else 1.0
        d = math.exp((attack - t) / tau) if t > attack else 1.0
        r = 1.0
        if t > dur - release:
            r = 0.5 - 0.5 * math.cos(math.pi * (dur - t) / release)
        out.append(a * d * r)
    return out


def env_arc(n, rate, attack):
    out = []
    dur = n / rate
    for i in range(n):
        t = i / rate
        a = t / attack if t < attack else 1.0
        out.append(a * (0.5 + 0.5 * math.cos(math.pi * t / dur)))
    return out


def shaped(sig, env, gain=1.0):
    return [gain * s * e for s, e in zip(sig, env)]


def tone_note(freq, dur, rate, partials, attack, tau, release):
    n = sample_count(dur, rate)
    sig = osc(lambda t: freq, n, rate, partials)
    env = env_note(n, rate, attack, tau, release)
    return shaped(sig, env)


def lowpass(samples, coeff):
    out = []
    y = 0.0
    for s in samples:
        y += coeff * (s - y)
        out.append(y)
    return out


def render(events, n):
    buf = [0.0] * n
    for start, samples in events:
        for i, s in enumerate(samples):
            j = start + i
            if j < n:
                buf[j] += s
    return buf


def apply_fades(samples, rate, fade_in=0.003, fade_out=0.010):
    n = len(samples)
    a = min(int(rate * fade_in), n // 2)
    b = min(int(rate * fade_out), n // 2)
    for i in range(a):
        samples[i] *= i / a
    for j in range(b):
        samples[n - 1 - j] *= j / b
    return samples


def normalize(samples, peak):
    top = 0.0
    for s in samples:
        v = abs(s)
        if v > top:
            top = v
    if top <= 0.0:
        return samples
    g = peak / top
    for i in range(len(samples)):
        samples[i] *= g
    return samples


def write_wav(path, rate, samples):
    chunks = []
    step = 8192
    for i in range(0, len(samples), step):
        vals = []
        for s in samples[i:i + step]:
            v = int(round(s * 32767.0))
            if v > 32767:
                v = 32767
            elif v < -32768:
                v = -32768
            vals.append(v)
        chunks.append(struct.pack("<%dh" % len(vals), *vals))
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(b"".join(chunks))
