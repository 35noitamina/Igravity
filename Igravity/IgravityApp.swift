import SwiftUI

@main
struct IgravityApp: App {
  @StateObject private var settings = AppSettings()
  @StateObject private var browser = BrowserModel()

  var body: some Scene {
    WindowGroup {
      RootView()
        .environmentObject(settings)
        .environmentObject(browser)
        .preferredColorScheme(.dark)
        .tint(Theme.accent)
    }
  }
}
