import SwiftUI
import WidgetKit

struct LifeWidgetView: View {
    @Environment(\.locale) private var locale
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.showsWidgetContainerBackground) private var showsBackground
    let entry: LifeEntry

    private var palette: CalendarPalette { CalendarPalette(theme: entry.display.theme) }

    private var contentLocale: Locale { entry.display.language.locale ?? locale }

    private var usesPaperPalette: Bool {
        renderingMode == .fullColor && showsBackground
    }

    var body: some View {
        ZStack(alignment: .leading) {
            if let weeks = entry.weeks {
                if family == .systemSmall {
                    VStack(alignment: .leading, spacing: 4) {
                        if entry.display.showsRemaining {
                            Text(weeks.remainingLifetime(until: entry.display.targetAge, in: entry.display.remainingUnit, locale: contentLocale))
                                .font(.system(size: 26, weight: .bold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .layoutPriority(1)
                            Text("Until age \(entry.display.targetAge)")
                                .font(.caption)
                                .foregroundStyle(usesPaperPalette ? palette.secondary : .primary)
                        }
                        weekGrid(weeks)
                        if entry.display.showsAge {
                            Text("Age \(weeks.age)")
                                .font(.caption.weight(.semibold))
                        } else if !entry.display.showsRemaining {
                            weekLabel(weeks)
                        }
                    }
                } else {
                    HStack(spacing: 18) {
                        VStack(alignment: .leading, spacing: 6) {
                            if entry.display.showsAge { age(weeks) }
                            weekLabel(weeks)
                            if entry.display.showsRemaining { remaining(weeks) }
                            Text("Weeks lived: \(weeks.elapsedWeeks)")
                                .font(.caption2)
                        }
                        weekGrid(weeks)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Set Birthday").font(.headline)
                    Text("Open Life Calendar to get started.").font(.caption)
                }
            }
        }
        .environment(\.locale, contentLocale)
        .foregroundStyle(usesPaperPalette ? palette.ink : .primary)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func age(_ weeks: LifeWeeks) -> some View {
        Text("Age \(weeks.age)")
            .font(.title2.bold())
            .tracking(-1)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
    }

    private func remaining(_ weeks: LifeWeeks) -> some View {
        Text("\(weeks.remainingLifetime(until: entry.display.targetAge, in: entry.display.remainingUnit, locale: contentLocale)) left")
            .font(.title3.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.75)
    }

    private func weekLabel(_ weeks: LifeWeeks) -> some View {
        Text("WEEK \(weeks.weekOfAge)")
            .font(.caption.weight(.semibold))
            .tracking(1)
    }

    private func weekGrid(_ weeks: LifeWeeks) -> some View {
        let columns = 13
        let total = weeks.weekCount(at: weeks.age)
        let current = weeks.weekOfAge - 1
        let rows = (total + columns - 1) / columns

        return GeometryReader { geometry in
            let step = min(geometry.size.width / CGFloat(columns), geometry.size.height / CGFloat(rows))
            let gap = step * 0.18
            let side = step - gap

            VStack(alignment: .leading, spacing: gap) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: gap) {
                        ForEach((row * columns)..<min((row + 1) * columns, total), id: \.self) { week in
                            ZStack {
                                if week < current {
                                    Rectangle().fill(usesPaperPalette ? palette.past : .primary)
                                } else if week == current {
                                    Rectangle()
                                        .fill(usesPaperPalette ? (palette.currentFill ?? .clear) : .clear)
                                        .overlay {
                                            Rectangle().strokeBorder(usesPaperPalette ? palette.ink : .primary,
                                                                     lineWidth: side * 0.08)
                                        }
                                } else {
                                    Rectangle().fill(usesPaperPalette ? palette.future : Color.primary.opacity(0.35))
                                }
                            }
                            .frame(width: side, height: side)
                        }
                    }
                }
            }
        }
        .aspectRatio(13.0 / 5, contentMode: .fit)
        .accessibilityLabel("This year: \(current) completed weeks, week \(current + 1) in progress, \(max(0, total - current - 1)) upcoming weeks")
    }
}
