import * as Location from 'expo-location';
import { useState } from 'react';
import { FlatList, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { enYakinIl, ILLER, sadelestir, type Konum } from '../iller';
import { useTema } from '../tema';

export function SehirSecimi({ sec, vazgec }: { sec: (k: Konum) => void; vazgec?: () => void }) {
  const t = useTema();
  const ic = useSafeAreaInsets();
  const [ara, setAra] = useState('');
  const [bekliyor, setBekliyor] = useState(false);
  const [uyari, setUyari] = useState('');
  const sonuc = ILLER.filter((i) => sadelestir(i.ad).includes(sadelestir(ara)));

  async function konumdanBul() {
    setBekliyor(true);
    setUyari('');
    try {
      const izin = await Location.requestForegroundPermissionsAsync();
      if (!izin.granted) return setUyari('Konum izni verilmedi. İlini listeden seçebilirsin.');
      const { coords } = await Location.getCurrentPositionAsync({ accuracy: Location.Accuracy.Low });
      const il = enYakinIl(coords.latitude, coords.longitude);
      if (!il) return setUyari('Uygulama şimdilik yalnızca Türkiye için hesap yapıyor.');
      sec({ ad: il.ad, enlem: coords.latitude, boylam: coords.longitude });
    } catch {
      setUyari('Konumun bulunamadı. İlini listeden seçebilirsin.');
    } finally {
      setBekliyor(false);
    }
  }

  return (
    <View style={[s.ekran, { backgroundColor: t.zemin, paddingTop: ic.top + 20 }]}>
      <View style={s.ust}>
        <Text style={[s.baslik, { color: t.yazi }]} accessibilityRole="header">Şehrini seç</Text>
        {vazgec && (
          <Pressable onPress={vazgec} accessibilityRole="button" hitSlop={12}>
            <Text style={[s.vazgec, { color: t.yazi }]}>Vazgeç</Text>
          </Pressable>
        )}
      </View>
      <Pressable onPress={konumdanBul} disabled={bekliyor} accessibilityRole="button"
        style={({ pressed }) => [s.dugme, { opacity: pressed || bekliyor ? 0.7 : 1 }]}>
        <Text style={s.dugmeYazi}>{bekliyor ? 'Konum bulunuyor' : 'Konumumu kullan'}</Text>
      </Pressable>
      <Text style={[s.not, { color: t.soluk }]}>Konumun telefonundan çıkmaz.</Text>
      {uyari !== '' && <Text style={[s.not, { color: t.yazi }]} accessibilityLiveRegion="polite">{uyari}</Text>}
      <TextInput value={ara} onChangeText={setAra} placeholder="İl ara" placeholderTextColor={t.soluk} autoCorrect={false}
        accessibilityLabel="İl ara" style={[s.ara, { color: t.yazi, borderColor: t.cizgi, backgroundColor: t.yuzey }]} />
      <FlatList data={sonuc} keyExtractor={(i) => i.ad} keyboardShouldPersistTaps="handled"
        contentContainerStyle={{ paddingBottom: ic.bottom + 24 }}
        ListEmptyComponent={<Text style={[s.not, { color: t.soluk }]}>Bu adla bir il yok.</Text>}
        renderItem={({ item }) => (
          <Pressable onPress={() => sec(item)} accessibilityRole="button" style={[s.il, { borderBottomColor: t.cizgi }]}>
            <Text style={{ fontSize: 18, color: t.yazi }}>{item.ad}</Text>
          </Pressable>
        )} />
    </View>
  );
}

const s = StyleSheet.create({
  ekran: { flex: 1, paddingHorizontal: 20 },
  ust: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 },
  baslik: { fontSize: 28, fontWeight: '700' },
  vazgec: { fontSize: 17 },
  dugme: { backgroundColor: '#1C6A86', borderRadius: 12, minHeight: 52, alignItems: 'center', justifyContent: 'center' },
  dugmeYazi: { color: '#fff', fontSize: 17, fontWeight: '600' },
  not: { fontSize: 15, lineHeight: 21, marginTop: 8 },
  ara: { borderWidth: 1, borderRadius: 12, minHeight: 50, paddingHorizontal: 14, fontSize: 17, marginTop: 16, marginBottom: 6 },
  il: { minHeight: 52, justifyContent: 'center', borderBottomWidth: StyleSheet.hairlineWidth },
});
