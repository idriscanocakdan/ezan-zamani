#!/bin/bash
# iPhone paketi (yalnızca macOS): kur | arsiv | dene | yukle
set -euo pipefail
cd "$(dirname "$0")/../godot"
C="$PWD/cikti/ios"; A="$PWD/cikti/Unye.xcarchive"; AD=MahalleTuru; PL="$C/$AD/$AD-Info.plist"
GECICI="${RUNNER_TEMP:-/tmp}"
hata() { echo "::error::$1"; exit 1; }
xc() { set +e; xcodebuild "$@" > "$GECICI/xc.log" 2>&1; local k=$?; set -e; grep -E "error:|BUILD|ARCHIVE|EXPORT|Upload|ITMS" "$GECICI/xc.log" | sort -u | tail -40 || true; [ $k = 0 ] || { tail -60 "$GECICI/xc.log"; hata "xcodebuild durdu ($k)"; }; }
case "$1" in
kur)
  mkdir -p ~/godot/sablon && cd ~/godot
  B=https://github.com/godotengine/godot/releases/download/$GODOT/Godot_v$GODOT
  curl -fsSL --retry 3 -o g.zip "${B}_macos.arm64.zip" && unzip -q g.zip && rm g.zip
  curl -fsSL --retry 3 -o s.tpz "${B}_export_templates.tpz" && unzip -q -j s.tpz templates/ios.zip templates/version.txt -d sablon && rm s.tpz ;;
arsiv)
  D="$HOME/Library/Application Support/Godot/export_templates"; mkdir -p "$D" "$C"
  [ -e "$D/$SABLON" ] || ln -s ~/godot/sablon "$D/$SABLON"
  G=$(ls -d ~/godot/*.app | head -1)/Contents/MacOS/Godot
  "$G" --headless --path . --import > "$GECICI/al.log" 2>&1 || { tail -40 "$GECICI/al.log"; hata "İçe aktarma durdu"; }
  "$G" --headless --path . --export-release iOS "cikti/ios/$AD.xcodeproj" > "$GECICI/ver.log" 2>&1 || { grep -v savepack "$GECICI/ver.log" | tail -40; hata "Xcode projesi üretilemedi"; }
  if grep -E "SCRIPT ERROR|Parse Error" "$GECICI/al.log" "$GECICI/ver.log"; then hata "Oyun kodunda hata var"; fi
  /usr/libexec/PlistBuddy -c "Set :CFBundleDevelopmentRegion tr" "$PL"
  /usr/libexec/PlistBuddy -c "Add :CFBundleIconName string AppIcon" "$PL"
  xc archive -project "$C/$AD.xcodeproj" -scheme $AD -configuration Release -destination 'generic/platform=iOS' -archivePath "$A" \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CURRENT_PROJECT_VERSION="${YAPI:-1}"
  U="$A/Products/Applications/$AD.app"; test -d "$U" || hata "Arşivde uygulama yok"
  oku() { /usr/libexec/PlistBuddy -c "Print :$1" "$U/Info.plist" 2>/dev/null || true; }
  for k in CFBundleDisplayName CFBundleIdentifier CFBundleShortVersionString CFBundleVersion CFBundleIconName MinimumOSVersion DTSDKName NSCameraUsageDescription NSMicrophoneUsageDescription NSPhotoLibraryUsageDescription; do
    v=$(oku $k); echo "$k = $v"; [ -n "$v" ] || hata "Info.plist: $k boş"; done
  [ "$(oku CFBundleIdentifier)" = "${KIMLIK:-com.idriscanocakdan.unye}" ] || hata "Uygulama kimliği yanlış"
  [ "$(oku ITSAppUsesNonExemptEncryption)" = false ] || hata "Şifreleme beyanı eksik"
  oku CFBundleIcons
  [ "$(oku CFBundleIcons:CFBundlePrimaryIcon:CFBundleIconName)" = AppIcon ] && test -s "$U/Assets.car" || hata "Uygulama simgesi pakete girmemiş"
  test -f "$U/PrivacyInfo.xcprivacy" || hata "Gizlilik bildirimi pakette yok"
  test -s "$U/$AD.pck" || hata "Oyun verisi pakette yok"
  lipo -archs "$U/$AD"; du -sh "$U" ;;
dene)
  mkdir -p cikti/dene; echo '*' > cikti/dene/.gdignore; K=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$A/Products/Applications/$AD.app/Info.plist")
  /usr/libexec/PlistBuddy -c "Delete :UIRequiredDeviceCapabilities" "$PL" 2>/dev/null || true
  # Godot 4.8 sanal iPhone kitaplığı yalnızca x86_64 içerir (etiketi arm64 dese de); Rosetta'lı iOS gerekir
  # AccessKit'te ise x86_64 yok: eksik işlevler yalnızca bu deneme için boş vekille doldurulur
  L=$(find "$C" -path "*simulator*" -name "libgodot*.a" -print -quit); [ -n "$L" ] || { find "$C" -maxdepth 4 | head -40; hata "libgodot.a bulunamadı"; }
  nm -u "$L" 2>/dev/null | grep -oE '_accesskit_[A-Za-z0-9_]+' | sort -u | sed 's/^_//; s/.*/void *&(void) { return 0; }/' > "$GECICI/vekil.c" || true
  wc -l "$GECICI/vekil.c"; xcrun -sdk iphonesimulator clang -target x86_64-apple-ios15.0-simulator -c "$GECICI/vekil.c" -o "$GECICI/vekil.o"
  xc build -project "$C/$AD.xcodeproj" -scheme $AD -configuration Release -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' -derivedDataPath "$GECICI/sim" ARCHS=x86_64 ONLY_ACTIVE_ARCH=NO OTHER_LDFLAGS="\$(inherited) $GECICI/vekil.o" CODE_SIGNING_ALLOWED=NO
  sec() { xcrun simctl list -j | python3 -c 'import json,sys
d=json.load(sys.stdin);r=[x["identifier"] for x in d["runtimes"] if x.get("isAvailable") and "iOS" in x["identifier"] and "x86_64" in x.get("supportedArchitectures",[])]
l=[x for k in r for x in d["devices"].get(k,[]) if x["name"].startswith("iPhone") and x.get("isAvailable")]
print(l[-1]["udid"] if l else "")'; }
  xcrun simctl list runtimes -j | python3 -c 'import json,sys
for x in json.load(sys.stdin)["runtimes"]: print(x["name"],x.get("supportedArchitectures"))'
  T=$(sec); if [ -z "$T" ]; then echo "x86_64 destekli iOS indiriliyor"; xcodebuild -downloadPlatform iOS -architectureVariant universal > "$GECICI/indir.log" 2>&1 || { tail -5 "$GECICI/indir.log"; hata "Sanal iPhone sistemi inmedi"; }; T=$(sec); fi
  [ -n "$T" ] || hata "x86_64 çalıştırabilen sanal iPhone yok"
  xcrun simctl boot "$T"; xcrun simctl bootstatus "$T" > /dev/null
  xcrun simctl install "$T" "$GECICI/sim/Build/Products/Release-iphonesimulator/$AD.app"
  # $1 çizici, $2 ad, $3 saniye, kalanı oyuna; kapanırsa 1 döner
  calis() { local c=$1 ad=$1-$2 sn=$3; shift 3; echo "== $ad"
    xcrun simctl launch --terminate-running-process --stdout="$PWD/cikti/dene/$ad.log" --stderr="$PWD/cikti/dene/$ad.hata" "$T" "$K" --accessibility disabled --rendering-method "$c" "$@" || return 1
    for _ in $(seq $((sn / 5))); do sleep 5; xcrun simctl spawn "$T" launchctl list > "$GECICI/acik.txt" || true; grep -q "$K" "$GECICI/acik.txt" || break; done
    xcrun simctl io "$T" screenshot "cikti/dene/$ad.png" || true
    tail -25 "cikti/dene/$ad.log"; tail -25 "cikti/dene/$ad.hata"
    # küçük resmi günlüğe yaz: indirmeden bakılabilsin
    sips -Z 640 -s format jpeg -s formatOptions 45 "cikti/dene/$ad.png" --out "$GECICI/k.jpg" > /dev/null && { echo "RESIM $ad"; base64 -b 180 -i "$GECICI/k.jpg"; echo "RESIM SON"; } || true
    if ! grep -q "$K" "$GECICI/acik.txt"; then echo "$ad kapandı"; sleep 8
      local r; r=$(ls -t ~/Library/Logs/DiagnosticReports/$AD*.ips 2>/dev/null | head -1 || true)
      [ -z "$r" ] || python3 - "$r" <<'P' || true
import json,sys
t=open(sys.argv[1]).read().split('\n',1)[1];d=json.loads(t);g=d.get('usedImages',[])
print('KAPANMA',d.get('exception'),d.get('termination'),d.get('asi'))
for f in d['threads'][d.get('faultingThread',0)]['frames'][:24]: print('  ',g[f['imageIndex']].get('name') if g else '',f.get('symbol'),f.get('symbolLocation'))
P
      return 1; fi
    if grep -hE "SCRIPT ERROR|Parse Error" "cikti/dene/$ad.log" "cikti/dene/$ad.hata"; then hata "Oyunda hata ($ad)"; fi; }
  tamam=""
  for c in mobile gl_compatibility; do # gerçek iPhone mobile (Metal) kullanır
    if calis $c giris 60 && calis $c oyun 110 -- "--yer=41.13098,37.28632,Cumhuriyet Meydanı" --hikayesiz=1 --sunucu= --saat=13 --hava=acik; then tamam=$c; break; fi
  done
  [ -n "$tamam" ] || hata "Oyun sanal iPhone'da iki çizicide de kapandı"
  echo "Oyun sanal iPhone'da açık kaldı: $tamam" ;;
yukle)
  cat > "$GECICI/ver.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>method</key><string>app-store-connect</string><key>destination</key><string>upload</string><key>signingStyle</key><string>automatic</string><key>teamID</key><string>$APPLE_TEAM_ID</string><key>manageAppVersionAndBuildNumber</key><false/></dict></plist>
P
  xc -exportArchive -archivePath "$A" -exportPath "$GECICI/cikan" -exportOptionsPlist "$GECICI/ver.plist" -allowProvisioningUpdates \
    -authenticationKeyPath "$ASC_P8" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID" ;;
*) hata "kur | arsiv | dene | yukle" ;;
esac
