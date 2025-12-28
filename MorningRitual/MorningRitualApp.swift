import SwiftUI

@main
struct MorningRitualApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
            // Inside MorningRitualApp.swift
            .onAppear {
                if let window = NSApplication.shared.windows.first {
                    window.backgroundColor = .clear // Remove default window color
                    window.isOpaque = false // Allow transparency
                    window.styleMask.insert(.fullSizeContentView) // Use every pixel
                    
                    // This removes the "Separator" line that can cause gaps
                    window.titlebarAppearsTransparent = true
                    window.titleVisibility = .hidden
                }
            }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        // Inside MorningRitualApp.swift
    }
}
