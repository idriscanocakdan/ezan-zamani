import { useMemo } from 'react';
import { FlatList, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { RAMAZAN, ramazanGunleri, tarihMetni } from '../gunler';
import type { Konum } from '../iller';
import { useTema } from '../tema';
import { gunFarki, saat, trGunu, vakitleriHesapla, type InceAyar } from '../vakit';

export function ImsakiyeEkrani({ konum, inceAyar }: { konum: Konum; inceAyar: InceAyar }) {
  const t = useTema();
  const ust = useSafeAreaInsets().top;
  const bugun = trGunu(Date.now());
  const satirlar = useMemo(
    () => ramazanGunleri().map((g) => ({ g, v: vakitleriHesapla(konum, g, inceAyar) })),
    [konum, inceAyar],
  );
  return (
    <FlatList
      style={{ backgroundColor: t.zemin }}
      contentContainerStyle={{ paddingTop: ust + 20, paddingHorizontal: 20, paddingBottom: 24 }}
      data={satirlar}
      keyExtractor={(_, i) => String(i)}
      initialNumToRender={29}
      ListHeaderComponent={
        <View>
          <Text style={[s.baslik, { color: t.yazi }]} accessibilityRole="header">Ramazan {RAMAZAN.yil}</Text>
          <Text style={[s.alt, { color: t.soluk }]}>{konum.ad}, hesaplanan vakitler. Orucunu yerel ezana göre aç.</Text>
          <View style={[s.satir, { borderBottomColor: t.cizgi }]}>
            <Text style={[s.gun, { color: t.soluk }]}>Gün</Text>
            <Text style={[s.saat, s.kucuk, { color: t.soluk }]}>İmsak</Text>
            <Text style={[s.saat, s.kucuk, { color: t.soluk }]}>İftar</Text>
          </View>
        </View>
      }
      renderItem={({ item: { g, v }, index }) => {
        const bu = gunFarki(bugun, g) === 0;
        const yazi = { color: t.yazi, fontWeight: bu ? '700' : '400' } as const;
        return (
          <View style={[s.satir, { borderBottomColor: t.cizgi }]} accessible
            accessibilityLabel={`${index + 1}. gün, ${tarihMetni(g)}, imsak ${saat(v.imsak)}, iftar ${saat(v.aksam)}`}>
            <Text style={[s.no, { color: t.soluk }]}>{index + 1}</Text>
            <Text style={[s.gun, yazi]}>{tarihMetni(g)}</Text>
            <Text style={[s.saat, yazi]}>{saat(v.imsak)}</Text>
            <Text style={[s.saat, yazi]}>{saat(v.aksam)}</Text>
          </View>
        );
      }}
    />
  );
}

const s = StyleSheet.create({
  baslik: { fontSize: 28, fontWeight: '700' },
  alt: { fontSize: 15, lineHeight: 21, marginTop: 4, marginBottom: 12 },
  satir: { flexDirection: 'row', alignItems: 'center', minHeight: 46, borderBottomWidth: StyleSheet.hairlineWidth },
  no: { width: 28, fontSize: 15, fontVariant: ['tabular-nums'] },
  gun: { flex: 1, fontSize: 16 },
  saat: { width: 62, fontSize: 17, textAlign: 'right', fontVariant: ['tabular-nums'] },
  kucuk: { fontSize: 14 },
});
