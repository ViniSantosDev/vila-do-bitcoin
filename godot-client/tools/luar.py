"""Valsa noturna em ré menor. As caudas passam pelo início do loop."""
from pathlib import Path
import subprocess
import numpy as np

rate = 22050
beat = .75
mix = np.zeros(round(rate * beat * 24))

def play(start, midi, gain, sustain=False):
    t = np.arange(rate * 3) / rate
    angle = 2*np.pi*440*2**((midi-69)/12)*t
    if sustain:
        wave = np.sin(angle + .035*np.sin(30*t))*np.sin(np.pi*t/3)**2
    else:
        wave = (np.sin(angle)+.28*np.sin(angle*2)+.12*np.sin(angle*3.01))
        wave *= np.minimum(t*160, 1)*np.exp(-2.6*t)
    mix[(np.arange(len(t))+round(start*beat*rate)) % len(mix)] += gain*wave

for bar, chord in enumerate([(50,53,57),(46,50,53),(53,57,60),(48,52,55),
                             (43,46,50),(50,53,57),(46,50,53),(45,49,52)]):
    at = bar*3
    play(at, chord[0]-12, .18, True)
    for i in [1,2]:
        play(at+i, chord[i]+12, .115)
    play(at, [74,72,69,67,70,69,65,64][bar], .14)
    if bar % 2 == 0:
        play(at+1.5, chord[2]+17, .07)
mix += .18*np.roll(mix, round(rate*beat/2))
subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(rate),'-ac','1',
                '-i','-','-c:a','libvorbis','-q:a','3',str(Path(__file__).resolve().parents[1]/'audio/luar.ogg')],
               input=mix.astype('<f4').tobytes(), check=True)
