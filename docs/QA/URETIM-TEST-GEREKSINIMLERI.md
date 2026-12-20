# Üretim Test Gereksinimleri (Faz 0 bulgularından)

Faz 0'da ortaya çıkan ve üretim aşamasında (Faz 2 harita, Faz 7 arayüz, Faz 8 gerçek cihaz testleri) **zorunlu olarak doğrulanacak** test maddeleri. Şartnamedeki test tablolarına ek olarak izlenir; şartname metnini değiştirmez.

| No | Kaynak | Tasarım kuralı | Test | Kabul kriteri | Faz |
|---|---|---|---|---|---|
| UT-01 | F0-12 | TG-01 | Harita içeren her ekranda, alt panel açık/kapalı ve farklı panel yüksekliklerinde (küçük/büyük iPhone, Dynamic Type büyük) ekran görüntüsü | Apple Maps logosu ve "Yasal" bağlantısı her durumda tamamen görünür ve dokunulabilir | 2, 7, 8 |
| UT-02 | F0-12 | TG-02 | 10 üye işareti farklı konumlarda; harita kenarına ve köşelerine kaydırma; ilk açılış görünür bölgesi | Hiçbir işaret logo veya "Yasal" bağlantısının üstüne binmez | 2, 7 |
| UT-03 | F0-12 | TG-03 | iOS Ağ Bağlantısı Düzeltici: 3G, Very Bad Network, 100% Loss; Wi-Fi ve hücresel | Yavaş ağda "güncel" yanlış gösterilmez; gecikme/tazelik göstergesi doğru durumu yansıtır | 2, 8 |
| UT-04 | F0-12 | TG-04 | Üst panelli harita ekranlarında işaretleri ekranın üst kenarına yakın konumlandırma | İşaretler üst panelin altında kalmaz veya görünür bölgeye otomatik alınır | 7 |
| UT-05 | F0-12 | TG-05 | Uçak modu; zayıf ağ; bağlantının geri gelmesi | Karolar yüklenmese de işaretler ve panel çalışır; uygulama çökmez; bağlantı gelince harita kullanıcı müdahalesi olmadan toparlanır (F0-12 referans: ~0,6 sn) | 2, 8 |

## Ölçüm sınırları (F0-12)
Referans değerler tek cihazda (iPhone 17 Pro Max, iOS 27.0.1) ve Debug derlemeyle alındı. iOS 17 / eski donanım ve Release derlemesi Faz 8'de ayrıca ölçülmelidir.
