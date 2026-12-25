from sfx_synth import env_note, osc, render, sample_count, shaped, tone_note

MUSIC_RATE = 22050

CHORDS = (
    (65.41, (261.63, 329.63, 392.00, 523.25)),
    (55.00, (220.00, 261.63, 329.63, 440.00)),
    (87.31, (174.61, 220.00, 261.63, 349.23)),
    (98.00, (196.00, 246.94, 293.66, 392.00)),
)
PATTERN = (0, 1, 2, 3, 2, 1, 0, 1, 2)
LOOP_DUR = 24.0
CHORD_DUR = 6.0
NOTE_STEP = 0.6


def build_music():
    rate = MUSIC_RATE
    n = sample_count(LOOP_DUR, rate)
    voice = ((1.0, 1.0), (2.0, 0.22))
    events = []
    for index, (root, tones) in enumerate(CHORDS):
        base = sample_count(index * CHORD_DUR, rate)
        n_root = sample_count(5.7, rate)
        root_sig = osc(lambda t, f=root: f, n_root, rate, ((1.0, 1.0), (2.0, 0.15)))
        root_env = env_note(n_root, rate, 0.7, 2.5, 0.8)
        events.append((base, shaped(root_sig, root_env, 0.42)))
        for k, tone_index in enumerate(PATTERN):
            note = tone_note(tones[tone_index], 0.95, rate, voice, 0.12, 0.32, 0.22)
            events.append((base + sample_count(k * NOTE_STEP, rate), [0.30 * s for s in note]))
    return rate, render(events, n)
