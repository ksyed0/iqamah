import IqamahCore
import SwiftUI

/// The brand as a standalone title: "Iqamah · إقامة" (owner decision, EPIC-0019 item 2), shown in
/// every UI language. The Latin name keeps the full title size; the Arabic name sits beside it
/// at a smaller size so the header fits narrow phones. The Latin name comes first, so the text
/// is left-to-right in every language (see `Brand`). VoiceOver reads just "Iqamah".
struct BrandTitle: View {
    var size: CGFloat
    var weight: Font.Weight = .bold

    private var text: AttributedString {
        var latin = AttributedString(Brand.displayName)
        latin.font = .system(size: size, weight: weight, design: .serif)
        var arabic = AttributedString(" \u{00B7} \(Brand.arabicName)")
        arabic.font = .system(size: size * 0.6, weight: weight, design: .serif)
        return latin + arabic
    }

    var body: some View {
        Text(text)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .accessibilityLabel(Brand.displayName)
            .accessibilityIdentifier("brandTitle")
    }
}
