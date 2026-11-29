#if os(iOS)
    import SwiftUI

    /// Panel 1's scroll content reports its natural height through this key.
    struct PanelContentHeightKey: PreferenceKey {
        static var defaultValue: CGFloat { 0 }
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
            value = max(value, nextValue())
        }
    }

    /// The iPad / iPhone Duo inner-screen / visionOS-compat Times layout (spec §6.7):
    /// Panel 1 is the prayer list (today, tomorrow, Sunnah), Panel 2 is `NowAndDirectionPanel`.
    /// `.sideBySide` puts them leading/trailing (mirrors under RTL); `.stacked` puts Panel 1 on top.
    /// `.single` is never passed here — `PrayerTimesView` keeps its one-column body for that.
    struct TwoPanelPrayerLayout<PrayerList: View>: View {
        let arrangement: PanelArrangement
        let prayerList: PrayerList
        let nowPanel: NowAndDirectionPanel
        /// Natural height of Panel 1's scroll content, reported by `PanelContentHeightKey`.
        @State private var contentHeight: CGFloat = 0

        static var prayersPanelID: String { "panel-prayers" }
        static var nowPanelID: String { "panel-now" }

        init(arrangement: PanelArrangement, nowPanel: NowAndDirectionPanel,
             @ViewBuilder prayerList: () -> PrayerList) {
            self.arrangement = arrangement
            self.nowPanel = nowPanel
            self.prayerList = prayerList()
        }

        var body: some View {
            Group {
                if arrangement == .sideBySide {
                    HStack(alignment: .top, spacing: 0) {
                        prayersPanel
                        Divider()
                        now
                    }
                } else {
                    // Stacked: the prayer list needs more height than the Now/Qibla panel (two
                    // columns of six rows plus a Sunnah peek), so it gets the larger share.
                    GeometryReader { geo in
                        VStack(spacing: 0) {
                            prayersPanel
                                .frame(height: Self.prayersHeight(forTotal: geo.size.height,
                                                                  content: contentHeight))
                            Divider()
                            now
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }

        /// Bounds on the share of the stacked height given to Panel 1 (prayers).
        static var minPrayersShare: CGFloat { 0.45 }
        static var maxPrayersShare: CGFloat { 0.62 }
        /// Height Panel 2 always keeps (hero card, bearing and a usable compass).
        static var nowPanelMinimumHeight: CGFloat { 380 }
        /// Panel 1 never drops below this share, even when Panel 2's minimum asks for more.
        static var hardMinPrayersShare: CGFloat { 0.35 }

        /// Panel 1 takes what its content needs, within 45–62% of the height, so a tall iPad shows
        /// no empty band under the Sunnah rows. Panel 2 keeps at least `nowPanelMinimumHeight`
        /// (so the compass stays usable on a Duo-sized screen), but Panel 1 keeps at least 35%.
        /// `content` 0 (not measured yet) gives the minimum share.
        static func prayersHeight(forTotal total: CGFloat, content: CGFloat) -> CGFloat {
            let t = max(total, 0)
            let cap = max(min(t * maxPrayersShare, t - nowPanelMinimumHeight), t * hardMinPrayersShare)
            let floor = min(t * minPrayersShare, cap)
            return min(max(content, floor), cap).rounded()
        }

        private var prayersPanel: some View {
            prayerList
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .scrollIndicators(.visible)
                .onPreferenceChange(PanelContentHeightKey.self) { contentHeight = $0 }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier(Self.prayersPanelID)
        }

        private var now: some View {
            nowPanel
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier(Self.nowPanelID)
        }
    }
#endif
