import SwiftUI

/// The only SwiftUI dependency of `L10n`, isolated so `L10n.swift` stays Foundation-only.
public extension L10n {
    /// RTL for `ar ur fa ps` (with any region/script suffix), LTR otherwise.
    /// `"system"` resolves via the first preferred language.
    static func layoutDirection(for language: String) -> LayoutDirection {
        isRightToLeft(language) ? .rightToLeft : .leftToRight
    }
}
