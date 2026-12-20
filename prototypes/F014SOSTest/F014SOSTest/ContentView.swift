import SwiftUI
import UIKit

/// Test ekranı. Bu bir tasarım DEĞİLDİR; yalnızca deneme ve ölçüm için standart öğeler içerir.
struct ContentView: View {
    @EnvironmentObject private var store: TrialStore
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showSettings = false
    @State private var showResults = false

    var body: some View {
        VStack(spacing: 12) {
            header

            Picker("Yöntem", selection: $store.method) {
                ForEach(TriggerMethod.allCases) { method in
                    Text(method.rawValue).tag(method)
                }
            }
            .pickerStyle(.segmented)
            .disabled(store.pocketRemaining != nil || store.seriesRemaining != nil)

            HStack(spacing: 8) {
                Button(store.seriesRemaining.map { "Seri: kalan \($0)" } ?? "5 görevlik seri") {
                    store.startSeries()
                }
                .buttonStyle(.borderedProminent)
                .disabled(store.seriesRemaining != nil || store.pocketRemaining != nil)
                Button(store.pocketRemaining.map { "Cep testi \($0)" } ?? "Cep testi (30 sn)") {
                    store.startPocketTest()
                }
                .buttonStyle(.bordered)
                .disabled(store.pocketRemaining != nil)
            }
            .font(.callout)

            Spacer(minLength: 0)

            promptIndicator
                .frame(height: 64)   // sabit yükseklik: görev çıkınca düğme yer değiştirmesin

            sosControl
                .id(controlID)

            Spacer(minLength: 0)

            Text(store.lastMessage)
                .font(.footnote)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            HStack(spacing: 8) {
                Button("Ayarlar") { showSettings = true }
                Button("Sonuçlar") { showResults = true }
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .overlay(alignment: .top) {
            if store.triggeredBanner {
                Text("TETİKLENDİ — test, hiçbir yere gönderilmedi")
                    .font(.headline)
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(.green, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)
                    .padding(.horizontal)
            }
        }
        .onAppear { store.dynamicTypeName = String(describing: dynamicTypeSize) }
        .onChange(of: dynamicTypeSize) { _, newValue in
            store.dynamicTypeName = String(describing: newValue)
        }
        .sheet(isPresented: $showSettings) { SettingsView().environmentObject(store) }
        .sheet(isPresented: $showResults) {
            ResultsView(summary: store.summaryLines(),
                        results: store.results,
                        log: store.logSnapshot(),
                        report: store.reportText())
        }
    }

    /// Ayar değişince düğmenin iç durumu sıfırlansın.
    private var controlID: String {
        "\(store.method.rawValue)-\(store.holdSeconds)-\(store.countdownSeconds)"
    }

    /// Görev göstergesi: seri sırasında "ŞİMDİ TETİKLE" büyük ve turuncu çıkar.
    @ViewBuilder
    private var promptIndicator: some View {
        if store.promptDate != nil {
            Text("ŞİMDİ TETİKLE")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(.orange, in: RoundedRectangle(cornerRadius: 14))
        } else if store.waitingForPrompt {
            Text("Bekle…")
                .font(.title2.bold())
                .foregroundStyle(.secondary)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
        } else {
            Color.clear
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("F0-14 SOS testi · HİÇBİR YERE GÖNDERİLMEZ")
                .font(.caption.bold())
            Text(DeviceInfo.summary)
                .font(.caption2)
            Text(store.conditionsText)
                .font(.caption2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private var sosControl: some View {
        switch store.method {
        case .hold:
            HoldToTriggerButton(
                duration: store.holdSeconds,
                onStart: { store.recordStart(.hold) },
                onCancel: { store.recordCancel(.hold, elapsed: $0) },
                onTrigger: { store.recordTrigger(.hold) }
            )
        case .tapCancel:
            TapWithCancelButton(
                seconds: store.countdownSeconds,
                onStart: { store.recordStart(.tapCancel) },
                onCancel: { store.recordCancel(.tapCancel, elapsed: $0) },
                onTrigger: { store.recordTrigger(.tapCancel) }
            )
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject private var store: TrialStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Basılı tutma süresi") {
                    Picker("Süre", selection: $store.holdSeconds) {
                        Text("2 sn").tag(2.0)
                        Text("3 sn").tag(3.0)
                    }
                    .pickerStyle(.segmented)
                }
                Section("İptal penceresi") {
                    Picker("Süre", selection: $store.countdownSeconds) {
                        Text("3 sn").tag(3)
                        Text("5 sn").tag(5)
                    }
                    .pickerStyle(.segmented)
                }
                Section("Deneme koşulu") {
                    Toggle("Tek el kullanımı", isOn: $store.oneHand)
                    Text("VoiceOver ve yazı boyutu otomatik okunur. VoiceOver: \(store.voiceOverText)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Bitti") { dismiss() }
                }
            }
        }
    }
}

struct ResultsView: View {
    let summary: [String]
    let results: [TriggerResult]
    let log: [String]
    let report: String
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false

    var body: some View {
        NavigationStack {
            List {
                Section("Özet") {
                    ForEach(summary, id: \.self) { line in
                        Text(line).font(.footnote)
                    }
                }
                Section("Görev sonuçları (\(results.count))") {
                    ForEach(results) { result in
                        Text(String(format: "%@ · tepki %@ sn · toplam %.2f sn · %@", result.method.rawValue, result.reaction.map { String(format: "%.2f", $0) } ?? "-", result.seconds, result.conditions))
                            .font(.caption)
                    }
                }
                Section("Olay günlüğü") {
                    ForEach(Array(log.enumerated().reversed()), id: \.offset) { item in
                        Text(item.element).font(.caption.monospaced())
                    }
                }
            }
            .navigationTitle("Sonuçlar")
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
