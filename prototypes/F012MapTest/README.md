# F012MapTest — F0-12 MapKit test prototipi

**Bu üretim kodu değildir.** Covey uygulamasının kodu veya tasarımı değildir; yalnızca F0-12 kanıtı için bağımsız bir test uygulamasıdır.

## Onaylı kurallar (ürün direktörü + proje sahibi, 20.12.2026)
- Yalnızca yapay koordinatlar (10 test üyesi, 20 test bölgesi; kimsenin gerçek konumu değil).
- Konum izni istenmez (`showsUserLocation = false`, Info.plist'te konum anahtarı yok).
- Supabase veya başka bir sunucu bağlantısı yok. Ağa yalnızca Apple Maps karoları için çıkılır.
- Bundle ID: `com.vdoxlab.covey.f012test` — yalnızca test; nihai uygulama kimliği olarak kullanılmaz.
- App Store Connect kaydı oluşturulmaz. Ücretli servis veya yeni hesap yok.
- Minimum iOS 17.0, yalnızca iPhone, dikey.

## Ekranda neler var
- **Üst çubuk:** cihaz modeli ve iOS sürümü, ağ durumu, anlık kare hızı (fps), soğuk açılış süreleri (çizim başladı / tamamen çizildi), son stres testi sonucu.
- **Alt panel (tasarım değil):**
  - 10 üye işareti ve 20 güvenli bölge aç/kapat
  - "Logo ve yasal bağlantıya yer aç": açıkken haritanın `layoutMargins` değeri panel yüksekliği kadar ayarlanır, kapalıyken panel Apple Maps logosunun ve yasal bağlantının üstünü kapatabilir. İki durum karşılaştırılır.
  - Stres testi (~20 sn): otomatik yakınlaştırma, kaydırma, döndürme ve eğme; ortalama fps, takılma sayısı ve en uzun kare süresi ölçülür.
- **Günlük:** zaman damgalı olaylar (ağ kesildi/geldi, harita verisi yükleniyor/yüklendi/yüklenemedi, çizim tam/eksik). "Kanıtı kopyala" düğmesi tüm sonuçları metin olarak panoya kopyalar.

## Test kontrol listesi (F0-12 §6.1)
| # | Kontrol | Nasıl |
|---|---|---|
| 1 | Soğuk açılış | Uygulamayı uygulama değiştiriciden tamamen kapat, tekrar aç; üst çubuktaki iki süreyi kaydet (en az 3 kez) |
| 2 | Yakınlaştırma ve kaydırma | Elle yakınlaştır/kaydır; fps'i izle |
| 3 | Zayıf ağ | Ayarlar > Geliştirici > Network Link Conditioner > "3G" veya "Very Bad Network"; yeni bölgelere kaydır, günlüğü kontrol et |
| 4 | Logo ve yasal bağlantı | Panel açıkken "yer aç" açık ve kapalı iki ekran görüntüsü |
| 5 | 10 işaret + 20 bölge performansı | İkisi açıkken stres testini başlat; sonra ikisi kapalıyken tekrarla, karşılaştır |
| 6 | Bağlantı kesilip gelince toparlanma | Uçak modunu aç, yeni bir bölgeye kaydır (eksik çizim beklenir), uçak modunu kapat, bekle; günlükte "AĞ: bağlı" sonrası "Çizim: tamamlandı (tam)" görülmeli |

## Kanıt
Her kontrol için ekran görüntüsü veya kısa ekran kaydı, ayrıca "Kanıtı kopyala" metni. Gerçek konum içermediği için depoya konabilir. Kanıtlar `docs/QA/faz0/F0-12-KANIT/` altına eklenecek.

## Teknik notlar
- `MKMapView` (UIViewRepresentable) kullanıldı; SwiftUI `Map` çizim/yükleme olaylarını vermediği için soğuk açılış ve toparlanma ölçülemezdi.
- Günlük bilerek `@Published` değil; her satırda ekranın yeniden çizilmesi fps ölçümünü bozardı.
- ProMotion (120 Hz) ölçümü için `CADisableMinimumFrameDurationOnPhone = YES`.
- Takılma: bir karenin beklenen süreden 1,5 kat uzun sürmesi.
