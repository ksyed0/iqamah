import Foundation

/// Public handle on IqamahCore's resource bundle, which holds the compiled
/// `Localizable.xcstrings` `.lproj` folders. Kept in its own file so `L10n.swift` and
/// `AppLocale.swift` never reference `Bundle.module` and stay compilable into targets
/// that do not link IqamahCore (e.g. IqamahLiveActivity), which supply their own bundle.
public extension L10n {
    static let coreBundle: Bundle = .module
}
