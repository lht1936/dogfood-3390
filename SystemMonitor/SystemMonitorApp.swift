import SwiftUI

@main
struct SystemMonitorApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 900, minHeight: 600)
        }
        .defaultSize(width: 1000, height: 700)
        .windowStyle(.titleBar)
        .commands {
            CommandGroup(replacing: .newItem) { }
            
            CommandMenu("查看") {
                Button("刷新") {
                    NotificationCenter.default.post(name: .refreshData, object: nil)
                }
                .keyboardShortcut("r", modifiers: .command)
            }
        }
    }
}

extension Notification.Name {
    static let refreshData = Notification.Name("refreshData")
}
