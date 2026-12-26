import { useState } from 'react';
import { Linking, Platform, Pressable, ScrollView, StyleSheet, Switch, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import type { Ayarlar } from '../ayarlar';
import { izinIste } from '../bildirim';
import type { Konum } from '../iller';
import { useTema } from '../tema';
import { VAKIT_ADI, VAKITLER, type Vakit } from '../vakit';

const ONCE = [0, 10, 15, 30];
const RAY = { true: '#1C6A86', false: '#9AA1B0' };

type Props = { ayarlar: Ayarlar; konum: Konum; izinKapali: boolean; degistir: (a: Ayarlar) => void; sehirSec: () => void };

export function AyarEkrani({ ayarlar, konum, izinKapali, degistir, sehirSec }: Props) {
  const t = useTema();
  const ust = useSafeAreaInsets().top;
  const [reddedildi, setReddedildi] = useState(false);
  const { bildirim, inceAyar } = ayarlar;
  const yazi = [s.yazi, { color: t.yazi }];
  const satir = [s.satir, { borderBottomColor: t.cizgi }];
  const bildirimDegistir = (b: Partial<Ayarlar['bildirim']>) => degistir({ ...ayarlar, bildirim: { ...bildirim, ...b } });

  async function anaAnahtar(acik: boolean) {
    if (acik && !(await izinIste())) return setReddedildi(true);
    setReddedildi(false);
    bildirimDegistir({ acik });
  }

  function kaydir(v: Vakit, n: number) {
    const yeni = Math.max(-10, Math.min(10, (inceAyar[v] ?? 0) + n));
    degistir({ ...ayarlar, inceAyar: { ...inceAyar, [v]: yeni } });
  }

  return (
    <ScrollView style={{ backgroundColor: t.zemin }} contentContainerStyle={{ paddingTop: ust + 20, paddingHorizontal: 20, paddingBottom: 32 }}>
      <Text style={[s.baslik, { color: t.yazi }]} accessibilityRole="header">Ayarlar</Text>

      <Pressable onPress={sehirSec} accessibilityRole="button" style={satir}>
        <Text style={yazi}>Şehir</Text>
        <Text style={[s.yazi, { color: t.soluk }]}>{konum.ad}, değiştir</Text>
      </Pressable>

      <Text style={[s.bolum, { color: t.yazi }]} accessibilityRole="header">Bildirimler</Text>
      <View style={satir}>
        <Text style={yazi}>Vakit bildirimi gönder</Text>
        <Switch value={bildirim.acik} onValueChange={anaAnahtar} trackColor={RAY} accessibilityLabel="Vakit bildirimi gönder" />
      </View>
      {(reddedildi || (bildirim.acik && izinKapali)) && (
        <View>
          <Text style={[s.not, { color: t.yazi }]}>
            {Platform.OS === 'web' ? 'Bildirimler yalnızca telefonda çalışır.' : 'Bildirim izni kapalı. Telefon ayarlarından açman gerekiyor.'}
          </Text>
          {Platform.OS !== 'web' && (
            <Pressable onPress={() => Linking.openSettings()} accessibilityRole="button" style={s.baglanti}>
              <Text style={[s.yazi, s.alti, { color: t.yazi }]}>Telefon ayarlarını aç</Text>
            </Pressable>
          )}
        </View>
      )}
      {bildirim.acik && (
        <>
          {VAKITLER.map((v) => (
            <View key={v} style={satir}>
              <Text style={yazi}>{VAKIT_ADI[v]}</Text>
              <Switch value={bildirim.vakitler[v]} trackColor={RAY} accessibilityLabel={`${VAKIT_ADI[v]} bildirimi`}
                onValueChange={(d) => bildirimDegistir({ vakitler: { ...bildirim.vakitler, [v]: d } })} />
            </View>
          ))}
          <Text style={[yazi, { marginTop: 16 }]}>Önceden hatırlat</Text>
          <View style={s.secenekler}>
            {ONCE.map((n) => {
              const secili = bildirim.once === n;
              return (
                <Pressable key={n} onPress={() => bildirimDegistir({ once: n })} accessibilityRole="button" accessibilityState={{ selected: secili }}
                  style={[s.secenek, { borderColor: secili ? '#1C6A86' : t.cizgi, backgroundColor: secili ? '#1C6A86' : t.yuzey }]}>
                  <Text style={{ fontSize: 15, color: secili ? '#fff' : t.yazi }}>{n === 0 ? 'Kapalı' : `${n} dk`}</Text>
                </Pressable>
              );
            })}
          </View>
          <Text style={[s.not, { color: t.soluk }]}>Uygulamayı birkaç günde bir açman yeterli. Bildirimler bitmeden sana haber verir.</Text>
        </>
      )}

      <Text style={[s.bolum, { color: t.yazi }]} accessibilityRole="header">Dakika düzeltme</Text>
      <Text style={[s.not, { color: t.soluk }]}>Mahallendeki ezan farklıysa vakti buradan kaydır.</Text>
      {VAKITLER.map((v) => {
        const n = inceAyar[v] ?? 0;
        return (
          <View key={v} style={satir}>
            <Text style={yazi}>{VAKIT_ADI[v]}</Text>
            <View style={s.sayac}>
              <Pressable onPress={() => kaydir(v, -1)} style={[s.artiEksi, { borderColor: t.cizgi }]} accessibilityRole="button" accessibilityLabel={`${VAKIT_ADI[v]} 1 dakika erken`}>
                <Text style={yazi}>−</Text>
              </Pressable>
              <Text style={[s.yazi, s.deger, { color: t.yazi }]}>{n > 0 ? `+${n}` : n} dk</Text>
              <Pressable onPress={() => kaydir(v, 1)} style={[s.artiEksi, { borderColor: t.cizgi }]} accessibilityRole="button" accessibilityLabel={`${VAKIT_ADI[v]} 1 dakika geç`}>
                <Text style={yazi}>+</Text>
              </Pressable>
            </View>
          </View>
        );
      })}

      <Text style={[s.bolum, { color: t.yazi }]} accessibilityRole="header">Gizlilik</Text>
      <Text style={[s.not, { color: t.soluk }]}>Reklam ve izleme yok. Konumun ve ayarların yalnızca bu telefonda durur.</Text>
    </ScrollView>
  );
}

const s = StyleSheet.create({
  baslik: { fontSize: 28, fontWeight: '700', marginBottom: 12 },
  bolum: { fontSize: 20, fontWeight: '700', marginTop: 32, marginBottom: 4 },
  satir: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', minHeight: 54, borderBottomWidth: StyleSheet.hairlineWidth },
  yazi: { fontSize: 17 },
  alti: { textDecorationLine: 'underline' },
  baglanti: { minHeight: 44, justifyContent: 'center' },
  not: { fontSize: 15, lineHeight: 21, marginTop: 8 },
  secenekler: { flexDirection: 'row', flexWrap: 'wrap', gap: 8, marginTop: 10 },
  secenek: { borderWidth: 1, borderRadius: 10, minHeight: 44, paddingHorizontal: 16, justifyContent: 'center' },
  sayac: { flexDirection: 'row', alignItems: 'center' },
  artiEksi: { width: 44, height: 44, borderWidth: 1, borderRadius: 10, alignItems: 'center', justifyContent: 'center' },
  deger: { width: 68, textAlign: 'center', fontVariant: ['tabular-nums'] },
});
