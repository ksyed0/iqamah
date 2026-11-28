import SwiftUI
import IqamahCore

struct HilalCriterionPicker: View {
    @Binding var selectedCriterion: CriterionChoice

    enum CriterionChoice: String, CaseIterable, Identifiable {
        case odeh = "Odeh"
        case yallop = "Yallop"
        case hmnao = "HMNAO"

        var id: String { rawValue }

        /// Localised segment title. `rawValue` stays the identity (criterion author / office name).
        func displayName(language: String) -> String {
            switch self {
            case .odeh:
                L10n.string("hilal.criterion.odeh", language: language, bundle: .main,
                            comment: "Hilal Watch criterion picker segment: Odeh, surname of the astronomer whose crescent-visibility criterion this is. Transliterate the name.")
            case .yallop:
                L10n.string("hilal.criterion.yallop", language: language, bundle: .main,
                            comment: "Hilal Watch criterion picker segment: Yallop, surname of the astronomer whose crescent-visibility criterion this is. Transliterate the name.")
            case .hmnao:
                L10n.string("hilal.criterion.hmnao", language: language, bundle: .main,
                            comment: "Hilal Watch criterion picker segment: HMNAO, abbreviation of HM Nautical Almanac Office. Usually kept as-is.")
            }
        }

        var criterion: any VisibilityCriterion & Sendable {
            switch self {
            case .odeh: OdehCriterion.shared
            case .yallop: YallopCriterion.shared
            case .hmnao: HMNAOCriterion.shared
            }
        }
    }

    var body: some View {
        Picker("Criterion", selection: $selectedCriterion) {
            ForEach(CriterionChoice.allCases) { choice in
                Text(choice.displayName(language: SettingsManager.shared.appLanguage)).tag(choice)
            }
        }
        .pickerStyle(.segmented)
        .frame(maxWidth: 240)
    }
}
