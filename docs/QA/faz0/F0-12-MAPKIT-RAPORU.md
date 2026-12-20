# F0-12 · MapKit Servis Sınırları — Belge Araştırması Raporu

**Tarih:** 20.12.2026
**Durum:** **PASS** (ürün direktörü, 20.12.2026). Belge araştırması ve Cihaz A testleri tamamlandı; kanıtlar `docs/QA/faz0/F0-12-KANIT/`. F0-12 teknik fizibilite kapsamında kapanmıştır. Üretim kodlaması ve nihai tasarım onayı verilmemiştir.
**Kapsam:** Görev listesindeki F0-12: V1'de kullanılan MapKit özelliklerinin sınırları ve V1.1 için rota/ETA erişimi.
**Yöntem:** Yalnızca Apple'ın resmî belgeleri ve Apple Developer Forums'taki Apple DTS mühendis yanıtları. Hesap açılmadı, ödeme yapılmadı, kod yazılmadı.

---

## 1. Şartnamedeki harita kullanımı (V1)
- Harita Apple MapKit ile gösterilir (SPEC 266). Ücretli üçüncü taraf harita zorunlu değil (SPEC 99).
- Aile haritası: yetkili üyelerin son konumları ve harita açıkken Private Broadcast (SPEC 267, 525).
- G06 Güvenli bölgeler: haritadan seçim ve yarıçap (SPEC 666).
- "Beni almaya gel" akışında V1'de rota hesaplama, sürekli yolculuk takibi ve otomatik varış tahmini yok (SPEC 359). Rota ve ETA V1.1 konusu (T-12).
- Şartnamede ters coğrafi kodlama (koordinattan adres) veya adres arama açıkça tanımlanmamış.

## 2. Bulgular

### 2.1 Yerel (native) MapKit — maliyet
- **BULGU:** Yerel uygulamada MapKit kullanmanın Apple Developer Program üyeliği dışında ek bir maliyeti yok. Apple DTS'nin forumdaki kabul edilmiş yanıtı böyle.
  Kaynak: https://developer.apple.com/forums/thread/127493
- **Sonuç:** Harita gösterimi (karo yükleme, işaretler, kullanıcı konumu) için kota veya fatura beklenmiyor. Şartnamedeki "V1 harita gösterimi ek maliyet ve kota sorunu yaratmaz" varsayımı belgelerle destekleniyor.

### 2.2 Yerel MapKit — hız sınırları (throttling)
- **BULGU:** Bazı yerel MapKit servislerinde cihaz başına hız sınırı var (örneğin coğrafi kodlama). Sınırlara ancak normal bir kullanıcının makul hızını aşan istekler gönderilirse takılınıyor.
  Kaynak: https://developer.apple.com/forums/thread/127493
- **BULGU:** Yerel MapKit sınırlarının sabit sayıları yok; Apple bunları "kullanıcı hızında" diye tarif ediyor. Hız sınırı hatası alan bir uygulama, Apple'a göre uygulama mantığında bir hata gösteriyor.
  Kaynak: https://developer.apple.com/forums/thread/654501
- **BULGU (MKDirections):** Cihaz kısa sürede çok fazla istek gönderirse uygulama `MKError.Code.loadingThrottled` hatası alabilir.
  Kaynak: https://developer.apple.com/documentation/mapkit/mkdirections.md
- **BULGU (hata davranışı):** `loadingThrottled` alındığında sonraki istek bir süre ertelenmeli (Apple forum yanıtı).
  Kaynak: https://developer.apple.com/forums/thread/786947
- **BELİRSİZ:** Kesin sayılar resmî olarak yayımlanmamış. Forumlarda geliştiriciler "dakikada yaklaşık 50" gibi gözlemler paylaşıyor; bunlar resmî değil, plan için kullanılmamalı.

### 2.3 Coğrafi kodlama (CLGeocoder) — sınırlar ve iOS 26 değişikliği
- **BULGU:** Coğrafi kodlama istekleri uygulama başına hız sınırına tabi. Sınır aşılınca `CLError.Code.network` hatası döner. Apple'ın kuralları:
  - Bir kullanıcı eylemi için en fazla bir istek gönderilmeli.
  - Aynı konum için önceki sonuç tekrar kullanılmalı.
  - Hareket halindeyken otomatik güncellemede tipik olarak dakikada birden fazla istek gönderilmemeli.
  - Uygulama arka plandayken veya sonuç hemen görülmeyecekken istek başlatılmamalı.
  Kaynak: https://developer.apple.com/documentation/corelocation/clgeocoder.md
- **BULGU:** `CLGeocoder`'ın erişilebilirliği "iOS 5.0 – 26.0" olarak işaretli; yani iOS 26'da kullanımdan kaldırılmış (deprecated).
  Kaynak: aynı belge.
- **ÇIKARIM (doğrulanacak):** Minimum sürüm iOS 17 olduğu için adres gösterimi gerekirse iOS 17–25'te `CLGeocoder`, iOS 26+ için MapKit'in yeni ters coğrafi kodlama API'si gerekebilir. Yeni API'nin adı ve kullanılabilirliği uygulama aşamasında Apple belgesiyle ayrıca doğrulanmalı.
- **Ürün etkisi:** V1'de adres gösterimi zaten tanımlı değil. Eklenirse en fazla kullanıcı eylemi başına bir istek, önbellek ve arka planda istek yok kuralı uygulanmalı. Ayrıca adres kişisel veri olduğundan bildirimlerde kullanılmaz (SPEC 504).

### 2.4 MapKit JS ve Apple Maps Server API (sunucu tarafı)
- **BULGU:** Apple Maps Server API, MapKit JS ile ortak olarak ekip başına günde 25.000'e kadar servis çağrısı sağlıyor.
  Kaynak: https://developer.apple.com/documentation/applemapsserverapi.md
- **BULGU:** MapKit JS için günlük ücretsiz limit, Apple Developer Program üyeliği başına 250.000 harita görüntüleme ve 25.000 servis çağrısı.
  Kaynak: https://developer.apple.com/forums/thread/127493
- **BULGU:** Kota aşılırsa istek hata ile döner (TooManyRequests). Daha fazla kapasite için Apple'ın kapasite artışı formu doldurulmalı (Apple DTS yanıtı).
  Kaynak: https://developer.apple.com/forums/thread/818109
- **BELİRSİZ:** Bir forum kullanıcısı panelde kotanın aylık göründüğünü bildiriyor; resmî belge günlük diyor. Sunucu tarafı kullanım planlanırsa güncel durum panelden doğrulanmalı.
  Kaynak: https://developer.apple.com/forums/thread/782750
- **Ürün etkisi:** V1 mimarisi sunucuda Apple Maps kullanmıyor (Supabase sunucu tarafında harita veya coğrafi kodlama çağrısı yok). **Bu kota V1'i etkilemez.** Bir gün sunucu tarafında ters coğrafi kodlama düşünülürse 25.000/gün sınırı tüm VDOX Lab ekibi için ortak olur ve ölçeklenmede darboğaz yaratır.

## 3. V1.1 için rota ve ETA değerlendirmesi
- `MKDirections` ile rota ve varış süresi (calculate / calculateETA) ek maliyetsiz kullanılabilir (2.1). **Düzeltme (ürün direktörü):** İstek cihazdan başlatılır, ancak rota hesaplaması Apple sunucularında yapılır (Apple MKDirections belgesi: "ask the Apple servers to provide walking or driving directions"). Ağ bağlantısı gerekir.
- Risk: Hız sınırı cihaz başına. "Beni almaya gel" akışında varış süresini sürekli güncellemek (her konum değişikliğinde istek) throttling'e takılır. Apple forumunda her konum güncellemesinde `calculate` çağıran bir geliştirici yaklaşık 10 saniye sonra sınıra takıldığını bildiriyor.
  Kaynak: https://developer.apple.com/forums/thread/689157
- **V1.1 önerisi (Claude):**
  1. ETA'yı yalnızca hareket eden yetişkinin cihazı hesaplar; bekleyen taraf sonucu sunucudan alır. Böylece bir aile için tek cihazdan istek gider.
  2. Yeniden hesaplama yalnızca anlamlı mesafe ve süre geçince yapılır (eşik değerleri V1.1'de ölçülerek belirlenir).
  3. `loadingThrottled` alınca geri çekilip bekleme süresi artırılır; ekranda son ETA'nın zamanı gösterilir.
  4. Rota çizgisi bir kez hesaplanır, her güncellemede yeniden istenmez.
- Bu öneriler V1 kapsamına girmez; yalnızca V1.1 yol haritası için not.

## 4. Lisans ve atıf
- MapKit lisansına göre Apple, MapKit servisini ve API'lerini önceden bildirimde bulunarak veya bulunmadan değiştirebilir; gerekli uyarlamaların maliyeti geliştiriciye aittir (forumda alıntılanan lisans maddesi 3.1).
  Kaynak: https://developer.apple.com/forums/thread/120637
- Harita üzerindeki Apple Maps logosu ve yasal bağlantı yerel MapKit'te otomatik gösterilir; özel tasarımda (Soft Premium) bu öğeler gizlenmemeli veya üstü kapatılmamalı. **Doğrulanacak:** Tasarım aşamasında harita bilgi panellerinin bu öğelerle çakışmadığı cihazda kontrol edilecek.

## 5. Sonuç
| Konu | Sonuç |
|---|---|
| V1 harita gösterimi maliyeti | Ek maliyet yok (BULGU) |
| V1 harita gösterimi kotası | Sabit kota yok; yalnızca anormal istek hızında throttling (BULGU) |
| Sunucu tarafı Apple Maps kotası | 25.000 servis çağrısı/gün/ekip; V1 kullanmıyor (BULGU) |
| Coğrafi kodlama | Uygulama başına hız sınırı; CLGeocoder iOS 26'da kullanımdan kaldırıldı (BULGU); V1'de yok |
| V1.1 rota/ETA | Kullanılabilir; sürekli güncellemede throttling riski; tasarım önerisi Bölüm 3 |
| Kesin throttling sayıları | BELİRSİZ (Apple yayımlamıyor) |

## 6. PASS için kalanlar
1. Cihaz A üzerinde test prototipinde harita yükleme: soğuk açılış, yakınlaştırma ve kaydırma, çevrimdışı/zayıf ağ, aile üyesi işaretleri (yapay koordinatlarla; gerçek konum kullanılmaz, hukuki ön değerlendirme kuralı).
2. Apple Maps logosu ve yasal bağlantının harita panelleriyle çakışmadığının kontrolü.
3. Kanıt: kısa ekran kaydı/ekran görüntüleri ve gözlem notu.

Test prototipi ürün direktörü ve proje sahibi tarafından onaylandı (20.12.2026). Cihaz A testleri tamamlandı (Bölüm 7); ürün direktörü PASS kararı verdi (20.12.2026).

### 6.1 Onaylı test kapsamı (ürün direktörü, 20.12.2026)
Kurallar: yalnızca yapay koordinatlar; gerçek konum izni istenmez; Supabase bağlantısı yok; üretim koduna ve nihai tasarıma dokunulmaz; ücretli servis veya yeni hesap yok.
Kontroller:
1. Soğuk açılış
2. Yakınlaştırma ve kaydırma
3. Zayıf ağ
4. Apple Maps logosu ve yasal bağlantı çakışması
5. **Ek:** 10 aile üyesi işareti + 20 güvenli bölge birlikte gösterilirken performans
6. **Ek:** İnternet kesilip geri geldiğinde haritanın kendiliğinden toparlanması
Kanıt: ekran görüntüleri veya kısa ekran kaydı, cihaz modeli, iOS sürümü, gözlem sonuçları. Gerçek cihaz kanıtı incelenmeden PASS verilmez.


## 7. Cihaz testi sonuçları (20.12.2026)
Cihaz: iPhone 17 Pro Max (iPhone18,2), iOS 27.0.1. Prototip: `prototypes/F012MapTest/`. Ayrıntı ve tüm kanıtlar: `docs/QA/faz0/F0-12-KANIT/GOZLEMLER.md`.

| # | Kontrol | Sonuç |
|---|---|---|
| 1 | Soğuk açılış | Çizim başladı 0,25 sn, tamamen çizildi 0,33 sn (önbellekli karolar, tek ölçüm) |
| 2 | Yakınlaştırma/kaydırma | Otomatik stres testinde ort. 118–120 fps |
| 3 | Zayıf ağ (Ağ Bağlantısı Düzeltici) | 3G: ilk görüntü ~1 sn, tamamı ~11 sn. Very Bad Network: ilk parça ~6,7 sn, tamamı ~19 sn. Hata yok |
| 4 | Apple Maps logosu / yasal bağlantı | layoutMargins ayarıyla panelin üstünde görünür; ayarsızken tamamen panelin arkasında |
| 5 | 10 işaret + 20 bölge performansı | Önbellekli koşulda yüklü 120 fps / 4 takılma / 24 ms; yüksüz 119 fps / 7 / 32 ms → ölçülebilir fark yok. İlk (önbelleksiz) çalıştırmada 107 ms'lik tek uzun kare karo indirmesiyle ilişkili görünüyor |
| 6 | Kesinti → toparlanma | Uçak modunda yükleme hataları ve eksik çizim; bağlantı gelince ~0,6 sn içinde kendiliğinden tam çizim |

### Üretime aktarılacak zorunlu bulgular
Kayıt yerleri: `docs/TASARIM-GEREKSINIMLERI.md` (TG-01…TG-05) ve `docs/QA/URETIM-TEST-GEREKSINIMLERI.md` (UT-01…UT-05).
1. **Logo/yasal alanı:** Haritanın üstüne panel konan her ekranda MKMapView `layoutMargins` panel yüksekliğine göre ayarlanmalı (zorunlu).
2. **İşaretler yasal bağlantıyı kapatabiliyor:** Aile üyesi işaretleri "Yasal" yazısının üstüne binebiliyor. Kamera kenar boşluğu / işaret yerleşimi tasarımda ele alınmalı (App Review riski).
3. **Zayıf ağ algılanamıyor:** NWPathMonitor yavaş ağda da "Bağlı" der. "Zayıf bağlantı" bilgisi veri gecikmesi/tazelikten çıkarılmalı (F0-15 ile ilişkili).
4. **Üst panel:** Üstte panel olan tasarımlarda haritanın üst kenar boşluğu da ayarlanmalı (işaret yarım kalıyor).
5. Harita karoları yüklenmese de (çevrimdışı) uygulama çökmedi, işaretler ve panel çalıştı; konum verisinin harita karolarından bağımsız gösterilmesi korunmalı.

### Sınırlar
Tek cihaz; iOS 17 veya eski donanımda tekrarlanmadı (ikinci iPhone: iPhone Duo — modeli/iOS sürümü henüz kayıtlı değil). Soğuk açılış tek ölçüm ve önbellekli karolarla. Ölçümler Debug derlemeyle alındı; Release derlemenin sonuçları değiştirip değiştirmeyeceği ölçülmedi.
