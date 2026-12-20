import Foundation
import Network
import QuartzCore
import UIKit

/// Ölçümleri toplar: ağ durumu, kare hızı, soğuk açılış, stres testi, olay günlüğü.
/// Günlük bilerek @Published değildir; her satırda ekranın yeniden çizilmesi kare hızı ölçümünü bozardı.
final class TestMonitor: NSObject, ObservableObject {
    @Published private(set) var networkText = "Ölçülüyor…"
    @Published private(set) var fpsText = "-"
    @Published private(set) var renderStart: TimeInterval?
    @Published private(set) var fullRender: TimeInterval?
    @Published private(set) var stressResult: String?
    @Published private(set) var stressRunning = false

    private var logLines: [String] = []
    private let pathMonitor = NWPathMonitor()
    private var lastSatisfied: Bool?

    private var displayLink: CADisplayLink?
    private var frameCount = 0
    private var windowStart: CFTimeInterval = 0
    private var lastTimestamp: CFTimeInterval = 0

    private var recording = false
    private var recordFrames = 0
    private var recordHitches = 0
    private var recordWorstGap: CFTimeInterval = 0
    private var recordStart: CFTimeInterval = 0

    private var renderStartMarked = false
    private var fullRenderMarked = false

    override init() {
        super.init()
        logLines.append(Self.stamp("Uygulama açıldı · \(DeviceInfo.summary)"))
        pathMonitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async { self?.handlePath(path) }
        }
        pathMonitor.start(queue: DispatchQueue(label: "f012.network"))
        startDisplayLink()
    }

    // MARK: Günlük

    private static func stamp(_ message: String) -> String {
        String(format: "[%8.2f sn] ", ProcessClock.sinceStart()) + message
    }

    /// Her iş parçacığından güvenle çağrılabilir; ekranı yeniden çizdirmez.
    func add(_ message: String) {
        let line = Self.stamp(message)
        DispatchQueue.main.async {
            self.logLines.append(line)
            if self.logLines.count > 400 { self.logLines.removeFirst(self.logLines.count - 400) }
        }
    }

    func logSnapshot() -> [String] { logLines }

    func reportText() -> String {
        var lines: [String] = []
        lines.append("F0-12 MapKit test prototipi — kanıt metni")
        lines.append("Cihaz: \(DeviceInfo.summary)")
        lines.append("Ağ: \(networkText)")
        lines.append(coldStartText)
        if let stressResult { lines.append(stressResult) }
        lines.append("")
        lines.append("Olay günlüğü:")
        lines.append(contentsOf: logLines)
        return lines.joined(separator: "\n")
    }

    // MARK: Soğuk açılış

    var coldStartText: String {
        let start = renderStart.map { String(format: "%.2f sn", $0) } ?? "-"
        let full = fullRender.map { String(format: "%.2f sn", $0) } ?? "-"
        return "Soğuk açılış · çizim başladı: \(start) · tamamen çizildi: \(full)"
    }

    /// Harita delegesinden (ana iş parçacığı) çağrılır.
    func markRenderStart() {
        guard !renderStartMarked else { return }
        renderStartMarked = true
        let value = ProcessClock.sinceStart()
        DispatchQueue.main.async { self.renderStart = value }
        add(String(format: "İlk harita çizimi başladı (%.2f sn)", value))
    }

    /// Harita delegesinden (ana iş parçacığı) çağrılır.
    func markFullRender() {
        guard !fullRenderMarked else { return }
        fullRenderMarked = true
        let value = ProcessClock.sinceStart()
        DispatchQueue.main.async { self.fullRender = value }
        add(String(format: "Harita ilk kez TAMAMEN çizildi (%.2f sn)", value))
    }

    // MARK: Ağ

    private func handlePath(_ path: NWPath) {
        let satisfied = path.status == .satisfied
        var kind = "arayüz yok"
        if path.usesInterfaceType(.wifi) {
            kind = "Wi-Fi"
        } else if path.usesInterfaceType(.cellular) {
            kind = "Hücresel"
        } else if path.usesInterfaceType(.wiredEthernet) {
            kind = "Kablolu"
        }
        networkText = satisfied ? "Bağlı (\(kind))" : "BAĞLANTI YOK"
        if lastSatisfied != satisfied {
            add(satisfied ? "AĞ: bağlı (\(kind))" : "AĞ: KESİLDİ")
            lastSatisfied = satisfied
        }
    }

    // MARK: Kare hızı

    private func startDisplayLink() {
        let link = CADisplayLink(target: self, selector: #selector(handleFrame(_:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    @objc private func handleFrame(_ link: CADisplayLink) {
        let now = link.timestamp
        if windowStart == 0 {
            windowStart = now
            lastTimestamp = now
            return
        }
        let gap = now - lastTimestamp
        let expected = max(link.targetTimestamp - link.timestamp, 1.0 / 120.0)
        lastTimestamp = now
        frameCount += 1

        if recording {
            recordFrames += 1
            if gap > expected * 1.5 { recordHitches += 1 }
            if gap > recordWorstGap { recordWorstGap = gap }
        }

        let elapsed = now - windowStart
        if elapsed >= 1.0 {
            let fps = Double(frameCount) / elapsed
            fpsText = String(format: "%.0f fps", fps)
            frameCount = 0
            windowStart = now
        }
    }

    // MARK: Stres testi

    func beginStress() {
        recording = true
        recordFrames = 0
        recordHitches = 0
        recordWorstGap = 0
        recordStart = CACurrentMediaTime()
        stressResult = nil
        stressRunning = true
        add("Stres testi başladı")
    }

    func endStress(markers: Int, zones: Int) {
        recording = false
        stressRunning = false
        let duration = CACurrentMediaTime() - recordStart
        let average = Double(recordFrames) / max(duration, 0.001)
        let text = String(
            format: "Stres: %ld işaret + %ld bölge · %.1f sn · ort. %.0f fps · takılma %ld · en uzun kare %.0f ms",
            markers, zones, duration, average, recordHitches, recordWorstGap * 1000
        )
        stressResult = text
        add(text)
    }
}
