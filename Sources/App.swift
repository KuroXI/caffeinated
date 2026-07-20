import SwiftUI

@main
struct CaffeinatedApp: App {
    @StateObject private var manager = CaffeineManager()
    @StateObject private var updates = UpdateChecker()

    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .environmentObject(manager)
                .environmentObject(updates)
        } label: {
            // The label renders at launch, so its .task runs the update check once.
            Image(systemName: manager.isActive ? "cup.and.saucer.fill" : "cup.and.saucer")
                .task { await updates.check() }
        }
        .menuBarExtraStyle(.window)
    }
}
