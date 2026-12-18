import SwiftUI
import WebKit

final class BrowserModel: NSObject, ObservableObject {
  @Published var progress: Double = 0
  @Published var isLoading = false
  @Published var canGoBack = false
  @Published var canGoForward = false
  @Published var firstLoadDone = false
  @Published var errorText: String?
  @Published var popup: PopupItem?

  let webView: WKWebView
  private var observations: [NSKeyValueObservation] = []
  private var started = false
  private var desktop = false

  private static let allowedHostSuffixes = [
    "google.com", "googleusercontent.com", "gstatic.com", "googleapis.com",
    "google.co.jp", "youtube.com", "withgoogle.com"
  ]

  override init() {
    let config = WKWebViewConfiguration()
    config.websiteDataStore = .default()
    config.allowsInlineMediaPlayback = true
    config.mediaTypesRequiringUserActionForPlayback = []
    config.preferences.javaScriptCanOpenWindowsAutomatically = true
    webView = WKWebView(frame: .zero, configuration: config)
    super.init()

    webView.customUserAgent = Self.safariUserAgent
    webView.allowsBackForwardNavigationGestures = true
    webView.isOpaque = false
    webView.backgroundColor = UIColor(Theme.bg)
    webView.scrollView.backgroundColor = UIColor(Theme.bg)
    webView.scrollView.contentInsetAdjustmentBehavior = .automatic
    webView.navigationDelegate = self
    webView.uiDelegate = self
    if #available(iOS 16.4, *) { webView.isInspectable = true }

    let refresh = UIRefreshControl()
    refresh.tintColor = UIColor(Theme.cyan)
    refresh.addTarget(self, action: #selector(pulled(_:)), for: .valueChanged)
    webView.scrollView.refreshControl = refresh

    observations = [
      webView.observe(\.estimatedProgress, options: [.new]) { [weak self] wv, _ in
        DispatchQueue.main.async { self?.progress = wv.estimatedProgress }
      },
      webView.observe(\.isLoading, options: [.new]) { [weak self] wv, _ in
        DispatchQueue.main.async { self?.isLoading = wv.isLoading }
      },
      webView.observe(\.canGoBack, options: [.new]) { [weak self] wv, _ in
        DispatchQueue.main.async { self?.canGoBack = wv.canGoBack }
      },
      webView.observe(\.canGoForward, options: [.new]) { [weak self] wv, _ in
        DispatchQueue.main.async { self?.canGoForward = wv.canGoForward }
      }
    ]
  }

  static var safariUserAgent: String {
    let v = UIDevice.current.systemVersion
    let parts = v.split(separator: ".")
    let short = parts.prefix(2).joined(separator: ".")
    let under = v.replacingOccurrences(of: ".", with: "_")
    let device = UIDevice.current.userInterfaceIdiom == .pad ? "iPad; CPU OS" : "iPhone; CPU iPhone OS"
    return "Mozilla/5.0 (\(device) \(under) like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/\(short) Mobile/15E148 Safari/604.1"
  }

  static func isAllowed(_ url: URL) -> Bool {
    guard let host = url.host?.lowercased() else { return false }
    return allowedHostSuffixes.contains { host == $0 || host.hasSuffix("." + $0) }
  }

  func start(_ url: URL, desktop: Bool) {
    guard !started else { return }
    started = true
    apply(desktop: desktop)
    load(url)
  }

  func load(_ url: URL) {
    errorText = nil
    webView.load(URLRequest(url: url))
  }

  func apply(desktop: Bool) {
    self.desktop = desktop
    webView.customUserAgent = desktop ? nil : Self.safariUserAgent
  }

  func reload() {
    errorText = nil
    if webView.url == nil, let u = lastFailedURL { load(u) } else { webView.reload() }
  }

  func signOut(then url: URL) {
    let store = WKWebsiteDataStore.default()
    store.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast) { [weak self] in
      HTTPCookieStorage.shared.removeCookies(since: .distantPast)
      self?.load(url)
    }
  }

  private var lastFailedURL: URL?

  @objc private func pulled(_ sender: UIRefreshControl) {
    reload()
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { sender.endRefreshing() }
  }

  fileprivate func openExternally(_ url: URL) {
    UIApplication.shared.open(url)
  }
}

struct PopupItem: Identifiable {
  let id = UUID()
  let webView: WKWebView
}

extension BrowserModel: WKNavigationDelegate {
  func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, preferences: WKWebpagePreferences, decisionHandler: @escaping (WKNavigationActionPolicy, WKWebpagePreferences) -> Void) {
    preferences.preferredContentMode = desktop ? .desktop : .mobile
    let decide = { (p: WKNavigationActionPolicy) in decisionHandler(p, preferences) }
    guard let url = action.request.url else { return decide(.allow) }
    let scheme = url.scheme?.lowercased() ?? ""

    if scheme != "http" && scheme != "https" && scheme != "about" && scheme != "blob" && scheme != "data" {
      openExternally(url)
      return decide(.cancel)
    }
    if (scheme == "http" || scheme == "https"),
       action.navigationType == .linkActivated,
       action.targetFrame?.isMainFrame ?? true,
       !Self.isAllowed(url) {
      openExternally(url)
      return decide(.cancel)
    }
    decide(.allow)
  }

  func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    if webView === self.webView {
      withAnimation(.easeOut(duration: 0.35)) { firstLoadDone = true }
    }
  }

  func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
    handle(error, in: webView)
  }

  func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
    handle(error, in: webView)
  }

  func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
    webView.reload()
  }

  private func handle(_ error: Error, in webView: WKWebView) {
    let ns = error as NSError
    if ns.domain == NSURLErrorDomain && ns.code == NSURLErrorCancelled { return }
    if ns.domain == "WebKitErrorDomain" && ns.code == 102 { return }
    guard webView === self.webView else { return }
    lastFailedURL = (ns.userInfo[NSURLErrorFailingURLErrorKey] as? URL) ?? webView.url
    withAnimation { firstLoadDone = true }
    errorText = ns.localizedDescription
  }
}

extension BrowserModel: WKUIDelegate {
  func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
    if let url = action.request.url, url.scheme?.hasPrefix("http") == true, !Self.isAllowed(url) {
      openExternally(url)
      return nil
    }
    let child = WKWebView(frame: .zero, configuration: configuration)
    child.customUserAgent = self.webView.customUserAgent
    child.navigationDelegate = self
    child.uiDelegate = self
    child.isOpaque = false
    child.backgroundColor = UIColor(Theme.bg)
    popup = PopupItem(webView: child)
    return child
  }

  func webViewDidClose(_ webView: WKWebView) {
    if popup?.webView === webView { popup = nil }
  }

  func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
    present(alert: message, cancel: false) { _ in completionHandler() }
  }

  func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
    present(alert: message, cancel: true, completion: completionHandler)
  }

  @available(iOS 15.0, *)
  func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin, initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType, decisionHandler: @escaping (WKPermissionDecision) -> Void) {
    decisionHandler(origin.host.hasSuffix("google.com") ? .grant : .prompt)
  }

  private func present(alert message: String, cancel: Bool, completion: @escaping (Bool) -> Void) {
    let ac = UIAlertController(title: nil, message: message, preferredStyle: .alert)
    if cancel {
      ac.addAction(UIAlertAction(title: "キャンセル", style: .cancel) { _ in completion(false) })
    }
    ac.addAction(UIAlertAction(title: "OK", style: .default) { _ in completion(true) })
    guard let top = Self.topViewController() else { return completion(false) }
    top.present(ac, animated: true)
  }

  static func topViewController() -> UIViewController? {
    let scene = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first { $0.activationState == .foregroundActive }
    var vc = scene?.windows.first { $0.isKeyWindow }?.rootViewController
    while let p = vc?.presentedViewController { vc = p }
    return vc
  }
}
