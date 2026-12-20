// F0-12 MapKit test prototipi — üretim kodu DEĞİLDİR.
// Yalnızca yapay koordinatlar kullanır; konum izni istemez; ağa yalnızca Apple Maps karoları için çıkar.

import SwiftUI

@main
struct F012MapTestApp: App {
    init() {
        // Süreç başlangıç zamanını erkenden oku (soğuk açılış ölçümü için).
        _ = ProcessClock.startDate
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
