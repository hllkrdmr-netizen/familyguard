# F0-12 Kanıt Gözlemleri

Cihaz: iPhone18,2 (iPhone 17 Pro Max) · iOS 27.0.1 · Wi-Fi · Debug derleme (-Onone; MapKit sistem çerçevesi olduğu için harita performansını etkilemez)
Tüm koordinatlar yapay; konum izni istenmedi.

| # | Dosya | Kontrol | Sonuç |
|---|---|---|---|
| 01 | 01-xcode-ile-ilk-acilis.png | İlk kurulum, Xcode'dan başlatma | Derleme ve çalışma hatasız. Soğuk açılış 8,08/9,40 sn — **geçersiz** (hata ayıklayıcı bağlı, kurulum dahil). 19 fps boşta — anlamsız (ProMotion durağan ekranda düşürür). Apple "Harita" logosu ve "Yasal" bağlantısı panelin üstünde görünür (yer aç: AÇIK). |
| 02 | 02-soguk-acilis-1.png | Soğuk açılış 1 (uygulama değiştiriciden kapatılıp ana ekrandan açıldı) | Çizim başladı **0,25 sn**, tamamen çizildi **0,33 sn**. Not: karolar önceki çalıştırmadan önbellekte; bu "önbellekli soğuk açılış". 118 fps (120 Hz ProMotion). |

## Tasarım notları
- Üst ölçüm çubuğu 3 numaralı işaretin yarısını kapatıyor. Gerçek tasarımda üst panel varsa haritanın üst kenar boşluğu (layoutMargins / görünür bölge) da ayarlanmalı.
