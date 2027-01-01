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
const SANAYI := [41.11749, 37.26539]
const ESKI_SIRA := ["Nineni bekletme", "Çekiç sesi", "Dursun'un kemençesi", "Dede yadigârı", "Karayel", "Kaptan", "Kaybolan kasalar", "Kasalar geri", "Çay parası", "Kemençe yine kayıp", "Sahil yarışı", "Horon gecesi", "Çift tabanlı bakır", "Yolun ortasında", "İmece", "Konvoy", "İhale sabahı", "Gün batımı"] # görev sayısı 18 iken sırayla kaydedilen oyunlar için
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
	{"ad": "Tavında", "odul": 60, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta'nın tezgâhına geç", "soz": [["temel", "Gel uşağum. Bakır insan gibidur, tavında döveceksun. Soğukken vurursan çatlar."], ["deniz", "Kaç kere vuracağım usta?"], ["temel", "Saymayacaksun, dinleyeceksun. Halka çekicun ucuna gelince vur."]]},
		{"t": "ritim", "y": ARASTA, "kim": "temel", "hedef": 8, "yazi": "Çekici sesine göre vur", "not": "İlk bakırını dövdün. Yamuk ama senin."},
		{"t": "soz", "soz": [["temel", "Hmm. Deden ilkini bundan kötü dövmişti."], ["deniz", "Gerçekten mi?"], ["temel", "Yok. Ama moralun bozulmasun dedum."]]}]},
	{"ad": "Dursun'un kemençesi", "odul": 70, "adim": [
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Meydanda Dursun'la buluş", "soz": [["dursun", "Deniz! On yıl oldi da! Sarılırdum ama acelem var, kemençem iskelede kaldi."], ["dursun", "Düğün yarım saate başlayi. Kemençesiz gidersem gelin beni horon diye teper!"], ["deniz", "Dur, ben koşarım."]]},
		{"t": "git", "y": [41.13172, 37.28903], "tam": true, "hiz": 3.1, "yazi": "İskelenin ucundaki kemençeyi al", "not": "Kemençe sende. Islanmamış, şükür."},
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "hiz": 3.1, "yazi": "Kemençeyi Dursun'a yetiştir", "soz": [["dursun", "Yetiştun! Sen koşmadun, uçtun uçtun!"], ["dursun", "Dedenun eski arabasi Cemal'in tamirhanesinde duruyi, biliyi misun? Sanayide. Git bak, belki çalışur."]]}]},
	{"ad": "Dede yadigârı", "odul": 0, "adim": [
		{"t": "konus", "kim": "cemal", "y": SANAYI, "yazi": "Sanayide Tornacı Cemal'i bul. Uzaksa dolmuşa bin", "soz": [["cemal", "Kaptanoğlu'nun arabasi mi? Bi şeyi yok. Motoru, aküsü, bi de tekeri eksik, o kadar."], ["deniz", "Geriye ne kalıyor ki usta?"], ["cemal", "Kaput sağlam! Parçalar sanayide dağınık. Topla gel, gerisi bende."]]},
		{"t": "topla", "y": [[41.1180, 37.2646], [41.1169, 37.2661], [41.1178, 37.2666]], "yazi": "Sanayideki parçaları topla", "not": ["Akü bulundu.", "Teker bulundu. Yuvarlanarak geldi.", "Karbüratör bulundu."]},
		{"t": "konus", "kim": "cemal", "y": SANAYI, "yazi": "Parçaları Cemal'e götür", "soz": [["cemal", "Ver bakayum... Şuni sıktım, buna vurdum... Çalıştı! Dedum ya, bi şeyi yok."], ["deniz", "Borcum ne kadar?"], ["cemal", "Deden bana bu dükkâni açarken para mi sordi? Anahtar senin. Yavaş sür, freni huyludur."]]},
		{"t": "ver", "araba": true, "not": "Dedenin arabası artık senin. Yanına git ve bin."}]},
	{"ad": "Huylu fren", "odul": 70, "adim": [
		{"t": "konus", "kim": "cemal", "y": SANAYI, "yazi": "Cemal freni deneyecek, yanına git", "soz": [["cemal", "Bu arabanun freni huyludur. Sert basarsan küser."], ["deniz", "Nasıl alışacağım?"], ["cemal", "Koltuğa bir tepsi yumurta koydum. Kırılan senden, kalan benden."]]},
		{"t": "git", "araba": true, "denge": "Yumurtalar", "y": [41.1262, 37.2860], "yazi": "Yumurtaları kırmadan kahveye götür. Yumuşak sür", "not": "Kahveci: \"Hepsi sağlam! Cemal bunu duyunca inanmaz.\""},
		{"t": "soz", "soz": [["cemal", "Kaç tane kirildi?"], ["deniz", "Hiç."], ["cemal", "Bi şey diyeceğum ama şoför olmuşsun demekten korkayirum."]]}]},
	{"ad": "Camın arkası", "odul": 60, "adim": [
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineye dedenin dükkânını sor", "soz": [["hacer", "Dükkânın anahtari bende değil, kapisi da on yıldur kapali."], ["deniz", "İçinde ne var nine?"], ["hacer", "Camdan bak. Deden giderken masasıni nasıl bıraktiysa öyle duruyi. Bir de resmini çek, gözüm görmeyi artık."]]},
		{"t": "foto", "y": [41.12985, 37.28603], "yazi": "Dükkânın camından içerinin resmini çek", "not": "Masada bir defter, duvarda fındık bahçesinin eski resmi."},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Resmi nineye göster", "soz": [["hacer", "Defteri açık kalmiş... Son yaziyi okuyabiliyi misun?"], ["deniz", "\"Borç bitti\" yazıyor. Altında bir tarih var."], ["hacer", "Kapat uşağum, kapat. Sonra bakarız."]]}]},
	{"ad": "Karayel", "odul": 150, "adim": [
		{"t": "git", "y": ARASTA, "araba": true, "hiz": 6.0, "yazi": "Arabayla arastaya dön. Temel Usta acele çağırdı", "not": "Dükkânın kapısında bir kâğıt var."},
		{"t": "konus", "kim": "rifat", "y": [41.12985, 37.28603], "yazi": "Dükkânın önündeki adamla konuş", "soz": [["rifat", "Hoş geldin Deniz. Rıfat Karayel. Dedeni severdim, borcunu da severim."], ["deniz", "Ne borcu? Dedemin kimseye borcu yoktu."], ["rifat", "Kâğıt öyle demiyor. Fındık hasadına kadar süren var. Sonra dükkân da bahçe de Karayel Yapı'nın."], ["rifat", "Üzülme. Ünye küçük yer, sana da bir iş buluruz."]]},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineye sor: bu borç gerçek mi?", "soz": [["hacer", "Karayel esti diye ev yıkılmaz uşağum."], ["deniz", "Nine, o borç gerçek mi?"], ["hacer", "Deden borcuni ödemeden uyumazdi. Ama kâğıdi nerede, onu bir Temel bilur, bir de Allah."], ["deniz", "O zaman hasada kadar hem para bulacağım hem o kâğıdı."], ["hacer", "Hah şöyle! Yarın limana in, Fadime Kaptan adam arayi. Ama önce ye."]]}]},
	{"bolum": ["2. BÖLÜM", "Hamsi"], "ad": "Kaptan", "odul": 90, "adim": [
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Sahilde Fadime Kaptan'ı bul", "soz": [["fadime", "Hacer Teyze'nin torunu sensin demek. Deniz tutar mı seni, Deniz?"], ["deniz", "Adım Deniz ama karada daha iyiyim kaptan."], ["fadime", "İyi ya, bana da karada biri lazım. Hamsi beklemez: buzu eriyene kadar üç lokanta."]]},
		{"t": "topla", "araba": true, "hiz": 4.6, "y": [["Lokanta", 41.1303, 37.2864], ["Lokanta", 41.1262, 37.2872], ["Lokanta", 41.1235, 37.2850]], "yazi": "Hamsiyi buzu erimeden dağıt", "not": ["Aşçı: \"Bu hamsi hâlâ oynuyor be!\"", "Aşçı: \"Tavayı ısıt, hamsi geldi!\"", "Aşçı: \"Vaktinde geldin, eyvallah.\""]},
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Fadime Kaptan'a haber ver", "soz": [["fadime", "Üçü de aradı, memnunlar. Ama kasalar eksik çıkmış."], ["deniz", "Ben eksiksiz bıraktım kaptan."], ["fadime", "Biliyorum. Bir haftadır kasa kayboluyor. Hırsız karada, ben denizdeyim."]]}]},
	{"ad": "Seher ağı", "odul": 90, "saat": 6.2, "adim": [
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Gün doğmadan Fadime Kaptan'a yardıma git", "soz": [["fadime", "Uykunu al da gel demiştim."], ["deniz", "Aldım kaptan, yanımda getirdim."], ["fadime", "Ağ doldu. Çok asılırsan yırtılır, bırakırsan hamsi kaçar. Ortasını bul."]]},
		{"t": "tut", "y": LIMAN, "kim": "fadime", "hedef": 9.0, "yazi": "Ağı kıyıya çek", "not": "Ağ kıyıda. Gümüş gibi hamsi."},
		{"t": "soz", "soz": [["fadime", "Elin yandı mı?"], ["deniz", "Biraz."], ["fadime", "Geçer. Geçmezse denizci olursun."]]}]},
	{"ad": "Eksik kantar", "odul": 90, "adim": [
		{"t": "git", "y": [41.1309, 37.2882], "yazi": "Balıkçıların kantarına bak", "not": "Defterde otuz kasa yazıyor. Yerde yirmi yedi kasa var."},
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Kaptana kasayı kimin son gördüğünü söyle", "soz": [["fadime", "Ahmet \"kantardaydı\" diyor. Yusuf \"buzhaneye gitti\" diyor. Salih \"minibüse yüklendi\" diyor. Buzhane bu sabah kapalıydı."], ["?", [["Yusuf yanılıyor. Kasa minibüsle gitmiş.", true, "fadime", "Aferin. Buzhane kapalıysa kasa oraya gidemez. Demek bir minibüs var."], ["Ahmet saklıyor.", false, "fadime", "Ahmet kantarın başından ayrılmadı, herkes gördü. Bir daha düşün."], ["Salih uyduruyor.", false, "fadime", "Salih yalan söyleyemez, yüzü kızarır. Kızarmadı."]]], ["deniz", "O minibüsü bulacağım."]]}]},
	{"ad": "Kaybolan kasalar", "odul": 110, "adim": [
		{"t": "topla", "y": [[41.1318, 37.2876], [41.1309, 37.2882], [41.1300, 37.2884]], "yazi": "Sahilde iz ara", "not": ["Islak tekerlek izi. Buz suyu damlamış.", "Boş bir hamsi kasası. Mühür kırık.", "Bir fiş: aynı minibüs her sabah buradan geçiyor."]},
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Meydanda Dursun'a sor", "soz": [["dursun", "Beyaz minibüs mi? Her gün bu saatte sahilden çıkayi, kemençe çalarken önümden geçeyi."], ["deniz", "Nereye gidiyor?"], ["dursun", "Ben notaya bakarum, plakaya bakmam! Ama peşine düşersen çok yaklaşma, ürker."]]},
		{"t": "takip", "araba": true, "yol": "hamsi", "y": DEPO, "tur": 3, "renk": "#eef0ee", "v": 9.0, "yazi": "Beyaz minibüsü takip et", "not": "Minibüs bir deponun kapısında durdu: Karayel Yapı."},
		{"t": "soz", "soz": [["deniz", "Kaptan, kasalar Karayel'in deposunda."], ["fadime", "Demek önce malımı eksilt, sonra borç ver... Tanıdık geldi mi Deniz?"], ["deniz", "Dedemin borcu da böyle başladıysa..."]]}]},
	{"ad": "Depo bekçisi", "odul": 120, "adim": [
		{"t": "git", "araba": true, "y": DEPO, "yazi": "Karayel'in deposunun yanına park et", "not": "Kapıda iki adam dolaşıyor. Yaya yaklaşmak daha iyi."},
		{"t": "gizli", "y": [[41.1166, 37.2668], [41.1165, 37.2661]], "yazi": "Görünmeden kasaların yerini bul", "not": ["Kasalar duvarın dibinde, üstünde Fadime'nin mührü.", "Arka kapı. Genç bir adam tek başına oturmuş, canı sıkkın."]},
		{"t": "soz", "soz": [["deniz", "Kaptan, kasaların yerini buldum. Bir de genç biri vardı, hiç onlara benzemiyordu."], ["fadime", "Selim'dir o. Babası iyi adamdı. Aklında tut, yarın lazım olur."]]}]},
	{"ad": "Kasalar geri", "odul": 140, "adim": [
		{"t": "topla", "y": [[41.1166, 37.2668], [41.1167, 37.2675], [41.1165, 37.2661]], "yazi": "Deponun çevresindeki kasaları al", "not": ["Birinci kasa sende. Kimse görmedi.", "İkinci kasa sende. Bir köpek baktı, sustu.", "Üçüncü kasa sende. Kapı açıldı, arabaya koş!"]},
		{"t": "git", "araba": true, "hiz": 7.0, "y": LIMAN, "yazi": "Kasaları sahile yetiştir, peşindeler", "not": "Kasalar yerine döndü."},
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Fadime Kaptan'la konuş", "soz": [["fadime", "Kasanın hatırı kırk yıl. Başın sıkışırsa bir korna çal, bütün balıkçılar gelir."]]},
		{"t": "ver", "kalici": "balikci", "not": "Balıkçılar artık senin yanında."}]},
	{"ad": "Hamsili pide", "odul": 90, "hava": "yagmur", "adim": [
		{"t": "git", "y": ["Fırın", 41.1305, 37.2860], "yazi": "Fırından hamsili pideleri al", "not": "Fırıncı: \"Üstünü örttüm ama koşma, kayarsın.\""},
		{"t": "git", "denge": "Pideler", "y": LIMAN, "yazi": "Pideleri devirmeden limana götür. Koşma", "not": "Pideler sıcak, balıkçılar aç."},
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Fadime Kaptan'la otur", "soz": [["fadime", "Yağmurda pide, yanında çay. Denizden sonra en güzel şey."], ["deniz", "Karayel'e borcun var mı kaptan?"], ["fadime", "Herkesin var Deniz. Kimse nasıl olduğunu hatırlamıyor."]]}]},
	{"ad": "Islak senet", "odul": 90, "adim": [
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Fadime Kaptan borç kâğıdını bulmuş", "soz": [["fadime", "Teknenin dolabından çıktı. Islanmış, ama yazı duruyor. Kurusun diye taşın üstüne koydum."], ["deniz", "Resmini çekeyim, kaybolmasın."]]},
		{"t": "foto", "y": [41.1318, 37.2876], "yazi": "Islak senedin resmini çek", "not": "Tarih tanıdık: dedenin defterindeki günle aynı."},
		{"t": "soz", "soz": [["deniz", "Dedemin defterinde o gün \"borç bitti\" yazıyordu. Aynı gün sana borç yazılmış."], ["fadime", "O gün denizdeydim ben. Nasıl imza atmışım?"]]}]},
	{"ad": "Poyraz", "odul": 130, "hava": "yagmur", "adim": [
		{"t": "git", "y": LIMAN, "hiz": 3.0, "yazi": "Fırtına çıktı, tekne bağlarını koparıyor. Koş", "not": "Halatın ucu sende."},
		{"t": "tut", "y": LIMAN, "kim": "fadime", "hedef": 12.0, "zor": 1.25, "yazi": "Tekneyi halatla kıyıya al", "not": "Tekne bağlandı. Ellerin titriyor."},
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Fadime Kaptan'la konuş", "soz": [["fadime", "Bu tekne babamındı. Bugün iki kişiyle döndü eve."], ["deniz", "Karayel bunu neden yapıyor kaptan?"], ["fadime", "Çarşıyı istiyor. Tek tek borçlandırıp tek tek alacak. Sıra esnafta. Arastaya bak."]]}]},
	{"bolum": ["3. BÖLÜM", "Çarşı"], "ad": "Çay parası", "odul": 100, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Arastada Temel Usta'yla konuş", "soz": [["temel", "Karayel esnafa kâğıt dağıtmış. \"Satana peşin para\" diyi."], ["deniz", "Satan var mı?"], ["temel", "Korkan var. Korkanın çayıni içeceksun. Bizde çay içilmeden laf söylenmez."]]},
		{"t": "topla", "y": [["Kahve", 41.1296, 37.2869], ["Kuyumcu", 41.1292, 37.2865], ["Fırın", 41.1305, 37.2860], ["Lokanta", 41.1303, 37.2864]], "yazi": "Esnafı gez, çayını iç", "not": ["Kahveci: \"Sen satma dersen satmam.\"", "Kuyumcu: \"Kırk yıllık tezgâh... Peki, bekleyeyim.\"", "Fırıncı: \"Hamurum mayalı, bir yere gitmem.\"", "Lokantacı: \"Dört çay mı içtin? Gözün açıldı senin.\""]},
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta'ya dön", "soz": [["temel", "Aferum. Şimdi bunlari bir araya getirecek bir gece lazım."], ["deniz", "Nasıl bir gece?"], ["temel", "Ünyeli ne zaman bir araya gelur? Horonda! Dursun'u bul."]]}]},
	{"ad": "Kırk yıllık tezgâh", "odul": 100, "adim": [
		{"t": "konus", "kim": "kuyumcu", "y": [41.1292, 37.2865], "yazi": "Satmaya niyetlenen kuyumcuyla konuş", "soz": [["kuyumcu", "Evlat, yoruldum. Peşin para veriyor. İmzalayıp gideceğim."], ["?", [["Tezgâhın başında kimi yetiştirdin usta?", true, "kuyumcu", "Kırk çırak... Yarısı bu çarşıda. Ben gidersem onlar da gider, değil mi?"], ["Karayel sana az veriyor.", false, "kuyumcu", "Fazlasını verse satacak mıyım? Mesele para değil evlat."], ["Satarsan pişman olursun!", false, "kuyumcu", "Bana parmak sallama. Babam bile sallamadı."]]], ["kuyumcu", "Bekleyeyim bakalım. Ama kiminle bekleyeceğimi bileyim."], ["deniz", "Hepimizle."]]},
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta'ya haber ver", "soz": [["temel", "Kuyumcu imzalamadi ha? Ne dedun da caydi?"], ["deniz", "Ben bir şey demedim, sordum."], ["temel", "Hah. Ustalık budur."]]}]},
	{"ad": "Kalay", "odul": 100, "adim": [
		{"t": "topla", "y": [["Lokanta", 41.1303, 37.2864], ["Kahve", 41.1296, 37.2869]], "yazi": "Kalaylanacak kazanları topla", "not": ["Lokantadan kapkara bir kazan.", "Kahveden iki güğüm. Biri delik."]},
		{"t": "ritim", "y": ARASTA, "kim": "temel", "hedef": 10, "zor": 1.15, "yazi": "Temel Usta'nın temposuna uy", "not": "Kazan ayna gibi oldu."},
		{"t": "soz", "soz": [["temel", "Bak, yüzüni göriyi misun içinde?"], ["deniz", "Görüyorum. Yorgun biri var."], ["temel", "O yorgun değil. O çalışmiş."]]}]},
	{"ad": "Kemençe yine kayıp", "odul": 110, "adim": [
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Dursun'u bul", "soz": [["dursun", "Deniz... Kızma ama... Kemençe yok."], ["deniz", "Yine mi Dursun!"], ["dursun", "Ya kahvede, ya kütüphanede, ya da berberde. Kütüphaneye niye gittum, onu da hatırlamayirum."]]},
		{"t": "topla", "hiz": 2.5, "y": [["Kahve", 41.1287, 37.2872], [41.12837, 37.28782], ["Berber", 41.1297, 37.2864]], "yazi": "Kemençeyi ara", "not": ["Kahveci: \"Burada çaldı, çayını da ödemedi.\"", "Kütüphaneci: \"Şşş! Burada çalmaya kalktı, çıkardık.\"", "Berber: \"Aha burada! Sakalı yarım kaçtı.\""]},
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Kemençeyi Dursun'a ver", "soz": [["dursun", "Oy benum canum kemençem! Sana da teşekkür ederum tabi."], ["dursun", "Bu arada Karayel'in şoförü Selim seni sorayi. \"Dedesinin teneke arabasi beni geçemez\" demiş."], ["deniz", "Teneke mi? Nerede bu Selim?"]]}]},
	{"ad": "El dokuması", "odul": 90, "hava": "yagmur", "adim": [
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Ninenin dokuduğu örtüleri al", "soz": [["hacer", "Bunlari gece gündüz dokudum. Horon gecesinde masalara serilecek."], ["deniz", "Dışarısı çamur nine."], ["hacer", "O yüzden sana vereyirum. Koşarsan etegi yere değer, sonra sen yıkarsun."]]},
		{"t": "git", "denge": "Örtüler", "y": ARASTA, "yazi": "Örtüleri çamura değdirmeden çarşıya indir. Koşma", "not": "Örtüler tertemiz. Arasta düğün evi gibi oldu."}]},
	{"ad": "Sahil yarışı", "odul": 180, "adim": [
		{"t": "konus", "kim": "selim", "y": [41.1275, 37.2892], "yazi": "Selim'le konuş", "soz": [["selim", "Demek geldin. Otogara ilk varan haklıdır, var mısın?"], ["deniz", "Kazanırsam ne olacak?"], ["selim", "Horon gecesinde çarşıda kimseyi rahatsız etmeyeceğiz. Söz."]]},
		{"t": "yaris", "yol": "sahil", "araba": true, "kim": "Selim", "tur": 4, "renk": "#1b1c20", "v": 13.0, "y": [[41.12219, 37.29642], [41.11915, 37.30358], OTOGAR], "yazi": "Otogara Selim'den önce var", "not": ["Devam, sahil boyunca!", "Son düzlük!", "Kazandın! Teneke araba konuştu."]},
		{"t": "soz", "soz": [["selim", "Helal olsun. Babam olsa o da seni alkışlardı."], ["deniz", "Baban ne iş yapar?"], ["selim", "Eskiden dükkânı vardı. Eskiden... Neyse. Söz sözdür."]]}]},
	{"ad": "Ayak provası", "odul": 100, "adim": [
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Dursun sana horon öğretecek", "soz": [["dursun", "Horonda üç şey lazımdur: diz, omuz, bir de utanmamak."], ["deniz", "İkisi bende yok."], ["dursun", "Hangi ikisi olduğuni ayakların söyler. Başla!"]]},
		{"t": "ritim", "y": MEYDAN, "kim": "dursun", "hedef": 12, "zor": 1.3, "yazi": "Kemençeye ayak uydur", "not": "Sol ayağın sonunda seninle barıştı."},
		{"t": "soz", "soz": [["dursun", "Olacak bu iş. Yarın düşersen de beraber düşerız, kimse anlamaz."]]}]},
	{"ad": "Aynı kalem", "odul": 120, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta'ya senetleri sor", "soz": [["temel", "Üç esnafın senedini istedum, üçü de verdi. Dükkânlarınun önüne astılar."], ["deniz", "Resimlerini çekip yan yana koyarım."]]},
		{"t": "foto", "y": [41.1296, 37.2869], "yazi": "Kahvenin senedini çek", "not": "Birinci senet. Mavi kalem, sola yatık yazı."},
		{"t": "foto", "y": [41.1292, 37.2865], "yazi": "Kuyumcunun senedini çek", "not": "İkinci senet. Aynı mavi, aynı yatık yazı."},
		{"t": "foto", "y": [41.1297, 37.2864], "yazi": "Berberin senedini çek", "not": "Üçüncü senet. Tarih bir, kalem bir."},
		{"t": "soz", "soz": [["deniz", "Üçünü de aynı gün, aynı kişi yazmış usta."], ["temel", "Esnaf imzasıni kendi atar. Bunlari kim attiysa çarşıdan değildur."]]}]},
	{"ad": "Karayel'in çayı", "odul": 110, "adim": [
		{"t": "konus", "kim": "rifat", "y": [41.1311, 37.2872], "yazi": "Rıfat Karayel seni çaya çağırdı", "soz": [["rifat", "Otur Deniz. Seni beğeniyorum. Borcunu sileyim."], ["deniz", "Karşılığında?"], ["rifat", "Kuyumcu seni dinliyor. Satmasını söyle, o kadar."], ["?", [["Dedem olsa ne derdi, onu düşünüyorum.", true, "rifat", "Deden inatçı adamdı. Sen akıllısın sanmıştım."], ["Çayın parasını ben öderim.", true, "rifat", "Gururlu. Gurur pahalı şeydir Deniz."]]], ["rifat", "Hasada az kaldı. Gün sayıyorum."]]},
		{"t": "konus", "kim": "kuyumcu", "y": [41.1292, 37.2865], "yazi": "Kuyumcuya olanı anlat", "soz": [["kuyumcu", "Sana ne teklif ettiğini biliyorum. Bana da seninkini söyledi."], ["deniz", "Neden gelip sormadın?"], ["kuyumcu", "Gelirsin diye bekledim. Geldin."]]}]},
	{"ad": "Davetiye", "odul": 120, "saat": 20.5, "adim": [
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Dursun'dan davetiyeleri al", "soz": [["dursun", "Karayel'in adamlari davetiyeleri topluyi, gece bitsun diye. Sen kapılara bırak, görünme."], ["deniz", "Sen neden gelmiyorsun?"], ["dursun", "Ben sessiz yürüyemeyirum, içimden kemençe çalayi."]]},
		{"t": "gizli", "y": [[41.1303, 37.2864], [41.1296, 37.2869], [41.1305, 37.2860]], "yazi": "Davetiyeleri görünmeden kapılara bırak", "not": ["Birinci kapı tamam.", "İkinci kapı. Perde oynadı, biri gülümsedi.", "Üçüncü kapı. Yarın herkes meydanda."]}]},
	{"ad": "Horon gecesi", "odul": 200, "saat": 20.5, "adim": [
		{"t": "topla", "y": [["Fırın", 41.1305, 37.2860], ["Kahve", 41.1296, 37.2869], [41.1306, 37.2861]], "yazi": "Gecenin hazırlığını yap", "not": ["Pide tamam, üstü çörek otlu.", "Yüz bardak çay tamam.", "Işıklar asıldı."]},
		{"t": "git", "y": MEYDAN, "yazi": "Meydana gel, horon başlıyor", "not": "Kol kola girildi. Dursun yayı çekti."},
		{"t": "ritim", "y": MEYDAN, "kim": "dursun", "hedef": 14, "zor": 1.35, "yazi": "Horona katıl, kemençeye ayak uydur", "not": "Bütün meydan aynı anda vurdu ayağını!"},
		{"t": "konus", "kim": "temel", "y": MEYDAN, "yazi": "Temel Usta bir şey söyleyecek", "soz": [["temel", "Ey ahali! Bu çarşı babamızdan kaldi. Satilur mi?"], ["dursun", "SATILMAZ!"], ["temel", "Duydun mi Deniz? Şimdi vakti geldi. Yarın yanıma gel, sana dedenin sırrıni diyeceğum."]]},
		{"t": "ver", "kalici": "dukkan", "not": "Dedenin dükkânı açıldı! Artık her gün sana kazanç getirecek."}]},
	{"bolum": ["4. BÖLÜM", "Sis"], "ad": "Çekiç sustu", "odul": 100, "hava": "sis", "adim": [
		{"t": "git", "y": ARASTA, "yazi": "Arastadan çekiç sesi gelmiyor. Git bak", "not": "Dükkân açık, ocak sıcak. Temel Usta yok."},
		{"t": "konus", "kim": "kuyumcu", "y": [41.1292, 37.2865], "yazi": "Kuyumcuya sor", "soz": [["kuyumcu", "Sabah erkenden çıktı. Elinde ekmek vardı, iki somun. Bir de eski bir fotoğraf."], ["?", [["İki somun ekmek: birini görmeye gitmiş.", true, "kuyumcu", "Doğru. Kendine hep yarım alır. Deniz kenarında oturur öyle günlerde."], ["Kaçmış olabilir mi?", false, "kuyumcu", "Temel mi? Ocağı yanar bırakıp kaçmaz o."], ["Karayel mi götürdü?", false, "kuyumcu", "Ekmek alıp mı götürülür insan? Sakin ol."]]]]},
		{"t": "konus", "kim": "temel", "y": ISKELE, "yazi": "Deniz kenarında Temel Usta'yı ara", "soz": [["temel", "Buldun demek. Bu somun dedenun hakkidur, her sene bugün martilara veririz."], ["deniz", "Merak ettik usta."], ["temel", "Susmaktan yoruldum uşağum. Yarın gel, sana bir şey diyeceğum. Yirmi senedur taşırum."]]}]},
	{"ad": "Yayladan inen", "odul": 120, "hava": "sis", "adim": [
		{"t": "konus", "kim": "komsu", "y": DAGEVI, "yazi": "Sırttaki eski komşuyu bul", "soz": [["komsu", "Kaptanoğlu'nun torunu! Borcun ödendiğini ben gördüm, paranın sayıldığı masada oturuyordum."], ["deniz", "Bunu herkese anlatır mısın?"], ["komsu", "Anlatırım. Ama peynir küplerimi bırakmam. Onlar da gelecek."]]},
		{"t": "git", "araba": true, "denge": "Peynir küpleri", "y": [41.1262, 37.2860], "yazi": "Komşuyu ve küpleri sarsmadan indir", "not": "Küpler sağlam. Komşu: \"Deden de böyle yavaş sürerdi.\""},
		{"t": "soz", "soz": [["komsu", "Ödeme günü bir kâtip vardı, makbuzu o yazdı. Adı aklımda değil, ama sol elle yazardı."], ["deniz", "Karayel'in senetleri sola yatık yazı..."], ["komsu", "Onunki sağa yatıktı. O namuslu adamdı."]]}]},
	{"ad": "Bakırın sesi", "odul": 110, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta çift tabanı öğretecek", "soz": [["temel", "Çift tabanli kazan gözle belli olmaz. Vurursun, sesi geç döner."], ["deniz", "Hepsi aynı ses."], ["temel", "Değildur. Kulağıni aç, acele etme."]]},
		{"t": "ritim", "y": ARASTA, "kim": "temel", "hedef": 8, "zor": 1.35, "yazi": "Sesin döndüğü anda vur", "not": "Artık çift tabanın sesini tanıyorsun."}]},
	{"ad": "Çift tabanlı bakır", "odul": 110, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta'nın sırrını dinle", "soz": [["temel", "Deden borcuni son kuruşuna kadar ödedi. Ben şahidum."], ["deniz", "Neden bunca zaman söylemedin?"], ["temel", "Makbuzu olmadan kim inanur? Kendi elimle çift tabanli bir bakır dövdum, içine sakladi. Sırttaki eski evde durur."]]},
		{"t": "konus", "kim": "cemal", "y": SANAYI, "yazi": "Yokuş için arabayı Cemal'e göster", "soz": [["cemal", "Yokuş mi çıkacak bu? Bi şeyi yok. Freni yok, o kadar."], ["deniz", "Usta!"], ["cemal", "Şaka şaka, yaptum. Ama dikkat et, sabahtan beri siyah bir araba seni sorayi."]]},
		{"t": "git", "araba": true, "hiz": 6.0, "y": DAGEVI, "yazi": "Siyah araba yetişmeden sırttaki eve çık", "not": "Eski ev sessiz. Kapı aralık."},
		{"t": "topla", "y": [[41.1163, 37.2541], [41.1158, 37.2543], [41.1160, 37.2535]], "yazi": "Evin çevresinde bakırı ara", "not": ["Eski bir güğüm. Tabanı tek.", "Bir sini. Altında Temel'in damgası var.", "Çift tabanlı kazan! Ama içi boş..."]}]},
	{"ad": "Yolun ortasında", "odul": 170, "adim": [
		{"t": "konus", "kim": "selim", "y": [41.1157, 37.2538], "yazi": "Siyah arabadaki adamla yüzleş", "soz": [["selim", "Dur, kavga etmeye gelmedim. Kazanı ben de aradım, boştu."], ["deniz", "Karayel için mi arıyorsun?"], ["selim", "Karayel için başladım. Sonra dosyasında babamın imzasını gördüm. Dükkânımızı da aynı oyunla almış."], ["selim", "O dosya bir minibüste. Şimdi yola çıkıyor."]]},
		{"t": "takip", "araba": true, "yol": "dosya", "y": [41.1245, 37.2830], "tur": 3, "renk": "#2a2d33", "v": 10.0, "yazi": "Dosyayı taşıyan minibüsü izle", "not": "Minibüs durdu. Şoför çay içmeye gitti."},
		{"t": "git", "y": [41.1243, 37.2832], "yazi": "Dosyanın fotoğrafını çek", "not": "Otuz iki aile, otuz iki imza. Hepsi aynı gün."},
		{"t": "ver", "kalici": "selim", "not": "Selim artık senin yanında."}]},
	{"ad": "Otuz iki kapı", "odul": 140, "adim": [
		{"t": "konus", "kim": "selim", "y": [41.1275, 37.2892], "yazi": "Selim'le aileleri paylaş", "soz": [["selim", "Otuz iki aile. Otuzuyla ben konuşurum. İkisi bana güvenmiyor, haklılar."], ["deniz", "Onlar bende."]]},
		{"t": "konus", "kim": "komsu", "y": [41.1262, 37.2860], "yazi": "Kahvedeki amcayı konuşmaya ikna et", "soz": [["komsu", "Ben korkmam evlat, ama oğlum onun yanında çalışıyor. İşinden olur."], ["?", [["Adını yazmayız. Yalnız kâğıdın dursun.", true, "komsu", "Kâğıt konuşsun, ben susayım. Olur."], ["Oğlun başka iş bulur.", false, "komsu", "Kolay mı sandın? Sen hiç çocuk büyüttün mü?"]]]]},
		{"t": "konus", "kim": "kuyumcu", "y": [41.1292, 37.2865], "yazi": "Kuyumcunun kardeşini sor", "soz": [["kuyumcu", "Kardeşim utanıyor. \"Kandırıldım demek zor\" diyor."], ["?", [["Otuz iki kişi kandırıldı. Yalnız değil.", true, "kuyumcu", "Otuz iki mi? Bunu duyunca gelir. Yalnız sanıyordu."], ["Utanacak ne var?", false, "kuyumcu", "Sana kolay. O her gece aynı şeyi düşünüyor."]]]]}]},
	{"ad": "Babamın tabelası", "odul": 110, "adim": [
		{"t": "konus", "kim": "selim", "y": [41.1303, 37.2864], "yazi": "Selim bir şey göstermek istiyor", "soz": [["selim", "Şu yeni tabelanın altında bizimki duruyor. Yağmurdan sonra boyası akınca harfler çıkıyor."], ["deniz", "Resmini çekeyim."], ["selim", "Çabuk. Yarın üstünü kapatacaklar."]]},
		{"t": "foto", "y": [41.1297, 37.2864], "hiz": 2.6, "yazi": "Eski tabelayı kaybolmadan çek", "not": "Soluk harfler: Selim'in babasının adı."},
		{"t": "soz", "soz": [["selim", "Küçükken harçlığımı oradan alırdım. Sonra o dükkânı alanın şoförü oldum. Bilmeden."], ["deniz", "Artık biliyorsun."], ["selim", "Artık biliyorum."]]}]},
	{"ad": "Sisin içinde", "odul": 150, "hava": "sis", "adim": [
		{"t": "konus", "kim": "selim", "y": [41.1172, 37.2660], "yazi": "Sanayide Selim'le buluş", "soz": [["selim", "Damgayı depoda tutuyor. Her sabah boş kâğıda basıp deniyorlar. O kâğıtlardan biri lazım."], ["deniz", "Bekçiler?"], ["selim", "Sis var. Arkalarından geç, yüzlerine çıkma."]]},
		{"t": "gizli", "y": [[41.1167, 37.2675], [41.1166, 37.2668], [41.1165, 37.2661]], "yazi": "Sisin içinde damgalı kâğıdı bul", "not": ["Çöp kutusu boş.", "Yırtık bir zarf. İçinde bir şey yok.", "İşte! Boş kâğıda basılmış bir damga."]},
		{"t": "soz", "soz": [["deniz", "Kenarında bir çentik var. Damga kırık."], ["selim", "Gerçeği kırık değildi. Babam anlatırdı."]]}]},
	{"ad": "Odun ateşi", "odul": 110, "adim": [
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nine çaya çağırıyor", "soz": [["hacer", "Gel, sobayi sana bırakayirum. Çay taşarsa bütün mahalle duyar."], ["deniz", "Boynundaki o anahtar ne nine?"], ["hacer", "Sen çaya bak!"]]},
		{"t": "tut", "y": EV, "kim": "hacer", "hedef": 9.0, "zor": 0.9, "yazi": "Ateşi harlat ama çayı taşırma", "not": "Tavşan kanı. Ninen ilk yudumda gözünü kapattı."},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineye kazanı anlat", "soz": [["deniz", "Nine, kazan boştu. Biri bizden önce almış."], ["hacer", "Yaa... Demek almış."], ["deniz", "Neden gülüyorsun?"], ["hacer", "Gülmeyirum, çay sıcak geldi. Hadi, hasat başlayi. Önce fındık."]]}]},
	{"bolum": ["5. BÖLÜM", "Fındık"], "ad": "Sınır taşı", "odul": 100, "adim": [
		{"t": "konus", "kim": "hacer", "y": BAHCE, "yazi": "Nineyle fındık bahçesine bak", "soz": [["hacer", "Bu taş burada değildi. Dedenun resminde taş cevizin dibindeydi."], ["deniz", "Biri gece yerini değiştirmiş."], ["hacer", "Resmini çek. Taş yürümez uşağum, yürüten vardur."]]},
		{"t": "foto", "y": [41.1194, 37.2755], "yazi": "Sınır taşını eski resimdeki açıdan çek", "not": "Taşın altındaki toprak taze. Yeni taşınmış."}]},
	{"ad": "Çamur", "odul": 110, "hava": "yagmur", "adim": [
		{"t": "konus", "kim": "cemal", "y": [41.1186, 37.2710], "yazi": "Bahçe yolu kapanmış, Cemal'in yanına git", "soz": [["cemal", "Ağaç devrilmiş, yol çamur. Bi şey yok, vinç var."], ["deniz", "Vinç sağlam mı?"], ["cemal", "Halatı eski, freni yok, motoru hapşırayi. Yani bi şeyi yok."]]},
		{"t": "tut", "y": [41.1186, 37.2710], "kim": "cemal", "hedef": 11.0, "zor": 1.2, "yazi": "Devrilen ağacı vinçle çek", "not": "Ağaç yoldan kalktı. Bahçenin yolu açık."}]},
	{"ad": "İşçi sofrası", "odul": 100, "adim": [
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineden çorba kazanını al", "soz": [["hacer", "Karalahana çorbasi. Kırk kişi yiyecek. Dökulen her kepçe için bir laf işitirsun."], ["deniz", "Kimden?"], ["hacer", "Hepsinden. En çok benden."]]},
		{"t": "git", "araba": true, "denge": "Çorba", "y": BAHCE, "yazi": "Çorbayı dökmeden bahçeye çıkar", "not": "Sofra kuruldu. Kazanın dibi göründü."}]},
	{"ad": "Patoz", "odul": 100, "adim": [
		{"t": "konus", "kim": "cemal", "y": BAHCE, "yazi": "Cemal'in fındık makinesi tekliyor", "soz": [["cemal", "Bu makine benden yaşlidur. Kolunu sesine göre vuracaksun."], ["deniz", "Ses mi çıkarıyor?"], ["cemal", "Türkü söyleyi. Makamını bilursen çalışur."]]},
		{"t": "ritim", "y": BAHCE, "kim": "cemal", "hedef": 12, "zor": 1.3, "yazi": "Kolu makinenin sesine göre çevir", "not": "Patoz döndü, fındık akıyor!"}]},
	{"ad": "Son teklif", "odul": 110, "adim": [
		{"t": "konus", "kim": "rifat", "y": BAHCE, "yazi": "Rıfat Karayel bahçeye gelmiş", "soz": [["rifat", "Borcun iki katını veriyorum. Bu bahçe için kimse bunu vermez."], ["?", [["Bahçe satılık değil. Ama çayımız var, buyur.", true, "rifat", "... Çay. Herkes bana çay teklif edip işini görüyor. Sen iş istemiyorsun."], ["Dedemin fındığı senin paranı döver.", true, "rifat", "Cesaretin güzel. Kantar başında görüşürüz."]]], ["rifat", "Hasat günü yol kalabalık olur Deniz. Dikkatli sür."]]},
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Dursun'a Karayel'in sözünü anlat", "soz": [["dursun", "\"Yol kalabalık olur\" mi dedi? Bu tehdit mi, trafik raporu mi?"], ["deniz", "Bu gece öğreneceğiz."]]}]},
	{"ad": "Gece nöbeti", "odul": 130, "saat": 22.0, "adim": [
		{"t": "konus", "kim": "dursun", "y": BAHCE, "yazi": "Gece bahçede Dursun'la buluş", "soz": [["dursun", "Dalların arasinda adamlar var. Ne konuştuklarıni duymak lazım."], ["deniz", "Kemençeyi getirmedin değil mi?"], ["dursun", "Getirdum ama çalmayacağum. Yani inşallah."]]},
		{"t": "gizli", "y": [[41.1190, 37.2757], [41.1195, 37.2748]], "yazi": "Adamlara görünmeden konuşmaları dinle", "not": ["\"...sabah yolu kapatıyoruz...\"", "\"...cip fabrikaya önce varacak, yer kalmayacak...\""]},
		{"t": "soz", "soz": [["deniz", "Hasat günü yolu kesecekler. Cip bizden önce fabrikaya gidecek."], ["dursun", "O zaman yalnız gitmeyeceksun. Ben herkese haber salarum. Sessizce. Yani denerum."]]}]},
	{"ad": "İmece", "odul": 130, "adim": [
		{"t": "topla", "araba": true, "hiz": 5.0, "y": [MEYDAN, ["Kahve", 41.1262, 37.2860], LIMAN], "yazi": "Hasada gelenleri arabayla topla", "not": ["Dursun bindi. Kemençe de bindi.", "Kahve boşaldı, hepsi geliyor.", "Fadime Kaptan: \"Ağ çekmekten zor mu bu?\""]},
		{"t": "git", "araba": true, "y": BAHCE, "yazi": "Herkesi fındık bahçesine götür", "not": "Dalları eğdiler, sepetler doluyor."},
		{"t": "topla", "y": [[41.1194, 37.2755], [41.1190, 37.2757], [41.1189, 37.2749], [41.1195, 37.2748]], "yazi": "Çuvalları topla", "not": ["Bir çuval.", "İki çuval. Bel gitti.", "Üç çuval. Bulut geliyor.", "Dört çuval! Yağmur damladı."]},
		{"t": "konus", "kim": "fadime", "y": BAHCE, "yazi": "Fadime Kaptan'la konuş", "soz": [["fadime", "Gökyüzünü bilirim: yarım saate bardaktan boşanır. Fındık ıslanırsa para etmez."], ["deniz", "Fabrikaya ben götürürüm."], ["fadime", "Yolu kesmişler Deniz. O yüzden tek gitmeyeceksin."]]}]},
	{"ad": "Konvoy", "odul": 250, "adim": [
		{"t": "yaris", "yol": "findik", "araba": true, "kim": "Karayel'in cipi", "tur": 2, "renk": "#3a4048", "v": 9.5, "y": [[41.11662, 37.27257], [41.11602, 37.26794], FABRIKA], "yazi": "Karayel'in cipinden önce fabrikaya var", "not": ["Balıkçılar arkandan geliyor, kornalar çalıyor!", "Esnaf yolu açtı, geç!", "Fındık kuru teslim edildi. Yağmur şimdi başladı."]},
		{"t": "konus", "kim": "cemal", "y": FABRIKA, "yazi": "Cemal'le konuş", "soz": [["cemal", "Kantar söyledi: hayatumda böyle mahsul görmedum!"], ["deniz", "Borca yeter mi usta?"], ["cemal", "Borç olsaydi yeterdi. Ninen seni çağırayi, yüzü bi tuhaf."]]},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineye git", "soz": [["hacer", "Otur. Şu çeyiz sandığıni aç bakayum."], ["deniz", "Nine... Bu makbuz! Sende miydi?"], ["hacer", "Kazanın tabanindan ben aldum, yirmi sene oldi."], ["deniz", "Neden söylemedin? Aylardır koşuyorum!"], ["hacer", "Söylesem parayla kurtulurdun, dönüp giderdun. Sana para değil, Ünye lazımdı uşağum."]]},
		{"t": "ver", "kalici": "bahce", "not": "Fındık bahçesi senin. Günlük kazancın arttı."}]},
	{"bolum": ["6. BÖLÜM", "Bütün Ünye"], "ad": "Gerçek damga", "odul": 130, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Makbuzu Temel Usta'ya göster", "soz": [["temel", "Dedenun makbuzu... Yirmi sene sonra. Bak, damgası tam, çentiği yok."], ["deniz", "Depodaki kâğıtta çentik vardı."], ["temel", "İkisini yan yana koy, resmini çek. Kırık damga yalan söyler, sağlam damga susar."]]},
		{"t": "foto", "y": [41.12985, 37.28603], "yazi": "İki damgayı yan yana çek", "not": "Biri sağlam, biri çentikli. Otuz iki kâğıdın hepsi çentikli."},
		{"t": "soz", "soz": [["selim", "Yani borçların hiçbiri gerçek değil."], ["deniz", "Bunu bir tek makbuzu yazan kâtip kanıtlar. Onu bulmalıyız."]]}]},
	{"ad": "Denizden gelen şahit", "odul": 140, "hava": "yagmur", "adim": [
		{"t": "konus", "kim": "fadime", "y": LIMAN, "yazi": "Fadime Kaptan kâtibi bulmuş", "soz": [["fadime", "Kıyıda başka bir kasabada yaşıyormuş. Karadan gelse yolunu keserlerdi, ben denizden getiriyorum."], ["deniz", "Dalga büyük kaptan."], ["fadime", "Halatın ucunda sen olursan küçülür."]]},
		{"t": "tut", "y": LIMAN, "kim": "fadime", "hedef": 12.0, "zor": 1.3, "yazi": "Dalgada halatı tut", "not": "Tekne yanaştı. İhtiyar bir adam, koltuğunda bir defter."},
		{"t": "konus", "kim": "katip", "y": LIMAN, "yazi": "Emekli kâtiple konuş", "soz": [["katip", "Makbuzu ben yazdım. Kaptanoğlu parayı üç kez saydırdı, haksız çıkmayayım diye."], ["deniz", "Damgayı kim kırdı?"], ["katip", "Ben ayrıldığım gün sağlamdı. Sonra Karayel aldı. Defterim burada, hepsi yazılı."]]}]},
	{"ad": "Boş sandalye", "odul": 120, "adim": [
		{"t": "konus", "kim": "rifat", "y": [41.1311, 37.2872], "yazi": "Rıfat Karayel tek başına oturuyor", "soz": [["rifat", "Babamın da dükkânı vardı bu çarşıda. Borca gitti. Kimse yanına oturmadı."], ["?", [["Sen de otuz iki kişiyi aynı masaya oturttun.", true, "rifat", "... Bunu kimse böyle söylememişti."], ["Şimdi ben oturdum. Anlat.", true, "rifat", "Anlatacak bir şey yok. Küçüktüm. Sandalyesi boş kaldı, onu hatırlıyorum."]]], ["deniz", "Vazgeçersen bu çarşıda sana da yer var."], ["rifat", "Çok geç Deniz. İmzalar yarın."]]},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineye anlat", "soz": [["hacer", "Babasıni bilurdum. Çayıni yalnız içerdi. Kabahat biraz bizdeydi."], ["deniz", "Yine de durdurmamız lazım."], ["hacer", "Durduracağuz. Ama adam kalsun, kötülüğü gitsun."]]}]},
	{"ad": "Korna dili", "odul": 120, "adim": [
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Dursun'la işareti kararlaştır", "soz": [["dursun", "Yarın herkes bir yolun başinda duracak. İşaret lazım: iki kısa, bir uzun."], ["deniz", "Bunu herkes ezberler mi?"], ["dursun", "Ezberlerler. Kemençeyle öğretirum, unutmaya korkarlar."]]},
		{"t": "ritim", "y": MEYDAN, "kim": "dursun", "hedef": 12, "zor": 1.4, "yazi": "İşareti dostlarına öğret", "not": "Limandan, sanayiden, arastadan aynı ses geldi: iki kısa, bir uzun."}]},
	{"ad": "Pide tepsisi", "odul": 140, "saat": 21.0, "adim": [
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nine makbuzu saklamış", "soz": [["hacer", "Makbuz bu pidenin altinda. Nöbetçiler kâğıt arayi, pideye bakmaz."], ["deniz", "Ya acıkırlarsa?"], ["hacer", "O zaman görünme!"]]},
		{"t": "gizli", "y": [[41.1303, 37.2864], [41.1297, 37.28607]], "yazi": "Görünmeden makbuzu arastaya ulaştır", "not": ["Nöbetçi esnedi. Geçtin.", "Temel Usta kapıyı araladı, tepsi içeri girdi."]},
		{"t": "soz", "soz": [["temel", "Makbuz bende, pide de bende. Biri sabaha kalur, öbüri kalmaz."], ["deniz", "Usta, pideyi kastettin değil mi?"]]}]},
	{"ad": "İhale sabahı", "odul": 300, "adim": [
		{"t": "soz", "soz": [["selim", "Deniz! Karayel ihaleyi bu sabaha çektirmiş. Bir saat sonra çarşı satılıyor!"], ["deniz", "Makbuz bende. Belediyeye yetişirim."], ["selim", "Bütün yolları tuttular. Ama senin de yolların var, unutma."]]},
		{"t": "topla", "araba": true, "hiz": 6.0, "sirali": true, "yardim": true, "y": [[41.1262, 37.2850], [41.1245, 37.2885], [41.1280, 37.2893], [41.1302, 37.2884]], "yazi": "Dostlarının açtığı yoldan geç", "not": ["Cemal çekiciyi yola çekti: \"Bi şey yok, geç!\"", "Selim peşindekileri üstüne çekti.", "Balıkçılar kornaya bastı, yol açıldı!", "Dursun yolun ortasında kemençe çalıyor. Kimse geçemiyor, sen hariç."]},
		{"t": "git", "y": BELEDIYE, "hiz": 3.0, "yazi": "Son metreler yaya: belediyeye koş", "not": "Kapı açıldı. Herkes sana bakıyor."},
		{"t": "konus", "kim": "rifat", "y": BELEDIYE, "yazi": "Rıfat Karayel'le yüzleş", "soz": [["rifat", "Geç kaldın Deniz. İmzalar atılıyor."], ["deniz", "Dedemin makbuzu, damgası sağlam. Bu da otuz iki kâğıt: hepsi aynı gün, aynı kalem, aynı kırık damga. Kâtip de kapıda."], ["rifat", "... Bunu kimden aldın?"], ["deniz", "Bir ninenin çeyiz sandığından. Siz Ünye'yi tapu sanıyorsunuz Rıfat Bey. Ünye, çay parasını kimin ödediğidir."], ["rifat", "Satış durdu. Tebrik ederim. Deden de böyle bakardı."]]}]},
	{"ad": "Gün batımı", "odul": 500, "saat": 16.9, "adim": [
		{"t": "konus", "kim": "hacer", "y": [41.1315, 37.2882], "yazi": "Ninen sahilde bekliyor", "soz": [["hacer", "Gördun mi, Karayel çarşıda çayıni kendi ödemiş bugün. Yanına oturan olmamış."], ["deniz", "Ona da bir çay götürsek mi nine?"], ["hacer", "Yarın. Bugün biraz düşünsün."]]},
		{"t": "git", "y": ISKELE, "tam": true, "yazi": "İskelenin ucuna yürü", "not": "Deniz kokusu, uzakta bir kemençe. Ünye yerinde duruyor."},
		{"t": "soz", "soz": [["dursun", "Deniz! Kemençem nerede, gördun mi?"], ["deniz", "Dursun... Elinde."], ["hacer", "Hadi uşağum, çay soğuyor. Bu sefer gitmek yok, değil mi?"], ["deniz", "Yok nine. Ben geldim."]]}]}]
