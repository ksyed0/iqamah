import CoreGraphics
import SwiftUI
import UIKit
import Testing
@testable import iqamah_iOS

/// i18n Task 13 / spec §6.7 — window size (points) → panel arrangement.
/// Rows mirror the brief's table verbatim; every row resolves with no previous arrangement.
@Suite("PanelArrangement (spec 6.7)")
struct PanelArrangementTests {
    struct Row: CustomStringConvertible, Sendable {
        let width: CGFloat
        let height: CGFloat
        let expected: PanelArrangement
        let note: String
        var description: String { "\(Int(width))x\(Int(height)) \(note)" }
    }

    static let table: [Row] = [
        Row(width: 320, height: 1000, expected: .single, note: "Slide Over"),
        Row(width: 590, height: 834, expected: .single, note: "iPad half Split View"),
        Row(width: 798, height: 834, expected: .stacked, note: "iPad 2/3 Split View"),
        Row(width: 1180, height: 820, expected: .sideBySide, note: "iPad landscape"),
        Row(width: 744, height: 1133, expected: .stacked, note: "iPad mini portrait"),
        Row(width: 466, height: 678, expected: .single, note: "Duo outer screen"),
        Row(width: 669, height: 951, expected: .stacked, note: "Duo inner portrait"),
        Row(width: 951, height: 669, expected: .sideBySide, note: "Duo inner landscape"),
        Row(width: 1280, height: 720, expected: .sideBySide, note: "visionOS compat window"),
        Row(width: 900, height: 450, expected: .single, note: "short Stage Manager window"),
        Row(width: 700, height: 700, expected: .stacked, note: "square"),
    ]

    @Test("table", arguments: table)
    func resolvesTable(_ row: Row) {
        let size = CGSize(width: row.width, height: row.height)
        #expect(PanelArrangement.resolve(size: size, previous: nil) == row.expected)
    }

    // MARK: - Hysteresis: 3% across a boundary keeps `previous`; 10% across switches.

    @Test("width-600 boundary keeps previous within 3%")
    func widthBoundaryHysteresis() {
        // 618 = 600 + 3%: strictly stacked, but a previous single stays single.
        #expect(PanelArrangement.resolve(size: CGSize(width: 618, height: 900), previous: nil) == .stacked)
        #expect(PanelArrangement.resolve(size: CGSize(width: 618, height: 900), previous: .single) == .single)
        // 582 = 600 - 3%: strictly single, but a previous stacked stays stacked.
        #expect(PanelArrangement.resolve(size: CGSize(width: 582, height: 900), previous: nil) == .single)
        #expect(PanelArrangement.resolve(size: CGSize(width: 582, height: 900), previous: .stacked) == .stacked)
        // 10% across switches.
        #expect(PanelArrangement.resolve(size: CGSize(width: 660, height: 900), previous: .single) == .stacked)
        #expect(PanelArrangement.resolve(size: CGSize(width: 540, height: 900), previous: .stacked) == .single)
    }

    @Test("aspect 1.1 boundary keeps previous within 3%")
    func aspectBoundaryHysteresis() {
        // Height 800 → aspect boundary at width 880.
        #expect(PanelArrangement.resolve(size: CGSize(width: 906, height: 800), previous: nil) == .sideBySide)
        #expect(PanelArrangement.resolve(size: CGSize(width: 906, height: 800), previous: .stacked) == .stacked)
        #expect(PanelArrangement.resolve(size: CGSize(width: 854, height: 800), previous: nil) == .stacked)
        #expect(PanelArrangement.resolve(size: CGSize(width: 854, height: 800), previous: .sideBySide) == .sideBySide)
        #expect(PanelArrangement.resolve(size: CGSize(width: 968, height: 800), previous: .stacked) == .sideBySide)
        #expect(PanelArrangement.resolve(size: CGSize(width: 792, height: 800), previous: .sideBySide) == .stacked)
    }

    @Test("height-560 boundary keeps previous within 3%")
    func heightBoundaryHysteresis() {
        #expect(PanelArrangement.resolve(size: CGSize(width: 1000, height: 577), previous: nil) == .sideBySide)
        #expect(PanelArrangement.resolve(size: CGSize(width: 1000, height: 577), previous: .single) == .single)
        #expect(PanelArrangement.resolve(size: CGSize(width: 1000, height: 543), previous: nil) == .single)
        #expect(PanelArrangement.resolve(size: CGSize(width: 1000, height: 543), previous: .sideBySide) == .sideBySide)
        #expect(PanelArrangement.resolve(size: CGSize(width: 1000, height: 616), previous: .single) == .sideBySide)
        #expect(PanelArrangement.resolve(size: CGSize(width: 1000, height: 504), previous: .sideBySide) == .single)
    }

    @Test("an unchanged arrangement is returned as-is")
    func samePreviousIsStable() {
        #expect(PanelArrangement.resolve(size: CGSize(width: 1180, height: 820), previous: .sideBySide) == .sideBySide)
        #expect(PanelArrangement.resolve(size: CGSize(width: 402, height: 874), previous: .single) == .single)
    }

    @Test("far from every boundary, previous is ignored")
    func previousIgnoredFarFromBoundary() {
        #expect(PanelArrangement.resolve(size: CGSize(width: 402, height: 874), previous: .sideBySide) == .single)
        #expect(PanelArrangement.resolve(size: CGSize(width: 1366, height: 1024), previous: .single) == .sideBySide)
    }
}

/// Spec §6.7: iPhone orientations gain landscape, narrowed at runtime to windows whose shorter side ≥ 600 pt.
@Suite("OrientationPolicy (spec 6.7)")
struct OrientationPolicyTests {
    @Test("ordinary iPhones stay portrait-only")
    func phonesPortrait() {
        #expect(OrientationPolicy.mask(idiom: .phone, windowSize: CGSize(width: 402, height: 874)) == .portrait)
        #expect(OrientationPolicy.mask(idiom: .phone, windowSize: CGSize(width: 440, height: 956)) == .portrait)
        #expect(OrientationPolicy.mask(idiom: .phone, windowSize: CGSize(width: 466, height: 678)) == .portrait) // Duo outer
        #expect(OrientationPolicy.mask(idiom: .phone, windowSize: nil) == .portrait)
    }

    @Test("Duo inner screen may rotate, in either orientation of its window")
    func duoInnerRotates() {
        let expected: UIInterfaceOrientationMask = [.portrait, .landscapeLeft, .landscapeRight]
        #expect(OrientationPolicy.mask(idiom: .phone, windowSize: CGSize(width: 669, height: 951)) == expected)
        #expect(OrientationPolicy.mask(idiom: .phone, windowSize: CGSize(width: 951, height: 669)) == expected)
    }

    @Test("iPad keeps every orientation")
    func iPadAll() {
        #expect(OrientationPolicy.mask(idiom: .pad, windowSize: CGSize(width: 320, height: 1000)) == .all)
    }
}

/// i18n Task 13 review: in the two-panel layout only today's table may show NEXT.
@Suite("Next-prayer highlight gating")
struct NextHighlightGatingTests {
    @Test("today's table may mark next; tomorrow's never does")
    func onlyTodayMarksNext() {
        #expect(PrayerTimesTable.canMarkNext(dayOffset: 0))
        #expect(!PrayerTimesTable.canMarkNext(dayOffset: 1))
    }
}

@Suite("Stacked panel split")
struct StackedPanelSplitTests {
    typealias L = TwoPanelPrayerLayout<EmptyView>

    @Test("unmeasured content gets the minimum share on a tall screen")
    func unmeasured() {
        #expect(L.prayersHeight(forTotal: 1400, content: 0) == 630)
    }

    @Test("content in range is used as is")
    func inRange() {
        #expect(L.prayersHeight(forTotal: 1400, content: 700) == 700)
    }

    @Test("tall content is capped at 62% on a tall screen")
    func capsAtShare() {
        #expect(L.prayersHeight(forTotal: 1400, content: 5000) == 868)
    }

    @Test("Panel 2 keeps its minimum height on a Duo-sized screen")
    func nowPanelKeepsMinimum() {
        let total: CGFloat = 800
        let h = L.prayersHeight(forTotal: total, content: 5000)
        #expect(total - h >= L.nowPanelMinimumHeight)
        #expect(h == 420)
    }

    @Test("Panel 1 never drops below 35% even on the shortest stacked window")
    func hardFloor() {
        let total: CGFloat = 450
        #expect(L.prayersHeight(forTotal: total, content: 5000) == (total * L.hardMinPrayersShare).rounded())
    }

    @Test("never negative")
    func negative() {
        #expect(L.prayersHeight(forTotal: -5, content: 10) == 0)
        #expect(L.minPrayersShare < L.maxPrayersShare)
    }
}
