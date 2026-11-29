import Foundation

/// The app's brand name, shown in Latin and Arabic (owner decision, EPIC-0019 item 2).
///
/// Use `combined` only where the brand is a standalone title or heading (About, splash,
/// window and popover headers). Running sentences, notification titles and bodies,
/// accessibility labels, widgets and the watch keep the short Latin `displayName`; the App
/// Store / bundle display name is unchanged.
///
/// `combined` starts with the Latin name on purpose: the first strong character makes the
/// text's paragraph direction left-to-right in every UI language, so the title reads
/// "Iqamah · إقامة" the same way under an RTL layout. Never start a *translated sentence*
/// with the Latin brand for the same reason; put a leading U+200E (`leftToRightMark`) in front
/// of a string that must start with the brand and has to stay left-to-right.
public enum Brand {
    public static let displayName = "Iqamah"
    public static let arabicName = "إقامة"
    /// "Iqamah · إقامة" (middle dot U+00B7).
    public static let combined = "\(displayName) \u{00B7} \(arabicName)"
    /// U+200E LEFT-TO-RIGHT MARK, for the rare string that must start with the Latin brand.
    public static let leftToRightMark = "\u{200E}"
}
