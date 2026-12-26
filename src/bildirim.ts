import * as Notifications from 'expo-notifications';
import { Platform } from 'react-native';
import type { Planli } from './plan';

const KANAL = 'vakit';

if (Platform.OS !== 'web') {
  Notifications.setNotificationHandler({
    handleNotification: async () => ({ shouldShowBanner: true, shouldShowList: true, shouldPlaySound: true, shouldSetBadge: false }),
  });
}

export async function izinIste(): Promise<boolean> {
  if (Platform.OS === 'web') return false;
  if (Platform.OS === 'android') {
    await Notifications.setNotificationChannelAsync(KANAL, { name: 'Vakit bildirimleri', importance: Notifications.AndroidImportance.HIGH });
  }
  return (await Notifications.requestPermissionsAsync()).granted;
}

export async function izinVar(): Promise<boolean> {
  return Platform.OS !== 'web' && (await Notifications.getPermissionsAsync()).granted;
}

let sira: Promise<void> = Promise.resolve();

/** Eski planı silip yenisini kurar. Çağrılar sıraya girer; üst üste binip çift bildirim oluşturmaz. */
export function planiKur(plan: Planli[]): Promise<void> {
  if (Platform.OS === 'web') return Promise.resolve();
  const is = async () => {
    await Notifications.cancelAllScheduledNotificationsAsync();
    for (const p of plan) {
      if (p.ms <= Date.now()) continue;
      await Notifications.scheduleNotificationAsync({
        content: { title: p.baslik, body: p.metin, sound: true },
        trigger: { type: Notifications.SchedulableTriggerInputTypes.DATE, date: p.ms, channelId: KANAL },
      });
    }
  };
  sira = sira.then(is, is);
  return sira;
}
