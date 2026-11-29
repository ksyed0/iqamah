import IqamahCore
import SwiftUI

/// One-time "translation preview" notice (owner decision F7, option b).
///
/// Shown once per language code, the first time the process runs in a Beta language (explicit
/// pick, applied at the next launch, or reached through System Language). Never for English;
/// never on the watch or in widgets. UI-test launches skip it unless `--show-beta-notice` is
/// passed (see `BetaNotice`). The "seen" record is local `UserDefaults` only.
private struct BetaNoticeModifier: ViewModifier {
    @Environment(\.openURL) private var openURL
    @State private var isPresented = false
    @State private var decided = false

    private var launchLanguage: String { LaunchLanguage.current }
    /// The language the UI is actually in: `"system"` resolved by the one effective-language resolver.
    private var effectiveLanguage: String { L10n.resolvedLanguage(launchLanguage) }

    func body(content: Content) -> some View {
        content
            .onAppear(perform: decideOnce)
            .alert(title, isPresented: $isPresented) {
                Button(reportTitle) {
                    openURL(TranslationIssueLink.url(language: launchLanguage))
                }
                .accessibilityIdentifier("betaNoticeReport")
                Button(okTitle, role: .cancel) {}
                    .accessibilityIdentifier("betaNoticeOK")
            } message: {
                Text(message)
            }
    }

    /// Decide once per process; record "seen" at presentation so any way of dismissing counts.
    private func decideOnce() {
        guard !decided else { return }
        decided = true
        let arguments = ProcessInfo.processInfo.arguments
        guard BetaNotice.shouldPresent(language: effectiveLanguage, arguments: arguments) else { return }
        if !BetaNotice.isForced(arguments: arguments) {
            BetaNoticeStore().markSeen(effectiveLanguage)
        }
        isPresented = true
    }

    private var title: String {
        L10n.string("betaNotice.title", language: launchLanguage, bundle: .main,
                    comment: "Title of the one-time notice shown the first time the app runs in a language whose translation has not had a native-speaker review (Beta).")
    }

    private var message: String {
        L10n.string("betaNotice.message", language: launchLanguage, bundle: .main,
                    comment: "Body of the one-time Beta-language notice: the translation is a preview, may contain errors, and the user can report problems.")
    }

    private var reportTitle: String {
        L10n.string("settings.language.reportIssue", language: launchLanguage, bundle: .main,
                    comment: "Settings > Language: opens a prefilled email to report a wrong or awkward translation.")
    }

    private var okTitle: String {
        L10n.string("betaNotice.ok", language: launchLanguage, bundle: .main,
                    comment: "Button that dismisses the one-time Beta-language notice.")
    }
}

extension View {
    /// Attach the one-time Beta-language preview notice to a main-window root view.
    func betaPreviewNotice() -> some View {
        modifier(BetaNoticeModifier())
    }
}

/// The prefilled "Report a translation issue" `mailto:` link, shared by Settings and the
/// one-time notice.
enum TranslationIssueLink {
    static func url(language: String) -> URL {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String
        let version = build.map { "\(short) (\($0))" } ?? short
        let reported = language == LanguageOption.systemCode
            ? "system (\(L10n.resolvedLanguage(language)))"
            : language
        return TranslationReport.mailtoURL(language: reported, version: version, key: nil)
    }
}
