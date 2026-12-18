import SwiftUI

enum Theme {
  static let bg = Color(red: 0.043, green: 0.051, blue: 0.071)
  static let bar = Color(red: 0.075, green: 0.082, blue: 0.106)
  static let line = Color.white.opacity(0.08)
  static let text = Color(white: 0.92)
  static let subtext = Color(white: 0.55)
  static let accent = Color(red: 0.486, green: 0.576, blue: 0.976)
  static let cyan = Color(red: 0.47, green: 0.86, blue: 1.0)
  static let gradient = LinearGradient(
    colors: [Color(red: 0.59, green: 0.51, blue: 1.0), cyan],
    startPoint: .leading,
    endPoint: .trailing
  )
}
