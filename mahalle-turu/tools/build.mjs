// Uygulamaya girecek dosyaları www/ içine toplar.
import { cp, rm, mkdir } from 'node:fs/promises';
const root = new URL('../', import.meta.url), out = new URL('www/', root);
await rm(out, { recursive: true, force: true }); await mkdir(out);
for (const f of ['index.html', 'gizlilik.html', 'style.css', 'js', 'vendor']) await cp(new URL(f, root), new URL(f, out), { recursive: true });
await mkdir(new URL('veri/', out)); for (const f of ['turkiye.json', 'yerler.json']) await cp(new URL('veri/' + f, root), new URL('veri/' + f, out));
