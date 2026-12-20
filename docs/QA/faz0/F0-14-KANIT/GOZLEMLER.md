# F0-14 Kanıt Gözlemleri

Cihaz A: iPhone18,2 (iPhone 17 Pro Max) · iOS 27.0.1 · Debug derleme · yazı boyutu: small (proje sahibinin cihaz ayarı)
Ayarlar: basılı tutma 2,0 sn · iptal penceresi 3 sn. Hiçbir yere SOS gönderilmez.

| # | Dosya | Koşul | Sonuç |
|---|---|---|---|
| 00 | 00-ilk-acilis.png | İlk kurulum | Derleme ve çalışma hatasız; ekranda kesilme/çakışma yok. |
| 01 | 01-normal-ilk-tur.txt | Normal, iki el (1. tur) | Basılı tutma 6/6 tetikleme, 0 iptal; Dokun+iptal 5/5 tetikleme, 0 iptal. Görev düğmesi yalnızca ilk denemede kullanıldı → görev süresi n=1: **3,07 sn** (tepki ~1,06 sn + 2,0 sn basılı tutma). Diğer denemelerde tepki süresi ölçülmedi; tur görev düğmesiyle tekrarlanacak. Gözlem: tetikleme süreleri ayarla birebir (basılı tutma 2,00 sn, geri sayım 3,00 sn). |
| 02 | 02-normal-ikinci-tur.txt | Normal, iki el (2. tur) | Görev düğmesi yine yalnızca ilk denemede kullanıldı (görev n=2: 3,07 / 5,38 sn). Toplam güvenilirlik: Basılı tutma 11/11, Dokun+iptal 10/10 tetikleme; yanlışlıkla iptal 0. |

**Yöntem düzeltmesi (Claude):** Her denemeden önce ayrı bir Görev düğmesine basmayı gerektiren akış doğal değil; iki turda da atlandı. Protokol hatası proje sahibinin değil test tasarımının. Prototipe otomatik "5 görevlik seri" eklendi (rastgele 1,5–3,5 sn aralıklı görev, tepki ve toplam süre ayrı). Görev ölçümleri bundan sonraki turlardan alınacak.
