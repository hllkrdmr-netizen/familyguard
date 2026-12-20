import Foundation
import SwiftUI
import UIKit

/// Karşılaştırılan iki tetikleme yöntemi.
enum TriggerMethod: String, CaseIterable, Identifiable {
    case hold = "Basılı tutma"
    case tapCancel = "Dokun + iptal"

    var id: String { rawValue }
}

/// Görev sırasında ölçülen tek bir tetikleme sonucu.
struct TriggerResult: Identifiable {
    let id = UUID()
    let method: TriggerMethod
    let seconds: Double
    let conditions: String
}

/// Yöntem başına sayaçlar.
struct MethodCounters {
    var starts = 0
    var cancels = 0
    var triggers = 0
    var pocketStarts = 0
    var pocketTriggers = 0
}

/// Denemeleri, sayaçları ve olay günlüğünü tutar. Hiçbir veri cihaz dışına çıkmaz.
final class TrialStore: ObservableObject {
    @Published var method: TriggerMethod = .hold
    @Published var holdSeconds: Double = 2.0
    @Published var countdownSeconds: Int = 3
    @Published var oneHand = false
    @Published var dynamicTypeName = "-"

    @Published private(set) var promptDate: Date?
    @Published private(set) var results: [TriggerResult] = []
    @Published private(set) var counters: [TriggerMethod: MethodCounters] = [:]
    @Published private(set) var pocketRemaining: Int?
    @Published private(set) var lastMessage = "Hazır. Hiçbir yere SOS gönderilmez."
    @Published private(set) var triggeredBanner = false

    private var logLines: [String] = []
    private var pocketTimer: Timer?
    private let startDate = Date()

    init() {
        log("Uygulama açıldı · \(DeviceInfo.summary)")
    }

    // MARK: Koşullar

    var voiceOverText: String { UIAccessibility.isVoiceOverRunning ? "açık" : "kapalı" }

    var conditionsText: String {
        "tek el: \(oneHand ? "evet" : "hayır") · VoiceOver: \(voiceOverText) · yazı: \(dynamicTypeName)"
            + (pocketRemaining != nil ? " · CEP TESTİ" : "")
    }

    private func counter(_ method: TriggerMethod) -> MethodCounters {
        counters[method] ?? MethodCounters()
    }

    private func update(_ method: TriggerMethod, _ change: (inout MethodCounters) -> Void) {
        var value = counter(method)
        change(&value)
        counters[method] = value
    }

    // MARK: Görev

    func startPrompt() {
        promptDate = Date()
        lastMessage = "GÖREV: Şimdi SOS'u tetikle (\(method.rawValue))"
        log("Görev başladı · \(method.rawValue) · \(conditionsText)")
        UIAccessibility.post(notification: .announcement, argument: "Şimdi SOS'u tetikleyin")
    }

    // MARK: Düğme olayları

    func recordStart(_ method: TriggerMethod) {
        update(method) { counter in
            counter.starts += 1
            if pocketRemaining != nil { counter.pocketStarts += 1 }
        }
        log("\(method.rawValue): başladı · \(conditionsText)")
    }

    func recordCancel(_ method: TriggerMethod, elapsed: Double) {
        update(method) { $0.cancels += 1 }
        let text = String(format: "%@: iptal / bırakıldı (%.2f sn sonra)", method.rawValue, elapsed)
        lastMessage = text
        log(text + " · " + conditionsText)
    }

    func recordTrigger(_ method: TriggerMethod) {
        update(method) { counter in
            counter.triggers += 1
            if pocketRemaining != nil { counter.pocketTriggers += 1 }
        }
        var text = "\(method.rawValue): TETİKLENDİ (test — gönderilmedi)"
        if let promptDate {
            let seconds = Date().timeIntervalSince(promptDate)
            results.append(TriggerResult(method: method, seconds: seconds, conditions: conditionsText))
            text += String(format: " · görevden tetiklemeye %.2f sn", seconds)
            self.promptDate = nil
        }
        lastMessage = text
        log(text + " · " + conditionsText)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        triggeredBanner = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.triggeredBanner = false
        }
    }

    // MARK: Cep testi (yanlışlıkla tetiklenme)

    func startPocketTest(seconds: Int = 30) {
        guard pocketRemaining == nil else { return }
        pocketRemaining = seconds
        UIApplication.shared.isIdleTimerDisabled = true
        log("Cep testi başladı (\(seconds) sn) · \(method.rawValue)")
        lastMessage = "Cep testi: telefonu ekranı açık cebine koy ve yürü."
        pocketTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tickPocket()
        }
    }

    private func tickPocket() {
        guard let remaining = pocketRemaining else { return }
        if remaining <= 1 {
            pocketTimer?.invalidate()
            pocketTimer = nil
            pocketRemaining = nil
            UIApplication.shared.isIdleTimerDisabled = false
            let value = counter(method)
            let text = "Cep testi bitti · \(method.rawValue) · toplam cep başlama \(value.pocketStarts), cep tetikleme \(value.pocketTriggers)"
            lastMessage = text
            log(text)
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        } else {
            pocketRemaining = remaining - 1
        }
    }

    // MARK: Özet ve günlük

    func summaryLines() -> [String] {
        TriggerMethod.allCases.map { method in
            let c = counter(method)
            let times = results.filter { $0.method == method }.map(\.seconds)
            var line = "\(method.rawValue): başlama \(c.starts) · iptal \(c.cancels) · tetikleme \(c.triggers)"
            if !times.isEmpty {
                let average = times.reduce(0, +) / Double(times.count)
                line += String(format: " · görev n=%ld ort %.2f sn (min %.2f, maks %.2f)",
                               times.count, average, times.min() ?? 0, times.max() ?? 0)
            }
            line += " · cep: başlama \(c.pocketStarts), tetikleme \(c.pocketTriggers)"
            return line
        }
    }

    func log(_ message: String) {
        let stamp = String(format: "[%8.2f sn] ", Date().timeIntervalSince(startDate))
        logLines.append(stamp + message)
        if logLines.count > 500 { logLines.removeFirst(logLines.count - 500) }
    }

    func logSnapshot() -> [String] { logLines }

    func reportText() -> String {
        var lines = ["F0-14 SOS tetikleme test prototipi — kanıt metni",
                     "Cihaz: \(DeviceInfo.summary)",
                     String(format: "Ayarlar: basılı tutma %.1f sn · iptal penceresi %ld sn", holdSeconds, countdownSeconds),
                     ""]
        lines.append("Özet:")
        lines.append(contentsOf: summaryLines())
        lines.append("")
        lines.append("Görev sonuçları:")
        for result in results {
            lines.append(String(format: "%@ · %.2f sn · %@", result.method.rawValue, result.seconds, result.conditions))
        }
        lines.append("")
        lines.append("Olay günlüğü:")
        lines.append(contentsOf: logLines)
        return lines.joined(separator: "\n")
    }
}
