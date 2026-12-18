import Foundation

final class AppSettings: ObservableObject {
  static let defaultURL = "https://antigravity.google.com"

  @Published var homeURL: String {
    didSet { UserDefaults.standard.set(homeURL, forKey: "homeURL") }
  }
  @Published var desktopMode: Bool {
    didSet { UserDefaults.standard.set(desktopMode, forKey: "desktopMode") }
  }

  init() {
    let d = UserDefaults.standard
    homeURL = d.string(forKey: "homeURL") ?? Self.defaultURL
    desktopMode = d.bool(forKey: "desktopMode")
  }

  var home: URL {
    let s = homeURL.trimmingCharacters(in: .whitespaces)
    if let u = URL(string: s), u.scheme == "https" || u.scheme == "http" { return u }
    return URL(string: Self.defaultURL)!
  }
}
