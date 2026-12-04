import SwiftUI
import AppKit

@main
struct RegexCheckApp: App {
    @State private var store = RegexStore()

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup("RegexCheck") {
            ContentView(store: store)
                .frame(minWidth: 860, minHeight: 600)
        }
        .defaultSize(width: 1080, height: 760)
        .commands {
            CommandGroup(after: .saveItem) {
                Button("Save Run to History") {
                    store.saveCurrentToHistory()
                }
                .keyboardShortcut("s", modifiers: .command)
            }
            CommandMenu("View") {
                Button("Toggle Dark Mode") {
                    store.isDarkMode.toggle()
                }
                .keyboardShortcut("d", modifiers: .command)

                Divider()

                ForEach(Array(AppTab.allCases.enumerated()), id: \.element.id) { index, tab in
                    Button(tab.rawValue) {
                        store.selectedTab = tab
                    }
                    .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command)
                }
            }
        }
    }
}
