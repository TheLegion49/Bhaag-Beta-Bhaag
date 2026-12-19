"""Regenerate the mono game effects with Python and NumPy."""
from pathlib import Path
import wave
import numpy as np

out = Path(__file__).parent / "sfx"
out.mkdir(exist_ok=True)
rng = np.random.default_rng(427)
rate = 24000
t = np.arange(rate) / rate


def noise(width):
    return np.convolve(rng.normal(size=rate), np.ones(width)/np.sqrt(width), "same")


def sweep(start, end, decay):
    phase = end*t + (start-end)*decay*(1-np.exp(-t/decay))
    return np.sin(2*np.pi*phase)


def hit(freq, decay):
    return np.exp(-t/decay)*(sweep(freq*2.2, freq, .016)+.32*noise(7))


def puff(center, width, grain):
    return noise(grain)*np.exp(-((t-center)/width)**2)


def metal(freq, decay):
    return sum(np.sin(2*np.pi*t*freq*r)*np.exp(-t*r/decay)/r
               for r in (1, 1.57, 2.43, 3.18)) + .42*noise(2)*np.exp(-t/.006)


def delay(x, seconds):
    n = int(rate*seconds)
    return np.concatenate([np.zeros(n), x[:rate-n]])


def save(name, duration, signal, peak=.45):
    x = signal[:int(rate*duration)].copy()
    x *= np.minimum(t[:len(x)]/.001, 1)*np.minimum(t[:len(x)][::-1]/.018, 1)
    x *= peak/np.max(np.abs(x))
    assert np.isfinite(x).all() and x[0] == x[-1] == 0
    with wave.open(str(out/(name+".wav")), "wb") as f:
        f.setparams((1, 2, rate, 0, "NONE", ""))
        f.writeframes((x*32767).astype("<i2").tobytes())


save("click", .085, hit(410,.013)+.3*metal(1650,.01), .28)
save("pocket", .18, metal(1480,.042)+.38*delay(metal(1958,.029),.012), .24)
save("lane", .14, puff(.049,.039,15)+.2*puff(.074,.03,3), .21)
save("jump", .31, hit(117,.04)+puff(.101,.07,11)+.42*sweep(170,870,.14)*np.exp(-t/.10))
save("land", .15, hit(104,.036)+.38*delay(hit(165,.017),.026), .26)
save("swish", .42, puff(.09,.09,12)+.32*puff(.18,.115,3)+.34*hit(145,.05))
save("bump", .34, hit(81,.105)+.5*delay(hit(194,.037),.048)+.19*puff(.06,.04,2))
save("shield", .4, metal(885,.119)+.7*delay(metal(1278,.049),.033))
save("power", .32, puff(.08,.068,16)+.61*sweep(175,1320,.14)*np.exp(-t/.13))
save("fury", .58, hit(68,.13)+puff(.15,.126,21)+.35*puff(.30,.117,6))
save("kite", .62, puff(.20,.15,16)+.53*puff(.39,.094,5))
engine = sweep(46,145,.32)
save("auto", .75, np.tanh(3*engine)+.5*noise(13)*engine+.25*noise(4), .32)
phase = 2*np.pi*386*t+.14*np.sin(52*t)
save("horn", .38, np.tanh(1.9*np.sin(phase))+.32*np.sin(phase*2.03), .23)
save("smash", .41, hit(103,.059)+sum(delay(hit(rng.uniform(227,640),.022),rng.uniform(.002,.23))*.6 for _ in range(10)))
save("splash", .36, puff(.065,.044,7)+sum(delay(sweep(f,f*1.65,.022)*np.exp(-t/.021),rng.uniform(.04,.26))*.45 for f in rng.uniform(410,1650,15)))
save("secret", .39, sum(delay(metal(f,.066),rng.uniform(0,.078)) for f in rng.uniform(1030,2050,7)), .32)
save("caught", .49, hit(124,.084)+.6*sweep(423,72,.133)*np.exp(-t/.25)+.25*puff(.2,.085,11))
save("win", .84, hit(123,.09)+puff(.06,.026,2)+sum(delay(noise(3)*np.exp(-t/.014),rng.uniform(.05,.75))*.49 for _ in range(68)))
