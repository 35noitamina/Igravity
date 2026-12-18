import SwiftUI
import WebKit

struct WebViewHost: UIViewRepresentable {
  let webView: WKWebView

  func makeUIView(context: Context) -> UIView {
    let container = UIView()
    container.backgroundColor = UIColor(Theme.bg)
    attach(to: container)
    return container
  }

  func updateUIView(_ uiView: UIView, context: Context) {
    if webView.superview !== uiView { attach(to: uiView) }
  }

  private func attach(to container: UIView) {
    webView.removeFromSuperview()
    webView.translatesAutoresizingMaskIntoConstraints = false
    container.addSubview(webView)
    NSLayoutConstraint.activate([
      webView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
      webView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
      webView.topAnchor.constraint(equalTo: container.topAnchor),
      webView.bottomAnchor.constraint(equalTo: container.bottomAnchor)
    ])
  }
}
