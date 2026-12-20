# F0-14 Kanıt Gözlemleri

Cihaz A: iPhone18,2 (iPhone 17 Pro Max) · iOS 27.0.1 · Debug derleme · yazı boyutu: small (proje sahibinin cihaz ayarı)
Ayarlar: basılı tutma 2,0 sn · iptal penceresi 3 sn. Hiçbir yere SOS gönderilmez.

| # | Dosya | Koşul | Sonuç |
|---|---|---|---|
| 00 | 00-ilk-acilis.png | İlk kurulum | Derleme ve çalışma hatasız; ekranda kesilme/çakışma yok. |
| 01 | 01-normal-ilk-tur.txt | Normal, iki el (1. tur) | Basılı tutma 6/6 tetikleme, 0 iptal; Dokun+iptal 5/5 tetikleme, 0 iptal. Görev düğmesi yalnızca ilk denemede kullanıldı → görev süresi n=1: **3,07 sn** (tepki ~1,06 sn + 2,0 sn basılı tutma). Diğer denemelerde tepki süresi ölçülmedi; tur görev düğmesiyle tekrarlanacak. Gözlem: tetikleme süreleri ayarla birebir (basılı tutma 2,00 sn, geri sayım 3,00 sn). |
| 02 | 02-normal-ikinci-tur.txt | Normal, iki el (2. tur) | Görev düğmesi yine yalnızca ilk denemede kullanıldı (görev n=2: 3,07 / 5,38 sn). Toplam güvenilirlik: Basılı tutma 11/11, Dokun+iptal 10/10 tetikleme; yanlışlıkla iptal 0. |

**Yöntem düzeltmesi (Claude):** Her denemeden önce ayrı bir Görev düğmesine basmayı gerektiren akış doğal değil; iki turda da atlandı. Protokol hatası proje sahibinin değil test tasarımının. Prototipe otomatik "5 görevlik seri" eklendi (rastgele 1,5–3,5 sn aralıklı görev, tepki ve toplam süre ayrı). Görev ölçümleri bundan sonraki turlardan alınacak.

## Koşul 1 — Normal, iki el (otomatik seri)
Dosya: 03-kosul1-normal-iki-el.txt
| Yöntem | Geçerli görev | Tepki ort | Toplam ort (min–maks) | İptal | Not |
|---|---|---|---|---|---|
| Basılı tutma (2 sn) | 5 | 0,81 sn | **2,81 sn** (2,53–3,24) | 0 | |
| Dokun + iptal (3 sn) | 4 | 0,74 sn | **3,74 sn** (3,62–3,97) | 0 | 5. deneme geçersiz: düğmeye görevden 0,30 sn önce basıldı (öngörü); uygulamanın 2,70 sn'lik kaydı ortalamadan çıkarıldı |

Gözlem: Tepki süreleri iki yöntemde benzer (~0,7–0,8 sn); fark, yöntemin kendi bekleme süresinden geliyor (2 sn basılı tutma vs 3 sn geri sayım). Bu ayarlarla basılı tutma yardımı ortalama ~0,9 sn daha erken tetikliyor.
Prototip düzeltmesi: görevden önce başlayan denemeler artık otomatik "geçersiz" işaretleniyor ve ortalamalara girmiyor.

## Koşul 2 — Tek el, başparmak (otomatik seri)
Dosya: 04-kosul2-tek-el.txt
| Yöntem | Geçerli görev | Tepki ort | Toplam ort (min–maks) | İptal |
|---|---|---|---|---|
| Basılı tutma (2 sn) | 5 | 0,63 sn | **2,64 sn** (2,50–2,91) | 0 (seri dışı 1 kısa dokunuş: 0,03 sn → doğru şekilde iptal, tetiklenmedi) |
| Dokun + iptal (3 sn) | 5 | 0,86 sn | **3,86 sn** (3,59–4,23) | 0 |

Gözlem: Tek elde basılı tutma yine ~1,2 sn daha erken tetikledi. Basılı tutma düğmesine çok kısa (0,03 sn) yanlışlıkla dokunuş tetikleme üretmedi — yanlışlıkla tetiklenmeye karşı koruma sağlıyor. Not: seri düğmesi ekranın üstünde; tek elle ulaşmak bu test için diğer elle yapıldı (yalnızca SOS düğmesi tek elle kullanıldı).
