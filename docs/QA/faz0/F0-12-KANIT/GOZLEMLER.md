# F0-12 Kanıt Gözlemleri

**Sonuç: PASS** (ürün direktörü, 20.12.2026).

Cihaz: iPhone18,2 (iPhone 17 Pro Max) · iOS 27.0.1 · Wi-Fi · Debug derleme (-Onone). Release derlemeyle karşılaştırma yapılmadı.
Tüm koordinatlar yapay; konum izni istenmedi.

| # | Dosya | Kontrol | Sonuç |
|---|---|---|---|
| 01 | 01-xcode-ile-ilk-acilis.png | İlk kurulum, Xcode'dan başlatma | Derleme ve çalışma hatasız. Soğuk açılış 8,08/9,40 sn — **geçersiz** (hata ayıklayıcı bağlı, kurulum dahil). 19 fps boşta — anlamsız (ProMotion durağan ekranda düşürür). Apple "Harita" logosu ve "Yasal" bağlantısı panelin üstünde görünür (yer aç: AÇIK). |
| 02 | 02-soguk-acilis-1.png | Soğuk açılış 1 (uygulama değiştiriciden kapatılıp ana ekrandan açıldı) | Çizim başladı **0,25 sn**, tamamen çizildi **0,33 sn**. Not: karolar önceki çalıştırmadan önbellekte; bu "önbellekli soğuk açılış". 118 fps (120 Hz ProMotion). |
| 03 | 03-stres-10-isaret-20-bolge.png | Stres testi: 10 işaret + 20 bölge açık | 18,9 sn · ort. **118 fps** · takılma **18** (~2.230 karenin ~%0,8'i) · en uzun kare **107 ms**. Uzun kare büyük olasılıkla geniş yakınlaştırmada (25 km) yeni karo yüklenirken. |
| 04 | 04-stres-yuksuz.png | Stres testi: işaret ve bölge kapalı | 18,9 sn · ort. **119 fps** · takılma **7** · en uzun kare **32 ms**. Dikkat: 03'te yüklenen karolar bu çalıştırmada önbellekteydi; fark yalnızca yüke bağlanamaz → yüklü test önbellekli karolarla tekrarlanacak (05). |
| 05 | 05-stres-yuklu-onbellekli.png | Stres testi: 10 işaret + 20 bölge, karolar önbellekte | 19,0 sn · ort. **120 fps** · takılma **4** · en uzun kare **24 ms**. |
| 06 | 06-logo-yer-ac-kapali.png | Logo/yasal bağlantı: "yer aç" KAPALI | Apple "Harita" logosu ve "Yasal" bağlantısı ekranda **hiç görünmüyor**; tamamen alt panelin arkasında kalıyor. Karşılaştırma: 01–05'te "yer aç" AÇIKKEN ikisi de panelin üstünde görünür. **Sonuç:** Haritanın üstüne panel konan her ekranda MKMapView layoutMargins (veya eşdeğeri) panel yüksekliğine göre ayarlanmak zorunda. |

**Stres sonucu:** Önbellekli koşulda yüklü (05: 4 takılma, 24 ms) ile yüksüz (04: 7 takılma, 32 ms) arasında ölçülebilir fark yok; farklar ölçüm gürültüsü içinde. 10 işaret + 20 bölge iPhone 17 Pro Max'te performans sorunu yaratmıyor. 03'teki 107 ms'lik tek uzun kare ve 18 takılma, karoların ağdan ilk kez indirilmesiyle ilişkili görünüyor (çıkarım). Not: Eski/düşük donanımlı cihazda (iOS 17 cihazı) tekrarlanmadı.

## Tasarım notları
- Üst ölçüm çubuğu 3 numaralı işaretin yarısını kapatıyor. Gerçek tasarımda üst panel varsa haritanın üst kenar boşluğu (layoutMargins / görünür bölge) da ayarlanmalı.
- **Bulgu:** Haritadaki işaretler Apple "Yasal" bağlantısının üstüne binebiliyor (03 ve 05'te 8 numaralı işaret "Yasal" yazısını kapatıyor). layoutMargins logoyu panelin üstünde tutuyor, ama işaretleri engellemiyor. Gerçek tasarımda logo/yasal alanı çevresinde işaret yerleşimi veya kamera kenar boşluğu düşünülmeli; App Review riski açısından ürün direktörüne bildirilecek.

## Zayıf ağ testi — engel (20.12.2026)
- iOS 27.0.1 Geliştirici menüsünde Network Link Conditioner bulunamadı.
- Xcode 27.2'de "Devices and Simulators" penceresi yok; yerine "Device Hub" uygulaması geldi. Device Conditions (ağ koşulu) seçeneği proje sahibi tarafından bulunamadı.
- **Çözüldü:** Telefon Türkçe olduğu için araç "Ayarlar > Geliştirici > Ağ Bağlantısı Düzeltici" adıyla bulunuyor (Network Link Conditioner). Test bununla yapıldı.

## 07 — Zayıf ağ: "Very Bad Network" profili
Dosyalar: 07-zayif-ag-very-bad-network.png, 07-gunluk-very-bad-network.txt
- Daha önce gidilmemiş bir bölgeye kaydırıldı. Günlük: yükleme 1024,54 sn'de başladı → 1031,20 sn'de ilk parça (6,7 sn) → 1043,53 sn'de ikinci parça (toplam ~19 sn). Hata ("yüklenemedi") olayı yok; harita sonunda yüklendi (ekran görüntüsü).
- Proje sahibi gözlemi: harita uzun süre yüklenmiyor gibi görünüyor.
- **Bulgu:** Ağ durumu göstergesi tüm süre boyunca "Bağlı (Wi-Fi)" dedi. NWPathMonitor yalnızca bağlantının var/yok olduğunu söyler, yavaşlığı algılamaz. Gerçek uygulamada "zayıf bağlantı" bilgisi yol durumundan değil, veri gecikmesinden/tazelikten çıkarılmalı (SPEC tazelik eşikleri, F0-15 ile ilişkili).
- Üretim etkisi: harita karoları yüklenmese bile aile üyelerinin konum işaretleri ve bilgi paneli gösterilmeye devam etmeli (işaretler ağdan bağımsız çizilir; 07'de işaretler bölgede olmadığı için görünmüyor).

## 08 — Zayıf ağ: "3G" profili
Dosyalar: 08-zayif-ag-3g.png, 08-gunluk-3g.txt
- Yeni bölgeye (kuzey, İstanbul Havalimanı çevresi) kaydırıldı. Günlük satır 256–269: yükleme 1218,07 sn'de başladı; ilk parçalar ~1,0–1,3 sn aralıklarla geldi (1219,07 / 1221,07 / 1222,58); son parça 1229,27 sn'de (toplam ~11 sn). Hata yok; harita tamamen yüklendi.
- Yorum: 3G'de harita parça parça ve kullanılabilir hızda doluyor; ilk görüntü ~1 sn'de. Very Bad Network'te (07) ilk parça ~6,7 sn, toplam ~19 sn.
- Ağ göstergesi yine "Bağlı (Wi-Fi)" — 07'deki bulguyu doğruluyor.

## 09 — İnternet kesilip geri gelince toparlanma (uçak modu)
Dosyalar: 09a-cevrimdisi.png, 09b-baglanti-geri-geldi.png, 09-gunluk-cevrimdisi-toparlanma.txt (satır 270–281)
- 1466,61 sn: "AĞ: KESİLDİ" (gösterge "BAĞLANTI YOK").
- 1468,48–1469,99 sn: 3 kez "HARİTA YÜKLENEMEDİ: İnternet bağlantısı çevrimdışı gözüküyor."; 1468,94 sn "Çizim: EKSİK". Ekran: gri ızgara, uygulama çökmedi, kare hızı 120 fps, panel ve logo görünür (09a).
- 1488,23 sn: "AĞ: bağlı (Wi-Fi)" → 1488,29 yükleme başladı → 1488,79 yüklendi → 1488,83 "Çizim: tamamlandı (tam)".
- **Sonuç:** Bağlantı geri geldikten **~0,6 sn sonra harita kullanıcı müdahalesi olmadan kendiliğinden toparlandı.** Not: 09b'de görünen bölge açık deniz (Karadeniz); kanıt değeri günlükte.

## Özet — §6.1 kontrolleri
| # | Kontrol | Sonuç |
|---|---|---|
| 1 | Soğuk açılış | 0,25 sn çizim başladı / 0,33 sn tam (önbellekli, tek ölçüm) |
| 2 | Yakınlaştırma/kaydırma | Stres testinde ort. 118–120 fps |
| 3 | Zayıf ağ | 3G: ilk görüntü ~1 sn, tam ~11 sn · Very Bad Network: ilk ~6,7 sn, tam ~19 sn; hata yok |
| 4 | Logo/yasal bağlantı | layoutMargins ile görünür; ayarsız panel arkasında kalıyor; işaretler "Yasal"ın üstüne binebiliyor (bulgu) |
| 5 | 10 işaret + 20 bölge | Önbellekli koşulda yüksüzle fark yok (120 vs 119 fps) |
| 6 | Kesinti → toparlanma | Kendiliğinden, ~0,6 sn |

Sınırlar: tek cihaz (iPhone 17 Pro Max, iOS 27.0.1); iOS 17 / eski cihazda tekrarlanmadı; soğuk açılış tek ölçüm ve önbellekli; Debug derleme (Release ile karşılaştırılmadı).
