import SwiftUI

struct SettingsView: View {
  @EnvironmentObject var settings: AppSettings
  @EnvironmentObject var browser: BrowserModel
  @Environment(\.dismiss) private var dismiss
  @State private var urlDraft = ""
  @State private var confirmSignOut = false

  private var version: String {
    let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "-"
    let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "-"
    return "\(v) (\(b))"
  }

  var body: some View {
    NavigationStack {
      Form {
        Section {
          TextField(AppSettings.defaultURL, text: $urlDraft)
            .keyboardType(.URL)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .onSubmit(saveURL)
          Button("このURLを開く") {
            saveURL()
            browser.load(settings.home)
            dismiss()
          }
          Button("初期値に戻す") { urlDraft = AppSettings.defaultURL }
            .foregroundStyle(Theme.subtext)
        } header: {
          Text("ホームURL")
        }

        Section {
          Toggle("デスクトップ表示", isOn: $settings.desktopMode)
            .onChange(of: settings.desktopMode) { on in
              browser.apply(desktop: on)
              browser.reload()
            }
        } footer: {
          Text("PC版のレイアウトで表示します。")
        }

        Section {
          Button {
            let url = browser.webView.url ?? settings.home
            UIApplication.shared.open(url)
          } label: {
            Label("Safariで開く", systemImage: "safari")
          }
          Button(role: .destructive) {
            confirmSignOut = true
          } label: {
            Label("ログアウト（データ削除）", systemImage: "rectangle.portrait.and.arrow.right")
          }
        } footer: {
          Text("ログインに失敗するときは「Safariで開く」を使ってください。")
        }

        Section {
          HStack {
            Text("バージョン")
            Spacer()
            Text(version).foregroundStyle(Theme.subtext)
          }
        }
      }
      .scrollContentBackground(.hidden)
      .background(Theme.bg)
      .navigationTitle("設定")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("完了") {
            saveURL()
            dismiss()
          }
        }
      }
      .confirmationDialog("ログイン情報とキャッシュを削除しますか？", isPresented: $confirmSignOut, titleVisibility: .visible) {
        Button("削除する", role: .destructive) {
          browser.signOut(then: settings.home)
          dismiss()
        }
      }
    }
    .onAppear { urlDraft = settings.homeURL }
  }

  private func saveURL() {
    let s = urlDraft.trimmingCharacters(in: .whitespaces)
    settings.homeURL = s.isEmpty ? AppSettings.defaultURL : s
  }
}
