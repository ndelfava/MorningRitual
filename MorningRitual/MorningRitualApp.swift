import SwiftUI

@main
struct MorningRitualApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    if let window = NSApplication.shared.windows.first {
                        // This allows the content to flow all the way to the top edge
                        window.titlebarAppearsTransparent = true
                        window.titleVisibility = .hidden
                        
                        // This removes the line by treating the whole window as one "Full Size" content area
                        window.styleMask.insert(.fullSizeContentView)
                        
                        // This removes the standard "Titlebar" behavior entirely
                        window.isMovableByWindowBackground = true
                        
                        // Ensure the background color doesn't leak through
                        window.backgroundColor = .clear
                    }
                }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
    }
}
