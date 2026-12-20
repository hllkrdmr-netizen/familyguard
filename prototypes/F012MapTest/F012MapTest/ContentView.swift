import SwiftUI
import UIKit

/// Test ekranı. Bu bir tasarım DEĞİLDİR; yalnızca ölçüm ve kontrol düğmeleri içerir.
struct ContentView: View {
    @StateObject private var monitor = TestMonitor()
    @State private var showMembers = true
    @State private var showZones = true
    @State private var showPanel = true
    @State private var panelRespectsLegal = true
    @State private var stressToken = 0
    @State private var showLog = false

    private let panelHeight: CGFloat = 190

    var body: some View {
        ZStack(alignment: .bottom) {
            TestMapView(
                monitor: monitor,
                showMembers: showMembers,
                showZones: showZones,
                bottomInset: (showPanel && panelRespectsLegal) ? panelHeight + 8 : 0,
                stressToken: stressToken
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                statusBar
                Spacer(minLength: 0)
            }

            if showPanel {
                samplePanel
            }
        }
        .sheet(isPresented: $showLog) {
            LogView(lines: monitor.logSnapshot(), report: monitor.reportText())
        }
    }

    // MARK: Üst ölçüm çubuğu

    private var statusBar: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("F0-12 MapKit testi · YAPAY VERİ")
                .font(.caption.bold())
            Text(DeviceInfo.summary)
                .font(.caption2)
            HStack(spacing: 12) {
                Text("Ağ: \(monitor.networkText)")
                Text(monitor.fpsText)
                    .monospacedDigit()
            }
            .font(.caption2)
            Text(monitor.coldStartText)
                .font(.caption2)
                .monospacedDigit()
            if let result = monitor.stressResult {
                Text(result)
                    .font(.caption2.bold())
                    .monospacedDigit()
            }
            HStack(spacing: 8) {
                Button(showPanel ? "Paneli gizle" : "Paneli göster") { showPanel.toggle() }
                Button("Günlük") { showLog = true }
            }
            .font(.caption)
            .buttonStyle(.bordered)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 10)
        .padding(.top, 4)
    }

    // MARK: Örnek alt panel (Apple Maps logosu / yasal bağlantı çakışma testi)

    private var samplePanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Örnek bilgi paneli — tasarım değil")
                .font(.footnote.bold())
            Toggle("10 üye işareti", isOn: $showMembers)
            Toggle("20 güvenli bölge", isOn: $showZones)
            Toggle("Logo ve yasal bağlantıya yer aç", isOn: $panelRespectsLegal)
            Button {
                stressToken += 1
            } label: {
                Text(monitor.stressRunning ? "Stres testi sürüyor…" : "Stres testini başlat (~20 sn)")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(monitor.stressRunning)
        }
        .font(.footnote)
        .padding(12)
        .frame(height: panelHeight)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 10)
    }
}

/// Olay günlüğü ve kanıt metnini kopyalama.
struct LogView: View {
    let lines: [String]
    let report: String
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false

    var body: some View {
        NavigationStack {
            List(Array(lines.enumerated().reversed()), id: \.offset) { item in
                Text(item.element)
                    .font(.caption.monospaced())
            }
            .navigationTitle("Olay günlüğü")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(copied ? "Kopyalandı" : "Kanıtı kopyala") {
                        UIPasteboard.general.string = report
                        copied = true
                    }
                }
            }
        }
    }
}
