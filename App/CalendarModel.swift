import Foundation
import Observation
import WidgetKit

@Observable
final class CalendarModel {
    private let store: BirthdayStore
    @ObservationIgnored private var widgetReload: Task<Void, Never>?
    private(set) var birthday: Date?
    var display: CalendarDisplay {
        didSet {
            guard display != oldValue else { return }
            store.saveDisplay(display)
            widgetReload?.cancel()
            widgetReload = Task {
                do {
                    try await Task.sleep(for: .milliseconds(500))
                    WidgetCenter.shared.reloadTimelines(ofKind: "LifeCalendarWidget")
                } catch {
                    // A newer settings change superseded this reload.
                }
            }
        }
    }

    init(store: BirthdayStore = BirthdayStore()) {
        self.store = store
        display = store.display
        birthday = store.birthday
    }

    func refresh() {
        birthday = store.birthday
    }

    func saveBirthday(_ date: Date) -> Bool {
        guard store.save(date) else { return false }
        refresh()
        WidgetCenter.shared.reloadTimelines(ofKind: "LifeCalendarWidget")
        return true
    }
}
