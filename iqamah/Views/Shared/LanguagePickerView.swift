#if os(macOS)
    import AppKit
#endif
import IqamahCore
import SwiftUI

/// Settings → Language picker (i18n Task 10, spec §6.1 / §6.4 item 6). Shared by macOS and iOS.
/// Rows: "System Language" first, then one row per language the build ships, labelled with its
/// endonym (العربية, Türkçe) and marked Beta until a native review is recorded in
/// `native-reviewed.json`. Step 0 ships English only, so today the rows are System + English.
struct LanguagePickerView: View {
    @Binding var selection: String
    let options: [LanguageOption]

    /// The production rows: languages in both the IqamahCore catalog and the app bundle.
    static var productionOptions: [LanguageOption] {
        LanguageOptions.make(
            supported: LanguageOptions.supportedCodes(core: L10n.coreBundle, app: .main),
            nativeReviewed: LanguageOptions.nativeReviewed()
        )
    }

    private var language: String { LaunchLanguage.current }

    private var selectedOption: LanguageOption? { options.first { $0.code == selection } }

    var body: some View {
        Picker(selection: $selection) {
            ForEach(options) { option in
                Text(rowTitle(option)).tag(option.code)
            }
        } label: {
            HStack(spacing: 6) {
                Text(L10n.string("settings.language.title", language: language, bundle: L10n.coreBundle,
                                 comment: "Settings: label of the in-app language picker."))
                if selectedOption?.isBeta == true {
                    BetaBadge(title: betaTitle)
                }
            }
        }
        .pickerStyle(.menu)
        .accessibilityIdentifier("languagePicker")
    }

    private var betaTitle: String {
        L10n.string("settings.language.beta", language: language, bundle: .main,
                    comment: "Settings > Language: badge on a language whose translation has not had a native-speaker review yet. Keep very short.")
    }

    /// Menu rows can only show text, so the Beta mark is part of the row title.
    private func rowTitle(_ option: LanguageOption) -> String {
        if option.isSystem {
            let title = L10n.string("settings.language.system", language: language, bundle: L10n.coreBundle,
                                    comment: "Settings: language picker option that follows the device language.")
            // F7 (a): when System resolves to a Beta language, the System row says so too.
            return systemResolvesToBeta ? betaRowTitle(title) : title
        }
        guard option.isBeta else { return option.endonym }
        return betaRowTitle(option.endonym)
    }

    private func betaRowTitle(_ name: String) -> String {
        let format = L10n.string("settings.language.betaRow", language: language, bundle: .main,
                                 comment: "Settings > Language menu row for a Beta (not yet natively reviewed) language; %@ is the language's own name, e.g. 'Türkçe · Beta'.")
        return String(format: format, name)
    }

    /// True when choosing "System Language" gives a Beta language: what System resolves to
    /// (the one effective-language resolver) is a Beta row of the picker. For a user on System
    /// that is their effective language; for a user who picked a language explicitly it still
    /// tells them what System would give. Same Beta rule as the rows themselves.
    private var systemResolvesToBeta: Bool {
        let effective = L10n.resolvedLanguage(LanguageOption.systemCode)
        return options.first { $0.code == effective }?.isBeta == true
    }
}

/// Small capsule badge ("Beta") next to the picker label.
private struct BetaBadge: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 1)
            .foregroundStyle(.secondary)
            .background(Capsule().strokeBorder(.secondary, lineWidth: 1))
            .accessibilityIdentifier("languageBetaBadge")
    }
}

/// The Settings → Language section body: fallback notice, picker, "applies after restart" note,
/// and "Report a translation issue". `selection` is the sheet's draft (committed on Save).
struct LanguageSettingsSection: View {
    @Binding var selection: String
    @ObservedObject var settings: SettingsManager

    private var language: String { LaunchLanguage.current }

    var body: some View {
        if settings.languageFallbackNotice {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "info.circle").foregroundStyle(.secondary)
                Text(L10n.string("settings.language.fallbackNotice", language: language, bundle: .main,
                                 comment: "Settings > Language: one-line notice when the language chosen on another device is not available in this version, so the app uses the system language."))
                    .font(.caption)
                    .lineLimit(2)
                Spacer(minLength: 0)
                Button {
                    settings.languageFallbackNotice = false
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.string("settings.language.dismissNotice", language: language, bundle: .main,
                                                comment: "Settings > Language: accessibility label of the button that hides the language-fallback notice."))
                .accessibilityIdentifier("languageFallbackDismiss")
            }
            .accessibilityIdentifier("languageFallbackNotice")
        }

        LanguagePickerView(selection: $selection, options: LanguagePickerView.productionOptions)

        if selection != language {
            Text(applyNote)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("languageRestartNote")
        }

        Link(destination: reportURL) {
            Label(L10n.string("settings.language.reportIssue", language: language, bundle: .main,
                              comment: "Settings > Language: opens a prefilled email to report a wrong or awkward translation."),
                  systemImage: "envelope")
        }
        .accessibilityIdentifier("reportTranslationIssue")
    }

    private var applyNote: String {
        #if os(macOS)
            L10n.string("settings.language.restartNote.macOS", language: language, bundle: .main,
                        comment: "macOS Settings > Language: shown when a different language is picked; it takes effect after Iqamah restarts.")
        #else
            L10n.string("settings.language.nextLaunchNote.iOS", language: language, bundle: .main,
                        comment: "iOS Settings > Language: shown when a different language is picked; it takes effect the next time the app is opened.")
        #endif
    }

    private var reportURL: URL { TranslationIssueLink.url(language: language) }
}

#if os(macOS)
    /// macOS "Restart to apply" prompt after a language change is saved (spec §6.1).
    enum LanguageRestartPrompt {
        @MainActor
        static func present() {
            let language = LaunchLanguage.current
            let alert = NSAlert()
            alert.messageText = L10n.string("settings.language.restartAlert.title", language: language, bundle: .main,
                                            comment: "macOS alert title after the app language is changed in Settings.")
            alert.informativeText = L10n.string("settings.language.restartAlert.message", language: language, bundle: .main,
                                                comment: "macOS alert body after the app language is changed: the new language is used once Iqamah restarts.")
            alert.addButton(withTitle: L10n.string("settings.language.restartAlert.restartNow", language: language, bundle: .main,
                                                   comment: "macOS restart-to-apply alert: button that quits and reopens Iqamah now."))
            alert.addButton(withTitle: L10n.string("settings.language.restartAlert.later", language: language, bundle: .main,
                                                   comment: "macOS restart-to-apply alert: button that keeps the current language until the next launch."))
            guard alert.runModal() == .alertFirstButtonReturn else { return }
            relaunch()
        }

        /// Opens a fresh instance of this app, then quits the current one.
        @MainActor
        private static func relaunch() {
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.createsNewApplicationInstance = true
            NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: configuration) { _, error in
                guard error == nil else { return }
                DispatchQueue.main.async { NSApplication.shared.terminate(nil) }
            }
        }
    }
#endif
