// F0-14 SOS tetikleme yöntemi test prototipi — üretim kodu DEĞİLDİR.
// Hiçbir yere SOS, bildirim veya mesaj göndermez. Konum, ağ ve sunucu kullanmaz.

import SwiftUI

@main
struct F014SOSTestApp: App {
    @StateObject private var store = TrialStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
