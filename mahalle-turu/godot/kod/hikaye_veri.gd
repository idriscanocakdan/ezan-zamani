class_name HikayeVeri
# Hikâyenin bütün görevleri. Kişiler, şirketler ve olaylar uydurmadır. Yapısı hikaye.gd başında anlatılır.
const EV := [41.1302, 37.2849] # Kadılar Yokuşu
const ARASTA := [41.1297, 37.28607]
const MEYDAN := [41.13123, 37.2863]
const ISKELE := [41.13172, 37.28903]
const LIMAN := [41.1322, 37.2881]
const DEPO := [41.1163, 37.2672] # Karayel'in deposu, sanayinin arkası
const BAHCE := [41.1192, 37.2752] # dedenin fındık bahçesi
const FABRIKA := [41.1168, 37.2640]
const DAGEVI := [41.1161, 37.2539] # Yunus Emre sırtları
const BELEDIYE := [41.13045, 37.28697]
const ADLIYE := [41.12302, 37.28819]
const OTOGAR := [41.11595, 37.31017]
const GOREV := [
	{"bolum": ["1. BÖLÜM", "Sıfırdan"], "ad": "Nineni bekletme", "odul": 0, "adim": [
		{"t": "soz", "soz": [["hacer", "Uşağum, geldun mi? Çay demlendi, soğursa karışmam."], ["deniz", "Geldim nine. Cebimde beş kuruş yok ama geldim."], ["hacer", "Parayi sormadum ki. Kadılar Yokuşu'na gel, kapidayim."]]},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Kadılar Yokuşu'nda nineni bul", "soz": [["hacer", "Vuy, ne büyümişsun! Yüzün dedene çekmiş, inadin da çekmese bari."], ["deniz", "Dedemin dükkânı duruyor mu nine?"], ["hacer", "Duruyi durmasina... Onu sonra konuşuruz. Evde ekmek kalmadi, aç karnina laf olmaz."]]},
		{"t": "git", "y": ["Fırın", 41.1305, 37.2860], "yazi": "Fırından sıcak ekmek al", "not": "Ekmek alındı. Parasını ninen yazdırmış."},
		{"t": "konus", "kim": "hacer", "y": EV, "hiz": 2.6, "yazi": "Ekmek soğumadan nineye götür", "soz": [["hacer", "Hah, ucunu yememişsun. Dedenden iyi çıktun."], ["hacer", "Otur, ye. Sonra arastaya in, Temel Usta'yi bul. Seni sorup duruyi."]]}]},
	{"ad": "Çekiç sesi", "odul": 60, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Bakırcılar arastasında Temel Usta'yı bul", "soz": [["temel", "Sen Kaptanoğlu'nun torunisun. Yürüyişinden bildum, deden de böyle yürürdi."], ["deniz", "Usta, iş arıyorum. Ne olursa."], ["temel", "Üç bakır teslim edilecek. Kapı kapı gez, esnaf seni tanısın. Ünye'de para sonra gelir, önce selam."]]},
		{"t": "topla", "y": [["Lokanta", 41.1303, 37.2864], ["Kahve", 41.1296, 37.2869], ["Kuyumcu", 41.1292, 37.2865]], "yazi": "Bakırları esnafa dağıt", "not": ["Lokantacı: \"Eline sağlık, kolay gele.\"", "Kahveci: \"Kaptanoğlu mu? Çayın bizden.\"", "Kuyumcu: \"Dedenin dükkânına sahip çık evlat.\""]},
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta'ya dön", "soz": [["temel", "Üçü de arayip teşekkür etti. Al, alnının teri."], ["deniz", "Usta, herkes \"dükkâna sahip çık\" diyor. Ne oluyor?"], ["temel", "Duvarın kulağı var uşağum. Sen önce ayağa kalk, sonra konuşuruz."]]}]},
	{"ad": "Dursun'un kemençesi", "odul": 70, "adim": [
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Meydanda Dursun'la buluş", "soz": [["dursun", "Deniz! On yıl oldi da! Sarılırdum ama acelem var, kemençem iskelede kaldi."], ["dursun", "Düğün yarım saate başlayi. Kemençesiz gidersem gelin beni horon diye teper!"], ["deniz", "Dur, ben koşarım."]]},
		{"t": "git", "y": [41.13172, 37.28903], "tam": true, "hiz": 3.1, "yazi": "İskelenin ucundaki kemençeyi al", "not": "Kemençe sende. Islanmamış, şükür."},
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "hiz": 3.1, "yazi": "Kemençeyi Dursun'a yetiştir", "soz": [["dursun", "Yetiştun! Sen koşmadun, uçtun uçtun!"], ["dursun", "Dedenun eski arabasi Cemal'in tamirhanesinde duruyi, biliyi misun? Sanayide. Git bak, belki çalışur."]]}]},
	{"ad": "Dede yadigârı", "odul": 0, "adim": [
		{"t": "konus", "kim": "cemal", "y": [41.11749, 37.26539], "yazi": "Sanayide Tornacı Cemal'i bul. Uzaksa dolmuşa bin", "soz": [["cemal", "Kaptanoğlu'nun arabasi mi? Bi şeyi yok. Motoru, aküsü, bi de tekeri eksik, o kadar."], ["deniz", "Geriye ne kalıyor ki usta?"], ["cemal", "Kaput sağlam! Parçalar sanayide dağınık. Topla gel, gerisi bende."]]},
		{"t": "topla", "y": [[41.1180, 37.2646], [41.1169, 37.2661], [41.1178, 37.2666]], "yazi": "Sanayideki parçaları topla", "not": ["Akü bulundu.", "Teker bulundu. Yuvarlanarak geldi.", "Karbüratör bulundu."]},
		{"t": "konus", "kim": "cemal", "y": [41.11749, 37.26539], "yazi": "Parçaları Cemal'e götür", "soz": [["cemal", "Ver bakayum... Şuni sıktım, buna vurdum... Çalıştı! Dedum ya, bi şeyi yok."], ["deniz", "Borcum ne kadar?"], ["cemal", "Deden bana bu dükkâni açarken para mi sordi? Anahtar senin. Yavaş sür, freni huyludur."]]},
		{"t": "ver", "araba": true, "not": "Dedenin arabası artık senin. Yanına git ve bin."}]},
	{"ad": "Karayel", "odul": 150, "adim": [
		{"t": "git", "y": ARASTA, "araba": true, "hiz": 6.0, "yazi": "Arabayla arastaya dön. Temel Usta acele çağırdı", "not": "Dükkânın kapısında bir kâğıt var."},
		{"t": "konus", "kim": "rifat", "y": [41.12985, 37.28603], "yazi": "Dükkânın önündeki adamla konuş", "soz": [["rifat", "Hoş geldin Deniz. Rıfat Karayel. Dedeni severdim, borcunu da severim."], ["deniz", "Ne borcu? Dedemin kimseye borcu yoktu."], ["rifat", "Kâğıt öyle demiyor. Fındık hasadına kadar süren var. Sonra dükkân da bahçe de Karayel Yapı'nın."], ["rifat", "Üzülme. Ünye küçük yer, sana da bir iş buluruz."]]},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineye sor: bu borç gerçek mi?", "soz": [["hacer", "Karayel esti diye ev yıkılmaz uşağum."], ["deniz", "Nine, o borç gerçek mi?"], ["hacer", "Deden borcuni ödemeden uyumazdi. Ama kâğıdi nerede, onu bir Temel bilur, bir de Allah."], ["deniz", "O zaman hasada kadar hem para bulacağım hem o kâğıdı."], ["hacer", "Hah şöyle! Yarın limana in, Fadime Kaptan adam arayi. Ama önce ye."]]}]},
	# ---- 2. bölüm
	{"bolum": ["2. BÖLÜM", "Hamsi"], "ad": "Kaptan", "odul": 90, "adim": [
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Sahilde Fadime Kaptan'ı bul", "soz": [["fadime", "Hacer Teyze'nin torunu sensin demek. Deniz tutar mı seni, Deniz?"], ["deniz", "Adım Deniz ama karada daha iyiyim kaptan."], ["fadime", "İyi ya, bana da karada biri lazım. Hamsi beklemez: buzu eriyene kadar üç lokanta."]]},
		{"t": "topla", "araba": true, "hiz": 4.6, "y": [["Lokanta", 41.1303, 37.2864], ["Lokanta", 41.1262, 37.2872], ["Lokanta", 41.1235, 37.2850]], "yazi": "Hamsiyi buzu erimeden dağıt", "not": ["Aşçı: \"Bu hamsi hâlâ oynuyor be!\"", "Aşçı: \"Tavayı ısıt, hamsi geldi!\"", "Aşçı: \"Vaktinde geldin, eyvallah.\""]},
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Fadime Kaptan'a haber ver", "soz": [["fadime", "Üçü de aradı, memnunlar. Ama kasalar eksik çıkmış."], ["deniz", "Ben eksiksiz bıraktım kaptan."], ["fadime", "Biliyorum. Bir haftadır kasa kayboluyor. Hırsız karada, ben denizdeyim."]]}]},
	{"ad": "Kaybolan kasalar", "odul": 110, "adim": [
		{"t": "topla", "y": [[41.1318, 37.2876], [41.1309, 37.2882], [41.1300, 37.2884]], "yazi": "Sahilde iz ara", "not": ["Islak tekerlek izi. Buz suyu damlamış.", "Boş bir hamsi kasası. Mühür kırık.", "Bir fiş: aynı minibüs her sabah buradan geçiyor."]},
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Meydanda Dursun'a sor", "soz": [["dursun", "Beyaz minibüs mi? Her gün bu saatte sahilden çıkayi, kemençe çalarken önümden geçeyi."], ["deniz", "Nereye gidiyor?"], ["dursun", "Ben notaya bakarum, plakaya bakmam! Ama peşine düşersen çok yaklaşma, ürker."]]},
		{"t": "takip", "araba": true, "yol": "hamsi", "y": DEPO, "tur": 3, "renk": "#eef0ee", "v": 9.0, "yazi": "Beyaz minibüsü takip et", "not": "Minibüs bir deponun kapısında durdu: Karayel Yapı."},
		{"t": "soz", "soz": [["deniz", "Kaptan, kasalar Karayel'in deposunda."], ["fadime", "Demek önce malımı eksilt, sonra borç ver... Tanıdık geldi mi Deniz?"], ["deniz", "Dedemin borcu da böyle başladıysa..."]]}]},
	{"ad": "Kasalar geri", "odul": 140, "adim": [
		{"t": "topla", "y": [[41.1166, 37.2668], [41.1161, 37.2677], [41.1158, 37.2669]], "yazi": "Deponun çevresindeki kasaları al", "not": ["Birinci kasa sende. Kimse görmedi.", "İkinci kasa sende. Bir köpek baktı, sustu.", "Üçüncü kasa sende. Kapı açıldı, arabaya koş!"]},
		{"t": "git", "araba": true, "hiz": 7.0, "y": LIMAN, "yazi": "Kasaları sahile yetiştir, peşindeler", "not": "Kasalar yerine döndü."},
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Fadime Kaptan'la konuş", "soz": [["fadime", "Kasanın hatırı kırk yıl. Başın sıkışırsa bir korna çal, bütün balıkçılar gelir."], ["deniz", "Karayel bunu neden yapıyor?"], ["fadime", "Çarşıyı istiyor. Tek tek borçlandırıp tek tek alacak. Sıra esnafta. Arastaya bak."]]},
		{"t": "ver", "kalici": "balikci", "not": "Balıkçılar artık senin yanında."}]},
	# ---- 3. bölüm
	{"bolum": ["3. BÖLÜM", "Çarşı"], "ad": "Çay parası", "odul": 100, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Arastada Temel Usta'yla konuş", "soz": [["temel", "Karayel esnafa kâğıt dağıtmış. \"Satana peşin para\" diyi."], ["deniz", "Satan var mı?"], ["temel", "Korkan var. Korkanın çayıni içeceksun. Bizde çay içilmeden laf söylenmez."]]},
		{"t": "topla", "y": [["Kahve", 41.1296, 37.2869], ["Kuyumcu", 41.1292, 37.2865], ["Fırın", 41.1305, 37.2860], ["Lokanta", 41.1303, 37.2864]], "yazi": "Esnafı gez, çayını iç", "not": ["Kahveci: \"Sen satma dersen satmam.\"", "Kuyumcu: \"Kırk yıllık tezgâh... Peki, bekleyeyim.\"", "Fırıncı: \"Hamurum mayalı, bir yere gitmem.\"", "Lokantacı: \"Dört çay mı içtin? Gözün açıldı senin.\""]},
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta'ya dön", "soz": [["temel", "Aferum. Şimdi bunlari bir araya getirecek bir gece lazım."], ["deniz", "Nasıl bir gece?"], ["temel", "Ünyeli ne zaman bir araya gelur? Horonda! Dursun'u bul."]]}]},
	{"ad": "Kemençe yine kayıp", "odul": 110, "adim": [
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Dursun'u bul", "soz": [["dursun", "Deniz... Kızma ama... Kemençe yok."], ["deniz", "Yine mi Dursun!"], ["dursun", "Ya kahvede, ya kütüphanede, ya da berberde. Kütüphaneye niye gittum, onu da hatırlamayirum."]]},
		{"t": "topla", "hiz": 2.5, "y": [["Kahve", 41.1287, 37.2872], [41.12837, 37.28782], ["Berber", 41.1297, 37.2864]], "yazi": "Kemençeyi ara", "not": ["Kahveci: \"Burada çaldı, çayını da ödemedi.\"", "Kütüphaneci: \"Şşş! Burada çalmaya kalktı, çıkardık.\"", "Berber: \"Aha burada! Sakalı yarım kaçtı.\""]},
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Kemençeyi Dursun'a ver", "soz": [["dursun", "Oy benum canum kemençem! Sana da teşekkür ederum tabi."], ["dursun", "Bu arada Karayel'in şoförü Selim seni sorayi. \"Dedesinin teneke arabasi beni geçemez\" demiş."], ["deniz", "Teneke mi? Nerede bu Selim?"]]}]},
	{"ad": "Sahil yarışı", "odul": 180, "adim": [
		{"t": "konus", "kim": "selim", "y": [41.1275, 37.2892], "yazi": "Selim'le konuş", "soz": [["selim", "Demek geldin. Otogara ilk varan haklıdır, var mısın?"], ["deniz", "Kazanırsam ne olacak?"], ["selim", "Horon gecesinde çarşıda kimseyi rahatsız etmeyeceğiz. Söz."]]},
		{"t": "yaris", "yol": "sahil", "araba": true, "kim": "Selim", "tur": 4, "renk": "#1b1c20", "v": 13.0, "y": [[41.1230, 37.2908], [41.1180, 37.2990], OTOGAR], "yazi": "Otogara Selim'den önce var", "not": ["Devam, sahil boyunca!", "Son düzlük!", "Kazandın! Teneke araba konuştu."]},
		{"t": "soz", "soz": [["selim", "Helal olsun. Babam olsa o da seni alkışlardı."], ["deniz", "Baban ne iş yapar?"], ["selim", "Eskiden dükkânı vardı. Eskiden... Neyse. Söz sözdür."]]}]},
	{"ad": "Horon gecesi", "odul": 200, "adim": [
		{"t": "topla", "y": [["Fırın", 41.1305, 37.2860], ["Kahve", 41.1296, 37.2869], [41.1306, 37.2861]], "yazi": "Gecenin hazırlığını yap", "not": ["Pide tamam, üstü çörek otlu.", "Yüz bardak çay tamam.", "Işıklar asıldı."]},
		{"t": "git", "y": MEYDAN, "yazi": "Meydana gel, horon başlıyor", "not": "Kol kola girildi. Dursun yayı çekti."},
		{"t": "konus", "kim": "temel", "y": MEYDAN, "yazi": "Temel Usta bir şey söyleyecek", "soz": [["temel", "Ey ahali! Bu çarşı babamızdan kaldi. Satilur mi?"], ["dursun", "SATILMAZ!"], ["temel", "Duydun mi Deniz? Şimdi vakti geldi. Yarın yanıma gel, sana dedenin sırrıni diyeceğum."]]},
		{"t": "ver", "kalici": "dukkan", "not": "Dedenin dükkânı açıldı! Artık her gün sana kazanç getirecek."}]},
	# ---- 4. bölüm
	{"bolum": ["4. BÖLÜM", "Sis"], "ad": "Çift tabanlı bakır", "odul": 110, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta'nın sırrını dinle", "soz": [["temel", "Deden borcuni son kuruşuna kadar ödedi. Ben şahidum."], ["deniz", "Neden bunca zaman söylemedin?"], ["temel", "Makbuzu olmadan kim inanur? Kendi elimle çift tabanli bir bakır dövdum, içine sakladi. Sırttaki eski evde durur."]]},
		{"t": "konus", "kim": "cemal", "y": [41.11749, 37.26539], "yazi": "Yokuş için arabayı Cemal'e göster", "soz": [["cemal", "Yokuş mi çıkacak bu? Bi şeyi yok. Freni yok, o kadar."], ["deniz", "Usta!"], ["cemal", "Şaka şaka, yaptum. Ama dikkat et, sabahtan beri siyah bir araba seni sorayi."]]},
		{"t": "git", "araba": true, "hiz": 6.0, "y": DAGEVI, "yazi": "Siyah araba yetişmeden sırttaki eve çık", "not": "Eski ev sessiz. Kapı aralık."},
		{"t": "topla", "y": [[41.1163, 37.2541], [41.1158, 37.2543], [41.1160, 37.2535]], "yazi": "Evin çevresinde bakırı ara", "not": ["Eski bir güğüm. Tabanı tek.", "Bir sini. Altında Temel'in damgası var.", "Çift tabanlı kazan! Ama içi boş..."]}]},
	{"ad": "Yolun ortasında", "odul": 170, "adim": [
		{"t": "konus", "kim": "selim", "y": [41.1157, 37.2538], "yazi": "Siyah arabadaki adamla yüzleş", "soz": [["selim", "Dur, kavga etmeye gelmedim. Kazanı ben de aradım, boştu."], ["deniz", "Karayel için mi arıyorsun?"], ["selim", "Karayel için başladım. Sonra dosyasında babamın imzasını gördüm. Dükkânımızı da aynı oyunla almış."], ["selim", "O dosya bir minibüste. Şimdi yola çıkıyor."]]},
		{"t": "takip", "araba": true, "yol": "dosya", "y": [41.1245, 37.2830], "tur": 3, "renk": "#2a2d33", "v": 10.0, "yazi": "Dosyayı taşıyan minibüsü izle", "not": "Minibüs durdu. Şoför çay içmeye gitti."},
		{"t": "git", "y": [41.1243, 37.2832], "yazi": "Dosyanın fotoğrafını çek", "not": "Otuz iki aile, otuz iki imza. Hepsi aynı gün."},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineye anlat", "soz": [["deniz", "Nine, kazan boştu. Biri bizden önce almış."], ["hacer", "Yaa... Demek almış."], ["deniz", "Neden gülüyorsun?"], ["hacer", "Gülmeyirum, çay sıcak geldi. Hadi, hasat başlayi. Önce fındık."]]},
		{"t": "ver", "kalici": "selim", "not": "Selim artık senin yanında."}]},
	# ---- 5. bölüm
	{"bolum": ["5. BÖLÜM", "Fındık"], "ad": "İmece", "odul": 130, "adim": [
		{"t": "topla", "araba": true, "hiz": 5.0, "y": [MEYDAN, ["Kahve", 41.1262, 37.2860], LIMAN], "yazi": "Hasada gelenleri arabayla topla", "not": ["Dursun bindi. Kemençe de bindi.", "Kahve boşaldı, hepsi geliyor.", "Fadime Kaptan: \"Ağ çekmekten zor mu bu?\""]},
		{"t": "git", "araba": true, "y": BAHCE, "yazi": "Herkesi fındık bahçesine götür", "not": "Dalları eğdiler, sepetler doluyor."},
		{"t": "topla", "y": [[41.1194, 37.2755], [41.1190, 37.2757], [41.1189, 37.2749], [41.1195, 37.2748]], "yazi": "Çuvalları topla", "not": ["Bir çuval.", "İki çuval. Bel gitti.", "Üç çuval. Bulut geliyor.", "Dört çuval! Yağmur damladı."]},
		{"t": "konus", "kim": "fadime", "y": BAHCE, "yazi": "Fadime Kaptan'la konuş", "soz": [["fadime", "Gökyüzünü bilirim: yarım saate bardaktan boşanır. Fındık ıslanırsa para etmez."], ["deniz", "Fabrikaya ben götürürüm."], ["fadime", "Yolu kesmişler Deniz. O yüzden tek gitmeyeceksin."]]}]},
	{"ad": "Konvoy", "odul": 250, "adim": [
		{"t": "yaris", "yol": "findik", "araba": true, "kim": "Karayel'in cipi", "tur": 2, "renk": "#3a4048", "v": 11.0, "y": [[41.1186, 37.2710], [41.1175, 37.2670], FABRIKA], "yazi": "Karayel'in cipinden önce fabrikaya var", "not": ["Balıkçılar arkandan geliyor, kornalar çalıyor!", "Esnaf yolu açtı, geç!", "Fındık kuru teslim edildi. Yağmur şimdi başladı."]},
		{"t": "konus", "kim": "cemal", "y": FABRIKA, "yazi": "Cemal'le konuş", "soz": [["cemal", "Kantar söyledi: hayatumda böyle mahsul görmedum!"], ["deniz", "Borca yeter mi usta?"], ["cemal", "Borç olsaydi yeterdi. Ninen seni çağırayi, yüzü bi tuhaf."]]},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineye git", "soz": [["hacer", "Otur. Şu çeyiz sandığıni aç bakayum."], ["deniz", "Nine... Bu makbuz! Sende miydi?"], ["hacer", "Kazanın tabanindan ben aldum, yirmi sene oldi."], ["deniz", "Neden söylemedin? Aylardır koşuyorum!"], ["hacer", "Söylesem parayla kurtulurdun, dönüp giderdun. Sana para değil, Ünye lazımdı uşağum."]]},
		{"t": "ver", "kalici": "bahce", "not": "Fındık bahçesi senin. Günlük kazancın arttı."}]},
	# ---- 6. bölüm
	{"bolum": ["6. BÖLÜM", "Bütün Ünye"], "ad": "İhale sabahı", "odul": 300, "adim": [
		{"t": "soz", "soz": [["selim", "Deniz! Karayel ihaleyi bu sabaha çektirmiş. Bir saat sonra çarşı satılıyor!"], ["deniz", "Makbuz bende. Belediyeye yetişirim."], ["selim", "Bütün yolları tuttular. Ama senin de yolların var, unutma."]]},
		{"t": "topla", "araba": true, "hiz": 6.0, "sirali": true, "y": [[41.1262, 37.2850], [41.1245, 37.2885], [41.1280, 37.2893], [41.1302, 37.2884]], "yazi": "Dostlarının açtığı yoldan geç", "not": ["Cemal çekiciyi yola çekti: \"Bi şey yok, geç!\"", "Selim peşindekileri üstüne çekti.", "Balıkçılar kornaya bastı, yol açıldı!", "Dursun yolun ortasında kemençe çalıyor. Kimse geçemiyor, sen hariç."]},
		{"t": "git", "y": BELEDIYE, "hiz": 3.0, "yazi": "Son metreler yaya: belediyeye koş", "not": "Kapı açıldı. Herkes sana bakıyor."},
		{"t": "konus", "kim": "rifat", "y": BELEDIYE, "yazi": "Rıfat Karayel'le yüzleş", "soz": [["rifat", "Geç kaldın Deniz. İmzalar atılıyor."], ["deniz", "Dedemin makbuzu. Bu da otuz iki ailenin dosyası. Hepsi aynı gün, aynı kalem."], ["rifat", "... Bunu kimden aldın?"], ["deniz", "Bir ninenin çeyiz sandığından. Siz Ünye'yi tapu sanıyorsunuz Rıfat Bey. Ünye, çay parasını kimin ödediğidir."], ["rifat", "Satış durdu. Tebrik ederim. Deden de böyle bakardı."]]}]},
	{"ad": "Gün batımı", "odul": 500, "adim": [
		{"t": "konus", "kim": "hacer", "y": [41.1315, 37.2882], "yazi": "Ninen sahilde bekliyor", "soz": [["hacer", "Gördun mi, Karayel çarşıda çayıni kendi ödemiş bugün. Yanına oturan olmamış."], ["deniz", "Ona da bir çay götürsek mi nine?"], ["hacer", "Yarın. Bugün biraz düşünsün."]]},
		{"t": "git", "y": ISKELE, "tam": true, "yazi": "İskelenin ucuna yürü", "not": "Deniz kokusu, uzakta bir kemençe. Ünye yerinde duruyor."},
		{"t": "soz", "soz": [["dursun", "Deniz! Kemençem nerede, gördun mi?"], ["deniz", "Dursun... Elinde."], ["hacer", "Hadi uşağum, çay soğuyor. Bu sefer gitmek yok, değil mi?"], ["deniz", "Yok nine. Ben geldim."]]}]}]
