// Motor, korna, lastik ve çarpma sesi: tarayıcıda üretilir.
export class Sound {
  constructor() { this.on = true; }
  start() {
    if (this.ctx) { this.ctx.resume(); return; }
    const C = window.AudioContext || window.webkitAudioContext; if (!C) return;
    const x = this.ctx = new C(), out = this.out = x.createGain(); out.gain.value = this.on ? 1 : 0; out.connect(x.destination);
    const f = this.f = x.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = 300;
    this.eng = x.createGain(); this.eng.gain.value = 0; f.connect(this.eng).connect(out);
    this.osc = [['sawtooth', 1, .5], ['square', .5, .35], ['sawtooth', 1.51, .15]].map(([t, k, v]) => { const o = x.createOscillator(), g = x.createGain(); o.type = t; g.gain.value = v; o.connect(g).connect(f); o.start(); return { o, k }; });
    const b = x.createBuffer(1, x.sampleRate, x.sampleRate), d = b.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
    this.noise = b;
    const s = x.createBufferSource(); s.buffer = b; s.loop = true; const bp = x.createBiquadFilter(); bp.type = 'bandpass'; bp.frequency.value = 1150; bp.Q.value = 5;
    this.tyre = x.createGain(); this.tyre.gain.value = 0; s.connect(bp).connect(this.tyre).connect(out); s.start();
    this.hornG = x.createGain(); this.hornG.gain.value = 0; this.hornG.connect(out);
    for (const h of [392, 494]) { const o = x.createOscillator(); o.type = 'square'; o.frequency.value = h; o.connect(this.hornG); o.start(); }
  }
  toggle() { this.on = !this.on; if (this.ctx) this.out.gain.value = this.on ? 1 : 0; return this.on; }
  idle() { if (this.ctx) { this.eng.gain.value = 0; this.tyre.gain.value = 0; this.hornG.gain.value = 0; } }
  update(car, inp) {
    if (!this.ctx) return;
    const v = Math.abs(car.speed), gears = [0, 6, 12, 19, 28, 60]; let g = 1; while (v > gears[g]) g++;
    const rpm = 46 + 66 * (v - gears[g - 1]) / (gears[g] - gears[g - 1]) + (g > 1 ? 14 : 0), t = this.ctx.currentTime;
    this.osc.forEach(o => o.o.frequency.setTargetAtTime(rpm * o.k, t, .06));
    this.f.frequency.setTargetAtTime(inp.gas ? 720 : 330, t, .1);
    this.eng.gain.setTargetAtTime(inp.gas ? .11 : .055, t, .1);
    this.tyre.gain.setTargetAtTime(car.slip > 2 ? Math.min(.2, car.slip * .025) : 0, t, .05);
    this.hornG.gain.setTargetAtTime(inp.horn ? .05 : 0, t, .01);
    if (car.hit > 1.5) this.crash(car.hit);
  }
  crash(v) {
    const t = this.ctx.currentTime; if (t - (this.last || 0) < .25) return; this.last = t;
    const s = this.ctx.createBufferSource(), g = this.ctx.createGain(), f = this.ctx.createBiquadFilter(); s.buffer = this.noise; f.type = 'lowpass'; f.frequency.value = 900;
    g.gain.setValueAtTime(Math.min(.6, v * .06), t); g.gain.exponentialRampToValueAtTime(.001, t + .3); s.connect(f).connect(g).connect(this.out); s.start(); s.stop(t + .32);
  }
}
