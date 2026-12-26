import * as Location from 'expo-location';
import { useEffect, useState } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import type { Konum } from '../iller';
import { useTema } from '../tema';
import { kibleAcisi } from '../vakit';

type Pusula = { derece: number; gercek: boolean; dogruluk: number };

export function KibleEkrani({ konum }: { konum: Konum }) {
  const t = useTema();
  const ust = useSafeAreaInsets().top;
  const aci = kibleAcisi(konum);
  const [pusula, setPusula] = useState<Pusula | null>(null);
  const [hata, setHata] = useState(false);

  useEffect(() => {
    let abonelik: Location.LocationSubscription | undefined;
    let kapandi = false;
    (async () => {
      try {
        // Gerçek kuzey için konum izni gerekir. Reddedilirse manyetik kuzey kullanılır.
        await Location.requestForegroundPermissionsAsync();
        const a = await Location.watchHeadingAsync((h) => {
          const gercek = h.trueHeading >= 0;
          setPusula({ derece: gercek ? h.trueHeading : h.magHeading, gercek, dogruluk: h.accuracy });
        });
        if (kapandi) a.remove();
        else abonelik = a;
      } catch {
        if (!kapandi) setHata(true);
      }
    })();
    return () => {
      kapandi = true;
      abonelik?.remove();
    };
  }, []);

  const donus = pusula ? aci - pusula.derece : aci;
  const fark = Math.abs(((donus + 540) % 360) - 180);
  const dogru = pusula !== null && fark < 4;
  const mesaj = hata
    ? 'Bu cihazda pusula açılamadı. Ok, telefonun üstü kuzeye bakıyormuş gibi gösterilir.'
    : !pusula
      ? 'Pusula açılıyor.'
      : pusula.dogruluk <= 1
        ? 'Pusula şaşırmış olabilir. Telefonu havada 8 çizerek döndür, metal eşyadan uzaklaş.'
        : dogru
          ? 'Kıble yönündesin.'
          : 'Ok yukarı bakana kadar yerinde dön.';

  return (
    <View style={[s.ekran, { backgroundColor: t.zemin, paddingTop: ust + 20 }]}>
      <Text style={[s.baslik, { color: t.yazi }]} accessibilityRole="header">Kıble</Text>
      <Text style={[s.alt, { color: t.soluk }]}>{konum.ad}, kuzeyden {Math.round(aci)}°</Text>
      <View style={s.orta}>
        <View style={[s.halka, { borderColor: dogru ? '#2E8B57' : t.cizgi, backgroundColor: t.yuzey }]}>
          <View style={[s.kol, { transform: [{ rotate: `${donus}deg` }] }]}>
            <View style={[s.uc, { borderBottomColor: dogru ? '#2E8B57' : t.yazi }]} />
            <View style={[s.govde, { backgroundColor: dogru ? '#2E8B57' : t.yazi }]} />
          </View>
        </View>
        <Text style={[s.mesaj, { color: t.yazi }]} accessibilityLiveRegion="polite">{mesaj}</Text>
        {pusula && !pusula.gercek && (
          <Text style={[s.mesaj, { color: t.soluk }]}>Konum izni olmadığı için yön birkaç derece sapabilir.</Text>
        )}
      </View>
    </View>
  );
}

const s = StyleSheet.create({
  ekran: { flex: 1, paddingHorizontal: 20 },
  baslik: { fontSize: 28, fontWeight: '700' },
  alt: { fontSize: 16, marginTop: 4 },
  orta: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  halka: { width: 270, height: 270, borderRadius: 135, borderWidth: 3, alignItems: 'center', justifyContent: 'center' },
  kol: { height: 210, alignItems: 'center' },
  uc: { width: 0, height: 0, borderLeftWidth: 17, borderRightWidth: 17, borderBottomWidth: 36, borderLeftColor: 'transparent', borderRightColor: 'transparent' },
  govde: { width: 5, height: 69 },
  mesaj: { fontSize: 17, lineHeight: 24, textAlign: 'center', marginTop: 24, maxWidth: 320 },
});
