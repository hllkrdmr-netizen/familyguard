# FAMILYGUARD — DURUM

**Son güncelleme:** 20 Aralık 2026

| Konu | Durum |
|---|---|
| Ürün şartnamesi | ONAYLI — V1.1 Revizyon 4 / Onaylı Ürün Baz Çizgisi (`docs/SPEC.md`) |
| Ürün kapsamı | KİLİTLİ (8 modül) |
| Karar geçmişi | KABUL EDİLDİ (`docs/DECISIONS.md`) |
| Faz 0 görev planı | ONAYLI (`docs/QA/faz0/FAZ0-GOREV-LISTESI.md`) |
| Faz 0 ilerlemesi | **1/19 PASS** (F0-12) |
| Görev 001 (ücretsiz hazırlık) | RAPOR KABUL EDİLDİ; doğrulama eki KABUL EDİLDİ; doğrulama eki 2 KOŞULLU KABUL EDİLDİ ve düzeltildi (`docs/QA/faz0/GOREV-001-DOGRULAMA-EKI-2.md`) |
| Marka seçimi | **TAMAMLANDI — Covey ONAYLANDI** (ürün direktörü, 20.12.2026). İç kod adı FamilyGuard. Tasarım yönü: Soft Premium. Marka adı uygulamada merkezi yönetilecek. App Store ad uygunluğu kayıt sırasında doğrulanacak. |
| Marka tescili | **YAPILMAYACAK** (proje sahibi kararı, 20.12.2026). Ücretsiz ön araştırma **ONAYLANDI** (ürün direktörü): isim kesinleşmeden önce TÜRKPATENT, EUIPO, USPTO, App Store, Google Play ve sosyal medya kullanıcı adları; benzer yazılış ve telaffuzlar dahil. Alan adı yalnızca bilgi amaçlı (Karar 10-D). |
| Hukuki uygunluk | BEKLİYOR |
| Faz D tasarım | DEVAM EDİYOR — proje sahibi ve ürün direktörü ebeveyn ana ekranı için 3 konsept hazırlıyor |
| Üretim kodlaması | BAŞLANMADI |
| App Store yayın onayı | VERİLMEDİ |

## Görev 001 denetimi ile verilen teknik kararlar
1. **Realtime kanal güvenlik sürümü — ONAYLI:** Kanallar `family:<id>:v<n>`; iptalde sürüm atomik olarak değişir; F0-02'ye 12 ek test eklendi.
2. **iOS 17 test stratejisi — KOŞULLU ONAYLI:** iOS 17 simülatörde; arka plan konumu, bölge, pil, yeniden başlatma, zorla kapatma, App Attest, SMS/arama, APNs ve veri koruma testleri yalnızca gerçek cihazda geçerli. Cihazların iOS sürümleri izinsiz değiştirilmez.
3. **Cihaz içi konum ölçümü — HUKUKİ ÖN DEĞERLENDİRMEYE SUNULACAK:** F0-01, F0-08, F0-15, F0-19 için. Hukuki ön değerlendirme bitmeden gerçek konum ölçümü başlamaz; çocuk konumu kullanılmaz; gerçek koordinatlar depoya veya sohbetlere konmaz.

## Takip edilen teknik belirsizlikler (Faz 0 görevlerinde)
| Konu | Görev |
|---|---|
| Zorla kapatma sonrası konum olaylarıyla yeniden başlatma (garanti edilmez) | F0-01, F0-07 |
| Yeniden başlatma → ilk kilit açılışı → bölge izlemenin yeniden etkinleşmesi; doğrulanamazsa metin: "Güvenli bölge bildirimlerinin güncel durumu bilinmiyor." | F0-04, F0-07 |
| App Attest: geçici geliştirme App ID (proje sahibi onayı gerekli), desteklenmeyen cihaz alternatifi, anahtar geçersizliği | F0-05 |
| CLServiceSession **iOS 18+ (iOS 17'de yok — doğrulandı)**; iOS 17 yolu CLLocationManager + CLMonitor + CLBackgroundActivitySession; iOS 18+ bölge güvenilirliği forum riski | F0-01, F0-07, F0-08, F0-15 |
| APNs loc-key + String Catalog; açık/arka plan/kapalı; uygulama dili ≠ cihaz dili; TR/EN/RTL | F0-18 |
| StoreKit 2: Grace Period kuralları doğrulandı (3/16/28 gün, 60 gün billing retry); bildirimlerde grace tarihi boş gelebilir → mutabakat zorunlu; Server Notifications V2 ayrıntıları | F0-13 |
| HetrixTools: ticari kullanım koşulları ve ücretsiz hesap aktiflik şartı; hesap açma proje sahibi onayına bağlı | F0-09 |

## Çalışma düzeni
Claude depoya yazar; ChatGPT yalnızca okur; ürün direktörü kararları proje sahibi aracılığıyla Claude'a iletilir.

## Bekleyen proje sahibi girdileri (sırayla)
1. ~~Mac ortam kontrol komutunun çıktısı~~ ALINDI → `docs/QA/faz0/ORTAM-RAPORU.md` (Xcode 27.2, iOS SDK 27.2; yalnızca iOS 26.5 simülatörü kurulu, iOS 17 simülatörü yok).
   1a. iOS 17 simülatör çalışma zamanı: **ERTELENDİ** (proje sahibi kararı, 25.11.2026 — şu an simülatör çalışması yapılmayacak). İlgili simülatör testleri bekletiliyor; hiçbir görev bu nedenle PASS sayılmaz.
2. Yerel Supabase (OrbStack/Docker) kurulum onayı — **ERTELENDİ** (Supabase konuları en sona bırakıldı, proje sahibi kararı 25.11.2026).
3. Ödünç ikinci iPhone'un modeli ve iOS sürümü — **BEKLİYOR** (cihaz şu an yok; iPhone 8 Plus iOS 17'yi desteklemediği için uygun değil; iPhone 11 ve sonrası veya XS/XR gerekli).
4. Supabase Pro organizasyonu Usage ekranı verileri — **ERTELENDİ** (en sona bırakıldı).

## Faz 0 görev durumu
| Görev | Durum |
|---|---|
| F0-01 … F0-08 | NOT STARTED |
| F0-09 | IN PROGRESS (araştırma) |
| F0-10 | BLOCKED (Pro organizasyon erişimi yok) |
| F0-11 | NOT STARTED |
| F0-12 | **PASS** (ürün direktörü, 20.12.2026) — teknik fizibilite kapsamında kapandı; rapor `docs/QA/faz0/F0-12-MAPKIT-RAPORU.md`, kanıtlar `docs/QA/faz0/F0-12-KANIT/`; 5 zorunlu bulgu `docs/TASARIM-GEREKSINIMLERI.md` ve `docs/QA/URETIM-TEST-GEREKSINIMLERI.md` içinde |
| F0-13 | NOT STARTED |
| F0-14 | IN PROGRESS — test prototipi onaylandı ve yazıldı (`prototypes/F014SOSTest/`); cihaz denemeleri bekleniyor |
| F0-15 … F0-19 | NOT STARTED |
