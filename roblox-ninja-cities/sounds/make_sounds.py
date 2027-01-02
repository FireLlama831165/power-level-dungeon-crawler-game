"""Makes every sound in this folder from scratch. Needs: pip install numpy soundfile"""
import os
import numpy as np
import soundfile as sf

RATE = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
rng = np.random.default_rng(4)


def t(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def hz(midi):
    return 440 * 2 ** ((midi - 69) / 12)


def smooth(x, n):
    return np.convolve(x, np.ones(n) / n, "same")


def koto(midi, seconds=2.2, bright=0.6):
    """A plucked string (Karplus-Strong)."""
    exact = RATE / hz(midi)
    period = int(np.ceil(exact))
    speed = (period + 0.5) / exact  # a string is a whole number of samples (plus half for the averaging), so replay it in tune
    first = smooth(rng.uniform(-1, 1, period), max(1, int(6 * (1 - bright)) + 1))
    first -= first.mean()
    rows = [first]
    for _ in range(int(seconds * RATE * speed / period) + 2):
        last = rows[-1]
        rows.append(0.996 * (0.5 * last + 0.5 * np.roll(last, 1)))
    raw = np.concatenate(rows)
    out = np.interp(np.arange(int(seconds * RATE)) * speed, np.arange(len(raw)), raw)
    out *= np.minimum(1, (len(out) - np.arange(len(out))) / (0.1 * RATE))
    return out / np.abs(out).max()


def flute(midi, seconds):
    x = t(seconds)
    vibrato = 0.006 * np.sin(2 * np.pi * 5 * x) * np.minimum(1, x / 0.5)
    phase = 2 * np.pi * np.cumsum(hz(midi) * (1 + vibrato)) / RATE
    breath = smooth(rng.normal(0, 1, len(x)), 12) * 0.12
    tone = np.sin(phase) + 0.25 * np.sin(2 * phase) + 0.08 * np.sin(3 * phase) + breath
    return tone * np.minimum(1, x / 0.12) * np.minimum(1, (seconds - x) / 0.25) * 0.7


def taiko(pitch=70, seconds=0.9, snap=0.5):
    x = t(seconds)
    phase = 2 * np.pi * np.cumsum(pitch * (1 + 1.3 * np.exp(-x * 38))) / RATE
    hit = smooth(rng.normal(0, 1, len(x)), 5) * np.exp(-x * 70) * snap
    return np.sin(phase) * np.exp(-x * 5.5) + hit


def bell(freq, seconds, decay=3.0, partials=((1, 1), (2.0, 0.5), (2.76, 0.4), (5.4, 0.2))):
    x = t(seconds)
    return sum(a * np.sin(2 * np.pi * freq * p * x) * np.exp(-x * decay * (0.6 + 0.4 * p)) for p, a in partials)


def whoosh(seconds, low, high):
    """Noise swept through a moving band."""
    n = int(seconds * RATE)
    sweep = low * (high / low) ** np.linspace(0, 1, n)
    phase = 2 * np.pi * np.cumsum(sweep) / RATE
    noise = smooth(rng.normal(0, 1, n), 40) * 5
    return noise * np.sin(phase) * np.sin(np.pi * np.linspace(0, 1, n)) ** 2


class Mix:
    def __init__(self, seconds, loop=False):
        self.data = np.zeros((int(round(seconds * RATE)), 2))
        self.loop = loop

    def add(self, sound, at, volume=1.0, pan=0.0):
        sound = np.stack([sound * (1 - pan) / 2, sound * (1 + pan) / 2], 1) * volume * 2
        start = int(at * RATE)
        if self.loop:  # tails wrap to the beginning, so the loop has no seam
            where = (start + np.arange(len(sound))) % len(self.data)
            np.add.at(self.data, where, sound)
        else:
            sound = sound[: len(self.data) - start]
            self.data[start : start + len(sound)] += sound

    def echo(self, delay, amount):
        shift = int(delay * RATE)
        source = self.data.copy()
        for i in range(1, 4):
            copy = np.roll(source, shift * i, 0)
            if not self.loop:
                copy[: shift * i] = 0
            self.data += copy[:, ::-1] * amount**i

    def save(self, name, peak):
        data = np.tanh(self.data / np.abs(self.data).max() * 1.3)
        data *= peak / np.abs(data).max()
        if not self.loop:
            n = int(0.03 * RATE)
            data[-n:] *= np.linspace(1, 0, n)[:, None]
        with sf.SoundFile(os.path.join(HERE, name + ".ogg"), "w", RATE, 2, format="OGG", subtype="VORBIS") as f:
            for i in range(0, len(data), 8192):  # one huge write can crash the encoder
                f.write(data[i : i + 8192])


# D hirajoshi: D E F A Bb
SCALE = [50, 52, 53, 57, 58]


def note(degree):
    return SCALE[degree % 5] + 12 * (degree // 5)


def calm():
    beat = 60 / 84
    bars = 24
    m = Mix(bars * 4 * beat, loop=True)
    phrases = [
        [(0, 10), (1, 9), (1.5, 8), (2, 7), (3, 5)],
        [(0, 7), (1, 8), (2, 10), (3, 9), (3.5, 8)],
        [(0, 12), (0.5, 11), (1, 10), (2, 8), (3, 7)],
        [(0, 5), (1.5, 7), (2, 8), (3, 7)],
    ]
    roots = [0, 3, 2, 0, 4, 3, 1, 0]
    for bar in range(bars):
        at = bar * 4 * beat
        root = roots[bar % 8]
        for i, step in enumerate([0, 2, 4, 2]):
            m.add(koto(note(root + step), 2.6, 0.3), at + i * beat, 0.42, -0.35)
        if bar % 6 != 5:
            for when, degree in phrases[(bar + bar // 8) % 4]:
                m.add(koto(note(degree)), at + when * beat + rng.uniform(0, 0.012), 0.62, 0.25)
        if bar >= 8 and bar % 4 == 0:
            for when, length, degree in [(0, 3, 10), (3, 1, 11), (4, 2, 12), (6, 4, 10), (10, 5, 8)]:
                m.add(flute(note(degree), length * beat), at + when * beat, 0.2)
        if bar % 2 == 0:
            m.add(taiko(62, 1.0, 0.15), at, 0.5)
    m.echo(beat * 0.75, 0.3)
    m.save("music_calm", 0.7)


def battle():
    beat = 60 / 138
    bars = 32
    m = Mix(bars * 4 * beat, loop=True)
    riff = [0, 0, 5, 0, 3, 0, 4, 2]
    tune = [[10, None, 12, 11, 10, None, 8, 7], [8, None, 10, None, 9, 8, 7, 5], [12, 12, 13, 12, 10, None, 11, 10], [7, 8, 10, 8, 7, None, 5, None]]
    for bar in range(bars):
        at = bar * 4 * beat
        shift = [0, 0, 3, 1][bar // 2 % 4]
        for when, volume in [(0, 1), (0.75, 0.55), (1.5, 0.8), (2, 1), (3, 0.7), (3.5, 0.7)]:
            m.add(taiko(66), at + when * beat, volume * 0.85)
        for when in np.arange(0, 4, 0.5):
            m.add(taiko(190, 0.18, 1.2), at + when * beat, 0.16 if when % 1 else 0.28, 0.4)
        if bar % 8 == 7:
            for i in range(8):
                m.add(taiko(95 + i * 8, 0.4), at + (2 + i / 4) * beat, 0.35 + i * 0.06)
        for i, degree in enumerate(riff):
            m.add(koto(note(degree + shift) - 12, 0.5, 0.8), at + i * beat / 2, 0.5, -0.3)
        if bar >= 4:
            for i, degree in enumerate(tune[bar % 4]):
                if degree is not None:
                    m.add(koto(note(degree), 1.2, 0.9), at + i * beat / 2, 0.55, 0.3)
        if bar >= 16 and bar % 4 == 0:
            for i, degree in enumerate([10, 12, 13, 10]):
                m.add(flute(note(degree), 3.8 * beat), at + i * 4 * beat, 0.24)
    m.echo(beat * 0.5, 0.18)
    m.save("music_battle", 0.75)


def effects():
    m = Mix(0.9)
    for i, degree in enumerate([10, 12, 15]):
        m.add(koto(note(degree), 0.7, 1), i * 0.055, 0.6)
        m.add(bell(hz(note(degree) + 12), 0.6, 6), i * 0.055, 0.25)
    m.save("merge", 0.7)

    m = Mix(1.1)
    for i, degree in enumerate([10, 11, 13, 15, 17]):
        m.add(bell(hz(note(degree) + 12), 0.8, 4), i * 0.06, 0.4)
    m.add(taiko(110, 0.4), 0, 0.5)
    m.save("upgrade", 0.65)

    m = Mix(1.7)
    for at, volume in [(0, 1), (0.28, 0.6), (0.42, 0.6), (0.56, 1)]:
        m.add(taiko(60), at, volume)
    m.save("march", 0.8)

    m = Mix(0.45)
    m.add(whoosh(0.2, 900, 4200), 0, 0.8)
    m.add(bell(2100, 0.35, 9, ((1, 1), (1.47, 0.8), (2.09, 0.6), (2.9, 0.4))), 0.1, 0.35)
    m.save("slash", 0.6)

    m = Mix(0.4)
    m.add(koto(45, 0.15, 1), 0, 0.5)
    m.add(whoosh(0.34, 3600, 1100), 0.02, 0.9)
    m.save("arrow", 0.5)

    m = Mix(2.2)
    for i, (at, degree) in enumerate([(0, 5), (0.16, 7), (0.32, 8), (0.5, 10)]):
        m.add(koto(note(degree), 1.6, 1), at, 0.6)
        m.add(taiko(75), at, 0.5 + 0.15 * i)
    m.add(flute(note(10), 1.4), 0.5, 0.35)
    m.save("capture", 0.75)

    m = Mix(1.6)
    for at, degree in [(0, 8), (0.22, 6), (0.44, 5)]:
        m.add(koto(note(degree) - 12, 1.2, 0.5), at, 0.7)
    m.add(taiko(48, 1.1), 0.44, 0.9)
    m.save("lost", 0.75)

    m = Mix(4.5)
    gong = ((1, 1), (1.52, 0.7), (2.14, 0.6), (2.67, 0.45), (3.46, 0.3))
    m.add(bell(98, 4.4, 0.9, gong), 0, 0.9)
    m.add(taiko(52, 1.2), 0, 1)
    for at, degree in [(0.5, 10), (0.75, 12), (1.0, 13), (1.25, 15)]:
        m.add(koto(note(degree), 2, 1), at, 0.5)
    m.add(flute(note(15), 2.2), 1.25, 0.3)
    m.save("king", 0.8)


calm()
battle()
effects()
