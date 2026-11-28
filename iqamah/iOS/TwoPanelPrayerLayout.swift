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
             @ViewBuilder prayerList: () -> PrayerList)
        {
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
                    VStack(spacing: 0) {
                        prayersPanel
                        Divider()
                        now
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }

        private var prayersPanel: some View {
            prayerList
                .frame(maxWidth: .infinity, maxHeight: .infinity)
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
