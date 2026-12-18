import SwiftUI
import WebKit

struct RootView: View {
  @EnvironmentObject var settings: AppSettings
  @EnvironmentObject var browser: BrowserModel
  @State private var showSettings = false

  var body: some View {
    ZStack {
      Theme.bg.ignoresSafeArea()

      VStack(spacing: 0) {
        ZStack(alignment: .top) {
          WebViewHost(webView: browser.webView)
          ProgressLine(progress: browser.progress, visible: browser.isLoading)
          if let err = browser.errorText {
            ErrorPanel(message: err) { browser.reload() }
          }
        }
        BottomBar(showSettings: $showSettings)
      }

      if !browser.firstLoadDone {
        SplashView().transition(.opacity)
      }
    }
    .onAppear { browser.start(settings.home, desktop: settings.desktopMode) }
    .sheet(isPresented: $showSettings) {
      SettingsView()
        .environmentObject(settings)
        .environmentObject(browser)
    }
    .sheet(item: $browser.popup) { item in
      PopupView(webView: item.webView) { browser.popup = nil }
    }
  }
}

struct ProgressLine: View {
  let progress: Double
  let visible: Bool

  var body: some View {
    GeometryReader { geo in
      Rectangle()
        .fill(Theme.gradient)
        .frame(width: geo.size.width * progress, height: 2)
        .opacity(visible ? 1 : 0)
        .animation(.easeOut(duration: 0.2), value: progress)
        .animation(.easeOut(duration: 0.3), value: visible)
    }
    .frame(height: 2)
    .allowsHitTesting(false)
  }
}

struct BottomBar: View {
  @EnvironmentObject var settings: AppSettings
  @EnvironmentObject var browser: BrowserModel
  @Binding var showSettings: Bool

  var body: some View {
    HStack {
      barButton("chevron.left", enabled: browser.canGoBack) { browser.webView.goBack() }
      Spacer()
      barButton("chevron.right", enabled: browser.canGoForward) { browser.webView.goForward() }
      Spacer()
      barButton("house", enabled: true) { browser.load(settings.home) }
      Spacer()
      barButton(browser.isLoading ? "xmark" : "arrow.clockwise", enabled: true) {
        if browser.isLoading { browser.webView.stopLoading() } else { browser.reload() }
      }
      Spacer()
      barButton("gearshape", enabled: true) { showSettings = true }
    }
    .padding(.horizontal, 28)
    .padding(.top, 8)
    .padding(.bottom, 4)
    .background(
      Theme.bar
        .overlay(Rectangle().fill(Theme.line).frame(height: 0.5), alignment: .top)
        .ignoresSafeArea(edges: .bottom)
    )
  }

  private func barButton(_ icon: String, enabled: Bool, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Image(systemName: icon)
        .font(.system(size: 18, weight: .medium))
        .frame(width: 40, height: 34)
    }
    .foregroundStyle(enabled ? Theme.text : Theme.subtext.opacity(0.5))
    .disabled(!enabled)
  }
}

struct ErrorPanel: View {
  let message: String
  let retry: () -> Void

  var body: some View {
    VStack(spacing: 14) {
      Image(systemName: "wifi.exclamationmark")
        .font(.system(size: 36))
        .foregroundStyle(Theme.cyan)
      Text("読み込めませんでした")
        .font(.headline)
        .foregroundStyle(Theme.text)
      Text(message)
        .font(.footnote)
        .foregroundStyle(Theme.subtext)
        .multilineTextAlignment(.center)
      Button("再読み込み", action: retry)
        .buttonStyle(.borderedProminent)
    }
    .padding(28)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Theme.bg)
  }
}

struct SplashView: View {
  @State private var float = false

  var body: some View {
    ZStack {
      Theme.bg.ignoresSafeArea()
      VStack(spacing: 22) {
        ZStack {
          Ellipse()
            .stroke(Theme.cyan, lineWidth: 5)
            .frame(width: 140, height: 46)
            .rotationEffect(.degrees(-28))
          Circle()
            .fill(Theme.gradient)
            .frame(width: 58, height: 58)
            .offset(y: float ? -10 : 4)
        }
        .frame(height: 120)
        Text("Igravity")
          .font(.system(size: 26, weight: .semibold, design: .rounded))
          .foregroundStyle(Theme.text)
        ProgressView().tint(Theme.subtext)
      }
    }
    .onAppear {
      withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { float = true }
    }
  }
}

struct PopupView: View {
  let webView: WKWebView
  let close: () -> Void

  var body: some View {
    NavigationStack {
      WebViewHost(webView: webView)
        .ignoresSafeArea(edges: .bottom)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) {
            Button("閉じる", action: close)
          }
        }
        .toolbarBackground(Theme.bar, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
  }
}
