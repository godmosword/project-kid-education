import SwiftUI

/// 手機沒有中文語音時給大人看的提示。找注音與合體共用。
struct InstallVoiceHint: View {
    var body: some View {
        Text("聽不到聲音？請大人在「設定」安裝中文（台灣）語音")
            .font(PaperCutTheme.font(.body))
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .accessibilityIdentifier("voice.hint")
    }
}
