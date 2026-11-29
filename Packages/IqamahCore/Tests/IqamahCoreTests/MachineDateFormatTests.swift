import Foundation
import IqamahCore
import XCTest

final class MachineDateFormatTests: XCTestCase {
    /// 2026-11-27T12:00:00Z
    private var noonUTC: Date { Date(timeIntervalSince1970: 1_795_780_800) }

    func testDayKeyIsPlainGregorianInUTC() {
        XCTAssertEqual(MachineDateFormat.dayKey(noonUTC, timeZone: TimeZone(identifier: "UTC")!), "2026-11-27")
    }

    func testDayKeyHonoursTimeZone() {
        // 12:00Z is already 2026-11-28 in Auckland (UTC+13).
        XCTAssertEqual(MachineDateFormat.dayKey(noonUTC, timeZone: TimeZone(identifier: "Pacific/Auckland")!), "2026-11-28")
    }

    /// Hazard: a plain `DateFormatter` follows locale/calendar, so a Buddhist-calendar
    /// Arabic user would get a different key. `dayKey` must not.
    func testPlainFormatterWithArabicBuddhistDiffersButDayKeyIsStable() {
        let utc = TimeZone(identifier: "UTC")!
        let plain = DateFormatter()
        plain.locale = Locale(identifier: "ar_SA")
        plain.calendar = Calendar(identifier: .buddhist)
        plain.timeZone = utc
        plain.dateFormat = "yyyy-MM-dd"

        let key = MachineDateFormat.dayKey(noonUTC, timeZone: utc)
        XCTAssertNotEqual(plain.string(from: noonUTC), key)

        let posix = DateFormatter()
        posix.locale = Locale(identifier: "en_US_POSIX")
        posix.calendar = Calendar(identifier: .gregorian)
        posix.timeZone = utc
        posix.dateFormat = "yyyy-MM-dd"
        XCTAssertEqual(key, posix.string(from: noonUTC))
        XCTAssertEqual(key, "2026-11-27")
    }
}
