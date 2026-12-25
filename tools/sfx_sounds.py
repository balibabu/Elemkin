import math

from sfx_synth import (
    env_arc,
    env_note,
    env_perc,
    lowpass,
    noise,
    osc,
    render,
    sample_count,
    shaped,
    tone_note,
)

SFX_RATE = 44100


def build_tap():
    rate = SFX_RATE
    n = sample_count(0.06, rate)
    sig = osc(lambda t: 1200.0, n, rate)
    env = env_perc(n, rate, 0.002, 0.010)
    return rate, shaped(sig, env)


def build_two_notes(first, second):
    rate = SFX_RATE
    n = sample_count(0.25, rate)
    bell = ((1.0, 1.0), (2.0, 0.45), (3.0, 0.18))
    events = []
    for start, freq in ((0.0, first), (0.11, second)):
        note = tone_note(freq, 0.13, rate, bell, 0.004, 0.07, 0.03)
        events.append((sample_count(start, rate), note))
    return rate, render(events, n)


def build_buy():
    return build_two_notes(880.0, 1320.0)


def build_sell():
    return build_two_notes(1320.0, 880.0)


def build_merge():
    rate = SFX_RATE
    n = sample_count(0.45, rate)

    def rising(t):
        return 400.0 * (4.0 ** min(t / 0.30, 1.0))

    n_sweep = sample_count(0.36, rate)
    sig = osc(rising, n_sweep, rate, ((1.0, 1.0), (2.0, 0.15)))
    env = env_note(n_sweep, rate, 0.005, 0.12, 0.06)
    events = [(0, shaped(sig, env))]
    sparkle = ((1.0, 1.0),)
    for start, freq in ((0.30, 2000.0), (0.35, 2500.0), (0.40, 3000.0)):
        note = tone_note(freq, 0.05, rate, sparkle, 0.003, 0.015, 0.01)
        events.append((sample_count(start, rate), note))
    return rate, render(events, n)


def build_hit():
    rate = SFX_RATE
    n = sample_count(0.12, rate)
    burst = shaped(noise(n), env_perc(n, rate, 0.001, 0.025), 0.7)
    thump = shaped(osc(lambda t: 150.0, n, rate), env_perc(n, rate, 0.002, 0.05), 0.9)
    return rate, [a + b for a, b in zip(burst, thump)]


def build_hurt():
    rate = SFX_RATE
    n = sample_count(0.18, rate)

    def falling(t):
        return 500.0 - 150.0 * (t / 0.18)

    sig = osc(falling, n, rate, ((1.0, 1.0), (3.0, 0.30), (5.0, 0.12)))
    env = env_perc(n, rate, 0.004, 0.07)
    return rate, shaped(sig, env)


def build_death():
    rate = SFX_RATE
    n = sample_count(0.45, rate)

    def falling(t):
        return 600.0 * (0.25 ** (t / 0.45))

    sig = osc(falling, n, rate, ((1.0, 1.0), (2.0, 0.20)))
    env = env_arc(n, rate, 0.01)
    return rate, shaped(sig, env)


def build_heal():
    rate = SFX_RATE
    n = sample_count(0.5, rate)
    soft = ((1.0, 1.0), (2.0, 0.20))
    events = []
    for start, freq in ((0.0, 523.25), (0.12, 659.25), (0.24, 783.99)):
        note = tone_note(freq, 0.25, rate, soft, 0.02, 0.10, 0.06)
        events.append((sample_count(start, rate), note))
    return rate, render(events, n)


def build_surge():
    rate = SFX_RATE
    n = sample_count(0.9, rate)
    raw = noise(n)
    env = []
    cutoffs = []
    for i in range(n):
        t = i / rate
        if t < 0.3:
            env.append((t / 0.3) ** 2)
            cutoffs.append(300.0 + 1700.0 * (t / 0.3))
        else:
            env.append(math.exp(-(t - 0.3) / 0.08))
            cutoffs.append(2000.0)
    swell = []
    y = 0.0
    for s, e, cutoff in zip(raw, env, cutoffs):
        alpha = 1.0 - math.exp(-2.0 * math.pi * cutoff / rate)
        y += alpha * (s - y)
        swell.append(0.8 * y * e)
    events = [(0, swell)]
    voice = ((1.0, 1.0), (2.0, 0.25))
    for start, freq in ((0.25, 523.25), (0.30, 659.25), (0.35, 783.99)):
        note = tone_note(freq, 0.55, rate, voice, 0.03, 0.22, 0.10)
        events.append((sample_count(start, rate), note))
    return rate, render(events, n)


def build_win():
    rate = SFX_RATE
    n = sample_count(1.2, rate)
    bright = ((1.0, 1.0), (2.0, 0.55), (3.0, 0.30), (4.0, 0.15))
    events = []
    notes = ((0.0, 523.25, 0.50), (0.18, 659.25, 0.50), (0.36, 783.99, 0.50), (0.54, 1046.50, 0.64))
    for start, freq, dur in notes:
        note = tone_note(freq, dur, rate, bright, 0.01, 0.22, 0.08)
        events.append((sample_count(start, rate), note))
    return rate, render(events, n)


def build_lose():
    rate = SFX_RATE
    n = sample_count(1.0, rate)
    soft = ((1.0, 1.0), (2.0, 0.15))
    events = []
    for start, freq in ((0.0, 329.63), (0.28, 261.63), (0.56, 220.00)):
        note = tone_note(freq, 0.42, rate, soft, 0.03, 0.25, 0.10)
        events.append((sample_count(start, rate), note))
    return rate, render(events, n)


def build_egg():
    rate = SFX_RATE
    n = sample_count(0.3, rate)
    events = []
    m = sample_count(0.02, rate)
    click = shaped(noise(m), env_perc(m, rate, 0.001, 0.005), 0.8)
    for start in (0.02, 0.10):
        events.append((sample_count(start, rate), click))
    n_chirp = sample_count(0.12, rate)
    chirp = osc(lambda t: 900.0 + 7500.0 * t, n_chirp, rate)
    events.append((sample_count(0.16, rate), shaped(chirp, env_perc(n_chirp, rate, 0.005, 0.05), 0.7)))
    return rate, render(events, n)


def build_whoosh():
    rate = SFX_RATE
    n = sample_count(0.15, rate)
    carrier = osc(lambda t: 300.0 + 6000.0 * t, n, rate)
    env = []
    for i in range(n):
        t = i / rate
        a = t / 0.012 if t < 0.012 else 1.0
        env.append(a * (0.5 + 0.5 * math.cos(math.pi * t / 0.15)))
    return rate, [0.9 * s * c * e for s, c, e in zip(noise(n), carrier, env)]


def build_boss():
    rate = SFX_RATE
    n = sample_count(0.9, rate)
    n_rumble = sample_count(0.6, rate)
    rumble = osc(lambda t: 60.0, n_rumble, rate, ((1.0, 1.0), (2.0, 0.30), (3.0, 0.10)))
    events = [(0, shaped(rumble, env_note(n_rumble, rate, 0.08, 0.55, 0.12), 0.9))]
    n_drum = sample_count(0.30, rate)
    drum = osc(lambda t: 150.0 * (0.30 ** (t / 0.28)), n_drum, rate)
    thud = shaped(lowpass(noise(n_drum), 0.15), env_perc(n_drum, rate, 0.001, 0.02), 0.35)
    hit = [a + b for a, b in zip(shaped(drum, env_perc(n_drum, rate, 0.002, 0.10)), thud)]
    events.append((sample_count(0.6, rate), hit))
    return rate, render(events, n)
