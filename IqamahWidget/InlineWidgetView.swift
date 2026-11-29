import IqamahCore
import SwiftUI
import WidgetKit

struct InlineWidgetView: View {
    let entry: PrayerEntry

    var body: some View {
        let labeledName = displayedPrayerName(
            entry.nextPrayerID,
            prayerTime: entry.nextPrayerTime,
            referenceDate: entry.date,
            fastingActive: entry.fastingActive,
            fastingTriggerRaw: entry.fastingTriggerRaw,
            language: entry.language
        )
        Label {
            Text("\(labeledName) at \(entry.nextPrayerTime.formatted(.dateTime.hour().minute()))")
        } icon: {
            Image(systemName: "clock")
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}
