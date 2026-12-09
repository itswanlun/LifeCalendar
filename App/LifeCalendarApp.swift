import SwiftUI
import WidgetKit

@main
struct LifeCalendarApp: App {
    @Environment(\.locale) private var locale
    @State private var model = CalendarModel()

    var body: some Scene {
        WindowGroup {
            CalendarView(model: model)
                #if os(macOS)
                .frame(minWidth: 420, minHeight: 320)
                #endif
                .environment(\.locale, model.display.language.locale ?? locale)
                .preferredColorScheme(.light)
                .task {
                    WidgetCenter.shared.reloadTimelines(ofKind: "LifeCalendarWidget")
                }
        }
        #if os(macOS)
        .defaultSize(width: 1_000, height: 720)
        .windowResizability(.contentMinSize)
        #endif
    }
}
