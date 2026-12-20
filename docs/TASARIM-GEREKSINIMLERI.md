# Tasarım Gereksinimleri (Faz 0 bulgularından)

Bu belge Faz 0 teknik fizibilite testlerinden çıkan ve **tasarımda uyulması zorunlu** kuralları toplar. Ekran tasarımı proje sahibi ve ürün direktörüne aittir; bu kurallar tasarım girdisidir, tasarım değildir. Nihai tasarım onayı ayrıca verilir.

| No | Kaynak | Kural | Etkilenen ekranlar |
|---|---|---|---|
| TG-01 | F0-12 | Haritanın üstüne alt panel/kart konan her ekranda Apple Maps logosu ve "Yasal" bağlantısı görünür kalmalı; harita kenar boşluğu (MKMapView `layoutMargins` veya eşdeğeri) panel yüksekliğine göre ayarlanmalı. Ayarsız panel logoyu tamamen kapatıyor (kanıt 06). | G03 Ebeveyn ana ekranı (aile haritası, detay paneli), G06 Güvenli bölgeler (haritadan seçim), harita içeren tüm ekranlar |
| TG-02 | F0-12 | Aile üyesi işaretleri Apple "Yasal" bağlantısının ve logonun üstüne binmemeli. Kamera kenar boşluğu, işaret yerleşimi veya görünür bölge hesabı bu alanı korumalı (kanıt 03, 05). App Review riski. | G03, G06, SOS/yardım olayı haritası |
| TG-03 | F0-12 | "Zayıf bağlantı" bilgisi yalnızca cihazın bağlı/bağlı değil durumundan gösterilmemeli; yavaş ağda sistem "bağlı" der (kanıt 07, 08). Bağlantı/güncellik göstergesi veri yaşına ve gecikmeye dayanmalı (F0-15 tazelik eşikleriyle birlikte). | G03 üye kartları, durum göstergeleri, çevrimdışı/hata durumları |
| TG-04 | F0-12 | Haritanın üstünde üst panel/başlık alanı olan tasarımlarda haritanın üst kenar boşluğu da ayarlanmalı; aksi halde işaretler panelin altında yarım kalıyor (kanıt 01, 02). | G03 ve üst bilgi alanı olan harita ekranları |
| TG-05 | F0-12 | Harita karoları yüklenemese (çevrimdışı/zayıf ağ) bile aile üyesi konum işaretleri, son konum bilgisi ve bilgi paneli gösterilmeye devam etmeli; harita yükleme durumu konum bilgisini gizlememeli (kanıt 09a). | G03, G06, boş/hata/çevrimdışı durum tasarımları |
