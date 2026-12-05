import SwiftUI

@main
struct ChinaPaymentSimulatorApp: App {
    @StateObject private var store = SimulatorStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(Color(red: 0.08, green: 0.48, blue: 0.88))
        }
    }
}
