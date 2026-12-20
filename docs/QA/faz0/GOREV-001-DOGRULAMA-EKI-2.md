# FAMILYGUARD — GÖREV 001 DOĞRULAMA EKİ 2

**Tarih:** 20 Aralık 2026
**Konu:** Açık kalan iki belge doğrulaması — CLServiceSession (iOS 17 uyumu) ve StoreKit 2 / Billing Grace Period
**Yöntem:** Apple Developer Documentation Markdown sürümleri ve App Store Connect Yardım sayfaları; destekleyici olarak Apple Developer Forums.
**Faz 0 ilerlemesi:** 0/19 PASS. Belge doğrulaması teknik test değildir.

---

## 1. CLServiceSession ve iOS 17

### 1.1 Doğrulanan bilgiler
| API | Resmî kullanılabilirlik | iOS 17'de var mı |
|---|---|---|
| `CLBackgroundActivitySession` | iOS 17.0+ | ✅ Evet |
| `CLServiceSession` | **iOS 18.0+** | ❌ **Hayır** |

- `CLBackgroundActivitySession`: Arka planda kullanımı gösteren görsel bir gösterge yönetir. "Kullanırken" yetkili bir uygulamanın arka planda konum güncellemesi ve izleme olayı almasını sağlar.
- `CLServiceSession`: Uygulamanın belirli bir iş akışı için hangi konum yetkisine (ör. "her zaman") ihtiyaç duyduğunu Core Location'a bildiren nesnedir. **Yalnızca iOS 18 ve sonrasında vardır.**

Kaynaklar:
- https://developer.apple.com/documentation/corelocation/clbackgroundactivitysession-3mzv3
- https://developer.apple.com/documentation/corelocation/clservicesession-2ddhd
- https://developer.apple.com/documentation/corelocation/clservicesession-pt7n

### 1.2 Sonuç
- Görev 001 Doğrulama Eki'ndeki "CLServiceSession iOS 17 uyumu BELİRSİZ" kaydı kapatılır: **iOS 17'de yoktur.**
- Ürün direktörü kararı D-26 gereği `CLServiceSession` yalnızca `if #available(iOS 18, *)` kontrolüyle kullanılabilir.
- iOS 17 yolu: `CLLocationManager` (standart güncellemeler, significant change, visits), `CLMonitor` ve `CLBackgroundActivitySession` (hepsi iOS 17'de mevcut).
- İki yollu mimari (iOS 17 / iOS 18+) F0-01 ve F0-07'de ayrı ayrı test edilmelidir.

### 1.2a Açık ve örtük oturum (ürün direktörü kararı, 20.12.2026)
Apple iOS 18'de açık (`CLServiceSession` nesnesi) ve örtük (konum API'si kullanılırken sistemin oluşturduğu) oturumları destekler. Açık oturumun her durumda zorunlu olduğu varsayılmayacak; **F0-07'de iki davranış karşılaştırılacaktır.** Kaynak: https://developer.apple.com/videos/play/wwdc2024/10212/

### 1.3 ⚠️ Risk — iOS 18 ve sonrasında bölge izleme güvenilirliği (BELİRSİZ)
Apple Developer Forums'ta birden çok geliştirici şunları bildirmiştir:
- iOS 18 sonrasında CLMonitor ile giriş/çıkış olaylarının güvenilirliğinin düştüğü ve aktif bir `CLServiceSession` gerekmiş gibi göründüğü.
- iOS 26 güncellemelerinden sonra `didVisit` olaylarının güvenilir biçimde gelmediği (başlık: "CLLocationManager didVisit no longer invoked reliably after iOS 26 updates", Ekim 2025). **Doğrudan başlık bağlantısı bulunamadı;** yalnızca forumun konu listesi sayfalarında görüldü. Bu nedenle BELİRSİZ risk olarak kalır.

Bunlar forum bildirimleridir; Apple'ın resmî kabulü değildir. Apple DTS mühendisi bir başlıkta davranışın eski API'lerle büyük ölçüde aynı olduğunu söylemiştir. **Etkisi:** F0-07 (bölge bütçesi), F0-08 (bölge doğruluğu) ve F0-15 (hareketsizlik bilgisi için Visits) testleri iOS 17 ve güncel iOS'ta ayrı ayrı yapılmalıdır. Şartnamedeki "%90 / 5 dk" hedefi gerçek cihazda ölçülmeden kabul edilmemelidir.

Kaynaklar:
- https://developer.apple.com/forums/thread/768373
- https://developer.apple.com/forums/thread/757363
- https://developer.apple.com/forums/tags/core-location/?page=3 (didVisit başlığının listelendiği sayfa)

---

## 2. StoreKit 2 — Billing Grace Period

### 2.1 Doğrulanan bilgiler
- Billing Grace Period App Store Connect'te **uygulama bazında** açılır ve uygulamadaki bütün otomatik yenilenen aboneliklere uygulanır; tek bir ürün için ayrı ayarlanamaz.
- Süre seçenekleri: **3, 16 veya 28 gün** (aylık ve yıllık aboneliklerde seçilen süre aynen uygulanır).
- 3/16/28 gün süre seçimi production ürünlerine uygulanır; sandbox'ta yenileme hızları ayrıca ayarlanır.
- **Yenileme türü (adım 5):** "Bütün yenilemeler" (ücretsiz deneme veya teklifin ücretliye geçişi dahil) ya da "Yalnızca ücretliden ücretliye yenilemeler".
- **Sunucu ortamı (adım 6) — DÜZELTME:** Grace Period yalnızca iki biçimde açılabilir: **"Yalnızca Sandbox"** veya **"Production ve Sandbox"**. Ürün direktörü kararı: önce yalnızca Sandbox'ta açılıp test edilecek.
- Ödeme sorunu yaşayan abonelik, App Store'un **60 güne kadar** yenilemeyi denediği "billing retry" durumuna girer. Grace Period yalnızca bu sürenin başındaki erişim penceresidir.
- Uygulama, kullanıcıyı cihazdaki ödeme bilgileri sayfasına yönlendirebilir: `https://apps.apple.com/account/billing`
- StoreKit 2'de grace period bitiş tarihi `Product.SubscriptionInfo.RenewalInfo.gracePeriodExpirationDate` alanından okunur.

Kaynaklar:
- https://developer.apple.com/help/app-store-connect/manage-subscriptions/enable-billing-grace-period-for-auto-renewable-subscriptions
- https://developer.apple.com/documentation/storekit/handling-subscriptions-billing
- https://developer.apple.com/documentation/storekit/reducing-involuntary-subscriber-churn
- https://developer.apple.com/documentation/storekit/product/subscriptioninfo/renewalinfo/graceperiodexpirationdate

### 2.2 ⚠️ Uygulama riskleri (forum bildirimleri — BELİRSİZ)
1. Production'da `DID_FAIL_TO_RENEW` / `GRACE_PERIOD` bildiriminin **`gracePeriodExpiresDate` alanı boş** gelebildiği bildirilmiştir.
2. Grace Period açık olduğu halde bildirimlerde grace bilgisinin gelmediği ve `GRACE_PERIOD_EXPIRED` bildiriminin hiç ulaşmadığı vakalar bildirilmiştir.

**Sonuç:** Sunucu, Premium hakkını **yalnızca bildirimlere dayanarak** hesaplamamalıdır. Şartnamedeki "periyodik mutabakat" ve "açılışta yeniden doğrulama" kuralları (M07 madde 47) bu nedenle zorunludur. Grace bilgisi eksik gelirse hak, App Store Server API ile doğrulanana kadar mağaza hakkı korunacak biçimde güvenli tarafta tutulmalı; ancak FamilyGuard kendi doğrulanmamış süresini üretmemelidir (M07 madde 25).

Kaynaklar:
- https://developer.apple.com/forums/thread/792548
- https://developer.apple.com/forums/thread/756384

### 2.2a Premium erişimi — App Store Server API durum kodları (ürün direktörü kararı, 20.12.2026)
| Durum kodu | Anlamı | Premium erişimi |
|---|---|---|
| 1 | Active | Açık |
| 2 | Expired | Kapalı |
| 3 | Billing Retry | **Tek başına hak sağlamaz** |
| 4 | Billing Grace Period | Açık |
| 5 | Revoked | Kapalı |

- Eksik veya geç gelen bildirim kullanıcının hakkını yanlışlıkla kesmemelidir; ancak doğrulama başarısızlığı **süresiz Premium erişimine dönüşmemelidir**. Esas alınan, App Store Server API'nin döndürdüğü durumdur.
- Kaynak: https://developer.apple.com/documentation/appstoreserverapi/status

### 2.3 Proje sahibi kararı gerektiren ayar (ürün kararı değil, yapılandırma)
Grace Period süresi (3 / 16 / 28 gün), yenileme türü ve sunucu ortamı App Store Connect'te seçilecektir; önce "Yalnızca Sandbox". Şartname süre belirtmez. Seçim, App Store Connect uygulama kaydı oluşturulduktan sonra (marka kesinleşince) yapılacaktır. **Şimdi bir işlem yapılmayacaktır.**

### 2.4 Hâlâ doğrulanmayanlar
- App Store Server Notifications V2'nin bütün bildirim türleri ve alt türleri.
- `appAccountToken`, `showManageSubscriptions`, `beginRefundRequest` ayrıntıları.
Bunlar F0-13 sandbox testleri sırasında doğrulanacaktır.

---

## 3. Durum güncellemesi
| Konu | Önceki | Şimdi |
|---|---|---|
| CLServiceSession iOS 17 uyumu | BELİRSİZ | **DOĞRULANDI — iOS 18+; iOS 17'de yok** |
| StoreKit 2 / Billing Grace Period | Doğrulanmadı | **Kısmen DOĞRULANDI** (Grace Period kuralları); bildirim ayrıntıları F0-13'te |
