#if os(iOS)
    import SwiftUI

    /// The iPad / iPhone Duo inner-screen / visionOS-compat Times layout (spec §6.7):
    /// Panel 1 is the prayer list (today, tomorrow, Sunnah), Panel 2 is `NowAndDirectionPanel`.
    /// `.sideBySide` puts them leading/trailing (mirrors under RTL); `.stacked` puts Panel 1 on top.
    /// `.single` is never passed here — `PrayerTimesView` keeps its one-column body for that.
    struct TwoPanelPrayerLayout<PrayerList: View>: View {
        let arrangement: PanelArrangement
        let prayerList: PrayerList
        let nowPanel: NowAndDirectionPanel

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
                                .frame(height: Self.prayersHeight(forTotal: geo.size.height))
                            Divider()
                            now
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }

        /// Share of the stacked height given to Panel 1 (prayers).
        static var stackedPrayersShare: CGFloat { 0.55 }

        static func prayersHeight(forTotal total: CGFloat) -> CGFloat {
            (max(total, 0) * stackedPrayersShare).rounded()
        }

        private var prayersPanel: some View {
            prayerList
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .scrollIndicators(.visible)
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
