import WidgetKit

struct LifeEntry: TimelineEntry {
    let date: Date
    let weeks: LifeWeeks?
    let display: CalendarDisplay
}
