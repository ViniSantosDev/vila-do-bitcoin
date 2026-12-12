"""Composição e síntese originais. Requer Python, numpy e FFmpeg."""
from pathlib import Path
import math, subprocess
import numpy as np

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "audio"
OUT.mkdir(exist_ok=True)
SCORES = {
    "vila": (92, [48, 53, 55, 48, 57, 53, 55, 48], [0, 4, 7, 12, 7, 4, 2, 4]),
    "casa": (76, [48, 57, 53, 55, 48, 57, 53, 48], [7, 4, 0, 4, 7, 9, 7, 4]),
    "gruta": (70, [45, 41, 45, 43, 45, 48, 41, 40], [0, 3, 7, 12, 10, 7, 3, 0]),
    "porto": (104, [50, 55, 57, 50, 59, 55, 57, 50], [0, 4, 7, 9, 12, 9, 7, 4]),
    "serra": (80, [53, 58, 60, 53, 62, 58, 60, 53], [12, 7, 4, 0, 4, 7, 9, 7]),
    "correio": (128, [48, 53, 57, 55, 48, 53, 55, 48], [0, 7, 12, 7, 4, 7, 9, 11])
}
rng = np.random.default_rng(3407)

def encode(data, filename):
    peak = np.max(np.abs(data))
    data = data * min(1, .84 / max(peak, .001))
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "f32le", "-ar", str(RATE),
                    "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "4", str(OUT / filename)],
                   input=data.astype("<f4").tobytes(), check=True)

for name, (tempo, roots, phrase) in SCORES.items():
    beat = 60 / tempo
    length = beat * 64  # Dezesseis compassos.
    sound = np.zeros((round(length * RATE), 2))
    def note(at, midi, duration, amp, voice="harp", pan=0):
        t = np.arange(round(duration * RATE)) / RATE
        hz = 440 * 2 ** ((midi-69)/12)
        if voice == "flute":
            wave = np.sin(2*np.pi*hz*t+.008*np.sin(2*np.pi*5*t)) + .13*np.sin(4*np.pi*hz*t)
            env = np.minimum(t/.09, 1)*np.minimum((duration-t)/.22, 1)
        elif voice == "pad":
            wave = np.sin(2*np.pi*hz*t)+.23*np.sin(4*np.pi*hz*t)+.08*np.sin(6*np.pi*hz*t)
            env = np.minimum(t/.35, 1)*np.minimum((duration-t)/.7, 1)*.6
        else:
            wave = np.sin(2*np.pi*hz*t)+.28*np.sin(4*np.pi*hz*t)+.1*np.sin(6*np.pi*hz*t)
            env = np.minimum(t/.009, 1)*np.exp(-t/(duration*.24))*np.minimum((duration-t)/.04,1)
        mono = wave*env*amp
        stereo = np.column_stack((mono*math.sqrt((1-pan)/2),mono*math.sqrt((1+pan)/2)))
        start = round(at*RATE)
        index = (start + np.arange(len(t))) % len(sound)
        sound[index] += stereo
    minor = name == "gruta"
    for bar in range(16):
        root = roots[bar%8]
        chord = [root, root+(3 if minor else 4), root+7]
        for interval in chord:
            note(bar*4*beat, interval, 4.5*beat, .05, "pad", -.15)
        for tick in range(8):
            note((bar*4+tick*.5)*beat, chord[[0,1,2,1,0,2,1,2][tick]]+12,
                 .8*beat, .1 if name != "gruta" else .06, pan=(-.4 if tick%2 else .4))
        if bar%4 != 3 or name=="correio":
            for tick in range(4):
                offset=phrase[(bar*3+tick)%8]
                if minor and offset==4: offset=3
                note((bar*4+tick)*beat, root+24+offset, .86*beat,
                     .075 if name not in ("casa","gruta") else .035, "flute", .18)
        note(bar*4*beat, root-12, 1.5*beat, .11)
        if name in ("porto", "correio"):
            for tick in [0,1,2,3]:
                note((bar*4+tick)*beat, root-12 if tick%2==0 else root-5, .25*beat,.085)
    # Retardo circular curto mantém continuidade entre fim e começo.
    sound += np.roll(sound, round(.19*RATE), axis=0)*.16
    encode(sound, name+".ogg")

# Ambientes determinísticos com emendas suavizadas.
for name in ["vento", "rio", "aves", "lareira"]:
    duration=12
    t=np.arange(RATE*duration)/RATE
    noise=rng.normal(0,1,len(t))
    smooth=np.convolve(noise,np.ones(64)/64,"same")
    if name=="rio":
        mono=.1*smooth + .013*noise*(.8+.2*np.sin(2*np.pi*t/3))
    elif name=="vento":
        mono=.22*np.convolve(noise,np.ones(240)/240,"same")*(.6+.4*np.sin(2*np.pi*t/12)**2)
    elif name=="lareira":
        mono=.06*smooth
        for at in rng.integers(0,len(t)-900,70):
            mono[at:at+900] += rng.normal(0,.025,900)*np.exp(-np.arange(900)/85)
    else:
        mono=np.zeros_like(t)
        for at in [1.2,2,5.4,6.1,9.7]:
            n=round(.23*RATE); u=np.arange(n)/RATE
            signal=.04*np.sin(2*np.pi*(1700*u+1700*u*u))*np.sin(np.pi*u/.23)**2
            mono[round(at*RATE):round(at*RATE)+n]+=signal
    # Crossfade circular.
    n=1024
    blend=np.linspace(0,1,n)
    mono[:n]=mono[:n]*blend+mono[-n:]*(1-blend)
    mono[-n:]=mono[:n]
    stereo=np.column_stack((mono,np.roll(mono,71)))
    encode(stereo,name+".ogg")
print("Seis composições e quatro ambientes sintetizados.")
