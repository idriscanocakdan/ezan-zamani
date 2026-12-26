import { StatusBar } from 'expo-status-bar';
import { useCallback, useEffect, useState } from 'react';
import { AppState, Pressable, StyleSheet, Text, View } from 'react-native';
import { SafeAreaProvider, useSafeAreaInsets } from 'react-native-safe-area-context';
import { ayarlariOku, ayarlariYaz, type Ayarlar } from './src/ayarlar';
import { izinVar, planiKur } from './src/bildirim';
import { AyarEkrani } from './src/ekranlar/AyarEkrani';
import { ImsakiyeEkrani } from './src/ekranlar/ImsakiyeEkrani';
import { KibleEkrani } from './src/ekranlar/KibleEkrani';
import { SehirSecimi } from './src/ekranlar/SehirSecimi';
import { VakitEkrani } from './src/ekranlar/VakitEkrani';
import { bildirimPlani } from './src/plan';
import { useTema } from './src/tema';

const SEKMELER = ['Vakitler', 'İmsakiye', 'Kıble', 'Ayarlar'] as const;
type Sekme = (typeof SEKMELER)[number];

function Uygulama() {
  const t = useTema();
  const alt = useSafeAreaInsets().bottom;
  const [ayarlar, setAyarlar] = useState<Ayarlar | null>(null);
  const [sekme, setSekme] = useState<Sekme>('Vakitler');
  const [sehirAcik, setSehirAcik] = useState(false);
  const [izinKapali, setIzinKapali] = useState(false);

  useEffect(() => {
    ayarlariOku().then(setAyarlar);
  }, []);

  const degistir = useCallback((a: Ayarlar) => {
    setAyarlar(a);
    ayarlariYaz(a).catch(() => {});
  }, []);

  // Ayar değişince ve uygulama her öne geldiğinde bildirim planını tazele.
  useEffect(() => {
    if (!ayarlar?.konum) return;
    const { konum, bildirim, inceAyar } = ayarlar;
    const tazele = async () => {
      const izin = await izinVar();
      setIzinKapali(!izin);
      await planiKur(izin ? bildirimPlani(konum, bildirim, inceAyar, Date.now()) : []);
    };
    const calistir = () => void tazele().catch((e) => console.warn('Bildirimler kurulamadı', e));
    calistir();
    const abone = AppState.addEventListener('change', (d) => d === 'active' && calistir());
    return () => abone.remove();
  }, [ayarlar]);

  if (!ayarlar) return <View style={{ flex: 1, backgroundColor: t.zemin }} />;
  const { konum, inceAyar } = ayarlar;

  if (!konum || sehirAcik) {
    return (
      <>
        <StatusBar style="auto" />
        <SehirSecimi
          sec={(k) => {
            degistir({ ...ayarlar, konum: k });
            setSehirAcik(false);
          }}
          vazgec={konum ? () => setSehirAcik(false) : undefined}
        />
      </>
    );
  }

  return (
    <View style={{ flex: 1, backgroundColor: t.zemin }}>
      <StatusBar style={sekme === 'Vakitler' ? 'light' : 'auto'} />
      <View style={{ flex: 1 }}>
        {sekme === 'Vakitler' && <VakitEkrani konum={konum} inceAyar={inceAyar} />}
        {sekme === 'İmsakiye' && <ImsakiyeEkrani konum={konum} inceAyar={inceAyar} />}
        {sekme === 'Kıble' && <KibleEkrani konum={konum} />}
        {sekme === 'Ayarlar' && (
          <AyarEkrani ayarlar={ayarlar} konum={konum} izinKapali={izinKapali} degistir={degistir} sehirSec={() => setSehirAcik(true)} />
        )}
      </View>
      <View style={[s.cubuk, { backgroundColor: t.yuzey, borderTopColor: t.cizgi, paddingBottom: alt }]} accessibilityRole="tablist">
        {SEKMELER.map((ad) => {
          const secili = ad === sekme;
          return (
            <Pressable key={ad} onPress={() => setSekme(ad)} style={s.sekme} accessibilityRole="tab" accessibilityState={{ selected: secili }}>
              <View style={[s.cizgi, { backgroundColor: secili ? t.yazi : 'transparent' }]} />
              <Text numberOfLines={1} style={{ fontSize: 15, color: secili ? t.yazi : t.soluk, fontWeight: secili ? '700' : '400' }}>{ad}</Text>
            </Pressable>
          );
        })}
      </View>
    </View>
  );
}

export default function App() {
  return (
    <SafeAreaProvider>
      <Uygulama />
    </SafeAreaProvider>
  );
}

const s = StyleSheet.create({
  cubuk: { flexDirection: 'row', borderTopWidth: StyleSheet.hairlineWidth },
  sekme: { flex: 1, minHeight: 54, alignItems: 'center', justifyContent: 'center' },
  cizgi: { position: 'absolute', top: 0, width: 28, height: 3, borderBottomLeftRadius: 3, borderBottomRightRadius: 3 },
});
