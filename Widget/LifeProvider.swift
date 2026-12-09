import Foundation
import WidgetKit

struct LifeProvider: TimelineProvider {
    private let store = BirthdayStore()

    func placeholder(in context: Context) -> LifeEntry {
        let date = Date.now
        let birthday = Calendar.current.date(byAdding: .year, value: -30, to: date) ?? date
        return LifeEntry(date: date, weeks: LifeWeeks(birthday: birthday, today: date), display: store.display)
    }

    func getSnapshot(in context: Context, completion: @escaping (LifeEntry) -> Void) {
        completion(context.isPreview && store.birthday == nil ? placeholder(in: context) : entry(at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LifeEntry>) -> Void) {
        let now = Date.now
        guard let birthday = store.birthday else {
            completion(Timeline(entries: [LifeEntry(date: now, weeks: nil, display: store.display)], policy: .never))
            return
        }
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: now)
        let dates = [now] + (1...7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
        let display = store.display
        let entries = dates.map {
            LifeEntry(date: $0, weeks: LifeWeeks(birthday: birthday, today: $0), display: display)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(at date: Date) -> LifeEntry {
        LifeEntry(date: date, weeks: store.birthday.map { LifeWeeks(birthday: $0, today: date) }, display: store.display)
    }
}
