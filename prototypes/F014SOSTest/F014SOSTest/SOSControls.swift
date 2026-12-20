import SwiftUI
import UIKit

/// Yöntem 1: Basılı tutma. Süre dolmadan bırakılırsa iptal sayılır.
struct HoldToTriggerButton: View {
    let duration: Double
    let onStart: () -> Void
    let onCancel: (Double) -> Void
    let onTrigger: () -> Void

    @State private var progress: Double = 0
    @State private var pressing = false
    @State private var triggered = false
    @State private var pressStart: Date?
    @State private var timer: Timer?

    var body: some View {
        ZStack {
            Circle()
                .fill(triggered ? Color.green : Color.red)
                .frame(width: 190, height: 190)
            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 10)
                .frame(width: 214, height: 214)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 214, height: 214)
            Text(label)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .minimumScaleFactor(0.5)
                .padding(24)
        }
        .frame(width: 230, height: 230)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !pressing && !triggered { begin() }
                }
                .onEnded { _ in end() }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("SOS")
        .accessibilityHint(String(format: "Tetiklemek için %.0f saniye basılı tutun", duration))
        .accessibilityAddTraits(.isButton)
    }

    private var label: String {
        if triggered { return "TETİKLENDİ" }
        if pressing { return String(format: "Basılı tut\n%.1f sn", max(0, duration - progress * duration)) }
        return String(format: "SOS\n%.0f sn basılı tut", duration)
    }

    private func begin() {
        pressing = true
        pressStart = Date()
        progress = 0
        onStart()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let newTimer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { _ in
            guard let start = pressStart else { return }
            let elapsed = Date().timeIntervalSince(start)
            progress = min(elapsed / duration, 1)
            if elapsed >= duration { complete() }
        }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    private func complete() {
        timer?.invalidate()
        timer = nil
        triggered = true
        pressing = false
        onTrigger()
    }

    private func end() {
        timer?.invalidate()
        timer = nil
        if pressing, let start = pressStart {
            onCancel(Date().timeIntervalSince(start))
        }
        pressing = false
        pressStart = nil
        progress = 0
        if triggered {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { triggered = false }
        }
    }
}

/// Yöntem 2: Tek dokunuş geri sayımı başlatır; süre içinde İPTAL edilebilir.
struct TapWithCancelButton: View {
    let seconds: Int
    let onStart: () -> Void
    let onCancel: (Double) -> Void
    let onTrigger: () -> Void

    @State private var countdownStart: Date?
    @State private var remaining: Int = 0
    @State private var timer: Timer?
    @State private var triggered = false

    var body: some View {
        VStack(spacing: 16) {
            if countdownStart == nil {
                Button(action: start) {
                    ZStack {
                        Circle()
                            .fill(triggered ? Color.green : Color.red)
                            .frame(width: 190, height: 190)
                        Text(triggered ? "TETİKLENDİ" : "SOS\ndokun")
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white)
                            .minimumScaleFactor(0.5)
                            .padding(24)
                    }
                    .frame(width: 230, height: 230)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("SOS")
                .accessibilityHint("\(seconds) saniyelik geri sayım başlar; bu sürede iptal edebilirsiniz")
            } else {
                ZStack {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 150, height: 150)
                    Text("\(remaining)")
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .monospacedDigit()
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("SOS \(remaining) saniye içinde tetiklenecek")

                Button(role: .cancel, action: cancel) {
                    Text("İPTAL")
                        .font(.title2.bold())
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(.borderedProminent)
                .tint(.gray)
                .accessibilityLabel("SOS'u iptal et")
            }
        }
        .frame(minHeight: 230)
    }

    private func start() {
        countdownStart = Date()
        remaining = seconds
        onStart()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        UIAccessibility.post(notification: .announcement,
                             argument: "SOS \(seconds) saniye içinde tetiklenecek. İptal etmek için İptal düğmesine dokunun.")
        let newTimer = Timer(timeInterval: 1.0, repeats: true) { _ in tick() }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    private func tick() {
        guard countdownStart != nil else { return }
        if remaining <= 1 {
            timer?.invalidate()
            timer = nil
            countdownStart = nil
            triggered = true
            onTrigger()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { triggered = false }
        } else {
            remaining -= 1
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            UIAccessibility.post(notification: .announcement, argument: "\(remaining)")
        }
    }

    private func cancel() {
        timer?.invalidate()
        timer = nil
        if let start = countdownStart {
            onCancel(Date().timeIntervalSince(start))
        }
        countdownStart = nil
        UIAccessibility.post(notification: .announcement, argument: "SOS iptal edildi")
    }
}
