# F014SOSTest — F0-14 SOS tetikleme yöntemi test prototipi

**Bu üretim kodu değildir.** Covey'in SOS ekranı veya tasarımı değildir. **Hiçbir yere SOS, bildirim, mesaj veya arama gönderilmez.** Konum, ağ ve sunucu kullanılmaz.

## Onaylı kurallar (20.12.2026)
- `prototypes/` altında ayrı; Bundle ID `com.vdoxlab.covey.f014test` yalnızca test.
- App Store Connect kaydı yok; ücretli servis veya yeni hesap yok.
- Ekran tasarım değildir (Faz 0 genel kural 3); yalnızca standart öğeler.

## Karşılaştırılan yöntemler
1. **Basılı tutma:** Kırmızı düğme 2 veya 3 sn basılı tutulunca tetiklenir; halka dolar. Erken bırakmak iptaldir.
2. **Dokun + iptal penceresi:** Tek dokunuş 3 veya 5 sn geri sayım başlatır; büyük **İPTAL** düğmesiyle durdurulabilir. Süre bitince tetiklenir.

Her ikisinde dokunsal geri bildirim var; VoiceOver duyuruları (geri sayım, iptal) var.
VoiceOver'da basılı tutma: "çift dokun ve basılı tut" hareketiyle yapılır; ayrıca kısayol eylemi bilerek eklenmedi (davranış gözlemlenecek).

## Ölçülenler
- **Görev süresi:** "5 görevlik seri" başlatılınca uygulama 1,5–3,5 sn rastgele aralıklarla büyük turuncu **ŞİMDİ TETİKLE** gösterir ve titreşir. Ölçülen: **tepki** (görev → düğmeye ilk temas) ve **toplam** (görev → tetiklenme = yardımın gecikmesi). Gösterge sabit yükseklikte; düğme yer değiştirmez.
- **Başlama / iptal / tetikleme sayıları** (yöntem başına).
- **Cep testi (30 sn):** Ekran açık telefon cepteyken yürünür; kendiliğinden başlama ve tetiklenme sayılır (yanlışlıkla tetiklenme). Bu sürede ekran kilitlenmez.
- Her olay koşuluyla kaydedilir: tek el (elle işaretlenir), VoiceOver (otomatik), yazı boyutu (otomatik).
- "Sonuçlar → Kanıtı kopyala": özet, görev sonuçları ve günlük metni.

## Deneme protokolü (her cihazda, her yöntem için)
| # | Koşul | Tekrar |
|---|---|---|
| 1 | Normal, iki el | 1 seri (5 görev) |
| 2 | Tek el (Ayarlar'da işaretle), telefon tek elde, başparmakla | 1 seri |
| 3 | Büyük yazı (Ayarlar > Erişilebilirlik > Ekran ve Metin Boyutu > Daha Büyük Metin, en büyük) | 1 seri + ekran görüntüsü |
| 4 | VoiceOver açık | 1 seri |
| 5 | Cep testi | 1 × 30 sn yürüyüş |
| 6 | Kasıtlı iptal (yanlışlıkla bastım senaryosu) | 3 kez başlat-iptal |

Varsayılan ayarlar: basılı tutma 2 sn, iptal penceresi 3 sn. Gerekirse 3 sn / 5 sn ile tekrar.

## Kanıt
Kanıtlar `docs/QA/faz0/F0-14-KANIT/` altına: ekran görüntüleri + kanıt metni. Kişisel veri içermez.
