// Açılıştaki Türkiye haritası: kaydır, yakınlaş, dokun.
import { yerler, nearest } from './yerler.js';
const D = Math.PI / 180, Y = lat => -Math.log(Math.tan(Math.PI / 4 + lat * D / 2)) / D, LAT = y => (2 * Math.atan(Math.exp(-y * D)) - Math.PI / 2) / D;
const HUES = ['#f3e3c3', '#efd9b4', '#f6ead2', '#ead2ab', '#f1dfbe'];

export class TrMap {
  constructor(canvas, area, onPick) {
    this.c = canvas; this.g = canvas.getContext('2d'); this.area = area; this.onPick = onPick; this.x = 37.2854; this.y = Y(41.05); this.k = 210; this.pin = null; this.p = new Map();
    canvas.addEventListener('pointerdown', e => { canvas.setPointerCapture?.(e.pointerId); this.p.set(e.pointerId, [e.clientX, e.clientY]); this.moved = this.p.size > 1; this.from = [e.clientX, e.clientY]; });
    canvas.addEventListener('pointermove', e => {
      const a = this.p.get(e.pointerId); if (!a) return; const two = [...this.p.values()];
      if (two.length === 1) { if (Math.hypot(e.clientX - this.from[0], e.clientY - this.from[1]) > 8) this.moved = true; if (this.moved) { this.x -= (e.clientX - a[0]) / this.k; this.y -= (e.clientY - a[1]) / this.k; } this.p.set(e.pointerId, [e.clientX, e.clientY]); }
      else { const d0 = Math.hypot(two[0][0] - two[1][0], two[0][1] - two[1][1]); this.p.set(e.pointerId, [e.clientX, e.clientY]); const n = [...this.p.values()], d1 = Math.hypot(n[0][0] - n[1][0], n[0][1] - n[1][1]); this.zoom(d1 / (d0 || 1), (n[0][0] + n[1][0]) / 2, (n[0][1] + n[1][1]) / 2); }
      this.draw();
    });
    const up = (e, ok) => { const had = this.p.delete(e.pointerId); if (ok && had && !this.moved) this.tap(e.clientX, e.clientY); if (!this.p.size) this.moved = false; };
    canvas.addEventListener('pointerup', e => up(e, true)); canvas.addEventListener('pointercancel', e => up(e, false));
    canvas.addEventListener('wheel', e => { e.preventDefault(); this.zoom(e.deltaY < 0 ? 1.25 : .8, e.clientX, e.clientY); this.draw(); }, { passive: false });
    this.ready = Promise.all([fetch('veri/turkiye.json').then(r => r.json()), yerler()]).then(([t, l]) => {
      const path = h => { const p = new Path2D(); for (const r of h) { for (let i = 0; i < r.length; i += 2) p.lineTo(r[i] / 1000, Y(r[i + 1] / 1000)); p.closePath(); } return p; };
      this.il = t.il.map(i => path(i.h)); this.ilce = t.ilce.map(i => path(i.h)); this.list = l; for (const p of l) p.y = Y(p.lat); this.draw();
    });
  }
  mid() { const r = this.area(); return [r.x + r.w / 2, r.y + r.h / 2]; }
  zoom(f, sx, sy) {
    const [mx, my] = this.mid(); sx ??= mx; sy ??= my; const k = Math.max(18, Math.min(60000, this.k * f));
    this.x += (sx - mx) * (1 / this.k - 1 / k); this.y += (sy - my) * (1 / this.k - 1 / k); this.k = k;
  }
  go(lat, lon, k = this.k) { this.x = lon; this.y = Y(lat); this.k = k; this.pin = [lon, Y(lat)]; this.draw(); }
  tap(sx, sy) {
    if (!this.list) return; const [mx, my] = this.mid(), lon = this.x + (sx - mx) / this.k, lat = LAT(this.y + (sy - my) / this.k);
    if (this.k < 900) { const p = nearest(this.list, lat, lon, 1, 1); if (p) { this.go(p.lat, p.lon, Math.max(this.k, 1100)); this.onPick(p); } return; }
    const p = nearest(this.list, lat, lon, 1, 3); this.pin = [lon, Y(lat)]; this.draw(); this.onPick({ name: p?.name || 'Seçtiğin nokta', detail: p?.detail || '', lat, lon });
  }
  draw() { if (this.q) return; this.q = requestAnimationFrame(() => { this.q = 0; this.paint(); }); }
  paint() {
    const c = this.c, g = this.g, d = Math.min(2, devicePixelRatio), w = c.clientWidth, h = c.clientHeight; if (!w) return;
    if (c.width !== Math.round(w * d) || c.height !== Math.round(h * d)) { c.width = Math.round(w * d); c.height = Math.round(h * d); }
    const [mx, my] = this.mid(), k = this.k; g.setTransform(1, 0, 0, 1, 0, 0); g.fillStyle = '#9fcbe0'; g.fillRect(0, 0, c.width, c.height); if (!this.il) return;
    g.setTransform(d * k, 0, 0, d * k, d * (mx - this.x * k), d * (my - this.y * k)); g.lineJoin = 'round';
    this.il.forEach((p, i) => { g.fillStyle = HUES[i * 7 % 5]; g.fill(p); });
    if (k > 110) { g.strokeStyle = 'rgba(122,84,40,.38)'; g.lineWidth = 1 / k; for (const p of this.ilce) g.stroke(p); }
    g.strokeStyle = '#8a5a2b'; g.lineWidth = (k > 110 ? 2 : 1) / k; for (const p of this.il) g.stroke(p);
    g.setTransform(d, 0, 0, d, 0, 0); g.textAlign = 'center'; g.textBaseline = 'middle';
    const show = k < 110 ? [0] : k < 900 ? [0, 1] : k < 3500 ? [1, 2] : [1, 2, 3], used = []; let n = 0;
    for (const p of this.list) {
      if (!show.includes(p.lv)) continue; const x = mx + (p.lon - this.x) * k, y = my + (p.y - this.y) * k; if (x < -40 || y < -10 || x > w + 40 || y > h + 10) continue;
      const big = p.lv === show[0], fs = big ? 15 : 13, half = p.name.length * fs * .29 + 4; if (used.some(u => Math.abs(u[0] - x) < u[2] + half && Math.abs(u[1] - y) < 17)) continue;
      used.push([x, y, half]); g.font = `${big ? 700 : 500} ${fs}px Overpass, Arial, sans-serif`; g.lineWidth = 3.5; g.strokeStyle = 'rgba(255,250,238,.9)'; g.strokeText(p.name, x, y); g.fillStyle = big ? '#3c2410' : '#5f4020'; g.fillText(p.name, x, y); if (++n > 160) break;
    }
    if (this.pin) { const x = mx + (this.pin[0] - this.x) * k, y = my + (this.pin[1] - this.y) * k; g.beginPath(); g.arc(x, y - 27, 12, Math.PI * .85, Math.PI * .15); g.lineTo(x, y); g.closePath(); g.fillStyle = '#d3202a'; g.fill(); g.strokeStyle = '#fff'; g.lineWidth = 2.5; g.stroke(); g.beginPath(); g.arc(x, y - 27, 4.5, 0, 7); g.fillStyle = '#fff'; g.fill(); }
  }
}
