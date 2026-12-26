import { useEffect, useState } from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { siradakiGun, tarihMetni } from '../gunler';
import type { Konum } from '../iller';
import { GOK, useTema } from '../tema';
import { durum, kalanMetni, saat, trGunu, VAKIT_ADI, VAKITLER, type InceAyar } from '../vakit';

export function VakitEkrani({ konum, inceAyar }: { konum: Konum; inceAyar: InceAyar }) {
  const t = useTema();
  const ust = useSafeAreaInsets().top;
  const [simdi, setSimdi] = useState(Date.now);
  useEffect(() => {
    const z = setInterval(() => setSimdi(Date.now()), 1000);
    return () => clearInterval(z);
  }, []);

  const d = durum(konum, simdi, inceAyar);
  const bugun = trGunu(simdi);
  const ozel = siradakiGun(bugun);
  const uzunluk = d.bugun.yatsi - d.bugun.imsak;
  const oran = (ms: number) => Math.min(1, Math.max(0, (ms - d.bugun.imsak) / uzunluk)) * 100;

  return (
    <ScrollView style={{ backgroundColor: t.zemin }} contentContainerStyle={{ paddingBottom: 24 }}>
      <View style={[s.panel, { backgroundColor: GOK[d.simdiki], paddingTop: ust + 20 }]}>
        <Text style={s.konum} accessibilityRole="header">{konum.ad}</Text>
        <Text style={s.tarih}>{tarihMetni(bugun)}</Text>
        <Text style={s.kalanBaslik}>{VAKIT_ADI[d.sonraki]} vaktine</Text>
        <Text style={s.kalan} numberOfLines={1} adjustsFontSizeToFit>{kalanMetni(d.sonrakiMs - simdi)}</Text>
        <View style={s.gunCizgisi} accessible={false} importantForAccessibility="no-hide-descendants">
          {VAKITLER.map((v) => (
            <View key={v} style={[s.cizik, { left: `${oran(d.bugun[v])}%` }]} />
          ))}
          <View style={[s.isaret, { left: `${oran(simdi)}%` }]} />
        </View>
      </View>

      <View style={[s.liste, { backgroundColor: t.yuzey }]}>
        {VAKITLER.map((v, i) => {
          const secili = v === d.sonraki;
          return (
            <View key={v} style={[s.satir, i > 0 && { borderTopWidth: StyleSheet.hairlineWidth, borderTopColor: t.cizgi }]}>
              <Text style={[s.ad, { color: t.yazi }, secili && s.kalin]}>{VAKIT_ADI[v]}</Text>
              {secili && <Text style={[s.sirada, { color: t.soluk }]}>sırada</Text>}
              <Text style={[s.saat, { color: t.yazi }, secili && s.kalin]}>
                {saat(secili ? d.sonrakiMs : d.bugun[v])}
              </Text>
            </View>
          );
        })}
      </View>

      {ozel && (
        <Text style={[s.not, { color: t.yazi }]}>
          {ozel.kalan === 0 ? `Bugün ${ozel.ad}` : `${ozel.ad} için ${ozel.kalan} gün kaldı`}
        </Text>
      )}
      <Text style={[s.not, { color: t.soluk }]}>
        Vakitler telefonunda hesaplanır, resmî Diyanet verisi değildir. Yaşadığın yerdeki vakitten 1-2 dakika farklı olabilir. Ayarlardan düzeltebilirsin.
      </Text>
    </ScrollView>
  );
}

const s = StyleSheet.create({
  panel: { paddingHorizontal: 24, paddingBottom: 32 },
  konum: { color: '#fff', fontSize: 28, fontWeight: '700' },
  tarih: { color: '#fff', fontSize: 16, marginTop: 2 },
  kalanBaslik: { color: '#fff', fontSize: 18, marginTop: 36 },
  kalan: { color: '#fff', fontSize: 72, fontWeight: '200', fontVariant: ['tabular-nums'], letterSpacing: -2 },
  gunCizgisi: { height: 20, marginTop: 20, borderBottomWidth: 1, borderBottomColor: '#ffffff80' },
  cizik: { position: 'absolute', bottom: 0, width: 1, height: 9, backgroundColor: '#ffffffb0' },
  isaret: { position: 'absolute', bottom: -6, width: 11, height: 11, marginLeft: -5, borderRadius: 6, backgroundColor: '#fff' },
  liste: { marginTop: 16, marginHorizontal: 16, borderRadius: 14, paddingHorizontal: 18 },
  satir: { flexDirection: 'row', alignItems: 'center', minHeight: 54 },
  ad: { fontSize: 18 },
  sirada: { fontSize: 14, marginLeft: 10 },
  saat: { fontSize: 20, marginLeft: 'auto', fontVariant: ['tabular-nums'] },
  kalin: { fontWeight: '700' },
  not: { fontSize: 15, lineHeight: 21, marginHorizontal: 24, marginTop: 16 },
});
