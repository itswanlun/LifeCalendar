import SwiftUI
import WidgetKit

@main
struct LifeCalendarWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LifeCalendarWidget", provider: LifeProvider()) { entry in
            LifeWidgetView(entry: entry)
                .containerBackground(for: .widget) { CalendarPalette(theme: entry.display.theme).paper }
        }
        .configurationDisplayName("Life Calendar")
        .description("See your age, your current week, and how many weeks you’ve lived.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
