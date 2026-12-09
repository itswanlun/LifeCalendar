import SwiftUI

struct CalendarView: View {
    @Environment(\.locale) private var locale
    @Environment(\.scenePhase) private var scenePhase
    @State private var showsSettings = false
    @State private var selectedWeek: (age: Int, number: Int, dates: ClosedRange<Date>)?
    @State private var today = Date.now
    @Bindable var model: CalendarModel

    private var palette: CalendarPalette { CalendarPalette(theme: model.display.theme) }

    private var weeks: LifeWeeks? {
        model.birthday.map { LifeWeeks(birthday: $0, today: today) }
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        if let weeks {
                            summary(weeks)
                                .frame(maxWidth: 720, alignment: .leading)
                            grid(weeks) {
                                withAnimation { scroll.scrollTo(weeks.age, anchor: .center) }
                            }
                        } else {
                            ContentUnavailableView {
                                Label("When were you born?", systemImage: "calendar")
                            } description: {
                                Text("Enter your birthday to see your life in weeks.")
                            } actions: {
                                Button("Set Birthday") { showsSettings = true }
                                    .buttonStyle(.borderedProminent)
                            }
                            .padding(.vertical, 40)
                        }
                    }
                    .frame(maxWidth: 960)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                }
            }
            .background(palette.paper)
            .navigationTitle("Life Calendar")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Settings", systemImage: "gearshape") { showsSettings = true }
                }
            }
        }
        .foregroundStyle(palette.ink)
        .tint(palette.ink)
        .sheet(isPresented: $showsSettings) {
            BirthdaySettings(birthday: model.birthday, display: $model.display, onSave: model.saveBirthday)
        }
        .onChange(of: model.birthday) {
            selectedWeek = nil
        }
        .onChange(of: scenePhase, initial: true) {
            if scenePhase == .active {
                today = .now
                model.refresh()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            today = .now
            model.refresh()
        }
    }

    private func summary(_ weeks: LifeWeeks) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Rectangle().frame(height: 1)
            if model.display.showsAge {
                Text("Age \(weeks.age)")
                    .font(.system(size: 56, weight: .bold))
                    .tracking(-2)
            }
            if model.display.showsRemaining {
                Text("\(weeks.remainingLifetime(until: model.display.targetAge, in: model.display.remainingUnit, locale: locale)) remaining")
                    .font(.title2.weight(.semibold))
            }
            Text("WEEK \(weeks.weekOfAge) SINCE BIRTHDAY")
                .font(.subheadline.weight(.semibold))
                .tracking(1)
            if let dates = weeks.dates(forWeek: weeks.weekOfAge - 1, at: weeks.age) {
                Text(dates.lowerBound..<dates.upperBound, format: .interval.day().month(.abbreviated).year())
                    .font(.footnote)
                    .foregroundStyle(palette.secondary)
            }
            WeekStrip(total: weeks.weekCount(at: weeks.age),
                      completed: weeks.weekOfAge - 1, current: weeks.weekOfAge - 1, palette: palette, columns: 13)
                .aspectRatio(13.0 / 5, contentMode: .fit)
                .frame(maxWidth: 430)
                .padding(.top, 4)
            Text("Age year starts \(weeks.anniversary(weeks.age).formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale))) · Weeks lived: \(weeks.elapsedWeeks)")
                .font(.footnote)
                .foregroundStyle(palette.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func grid(_ weeks: LifeWeeks, jumpToCurrentAge: @escaping () -> Void) -> some View {
        let columns = 53
        let weeksPerGroup = 4
        let rowHeight: CGFloat = 14

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Weeks by Age").font(.headline)
                Spacer()
                Button("Go to This Week", systemImage: "scope", action: jumpToCurrentAge)
                    .font(.subheadline.weight(.medium))
                    .disabled(weeks.age >= model.display.targetAge)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 14) { legend }
                VStack(alignment: .leading, spacing: 6) { legend }
            }
            .font(.caption)
            LazyVStack(spacing: 3) {
                HStack(spacing: 8) {
                    Text("Age")
                        .frame(minWidth: 28, alignment: .trailing)
                    Text("Week since birthday")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.caption2.weight(.semibold))
                .foregroundStyle(palette.secondary)
                .padding(.bottom, 4)
                .accessibilityAddTraits(.isHeader)

                HStack(spacing: 8) {
                    Color.clear.frame(width: 28)
                    Canvas { context, size in
                        let layout = WeekStripLayout(width: size.width, maxStep: rowHeight,
                                                     columns: columns, weeksPerGroup: weeksPerGroup)
                        for week in stride(from: weeksPerGroup, through: columns, by: weeksPerGroup) {
                            let label = Text(week, format: .number)
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(palette.secondary)
                            let center = layout.x(for: week - 1) + layout.side / 2
                            context.draw(label, at: CGPoint(x: center, y: size.height / 2))
                        }
                    }
                }
                .frame(height: 14)
                .accessibilityHidden(true)

                ForEach(0..<model.display.targetAge, id: \.self) { age in
                    let count = weeks.weekCount(at: age)
                    let completed = age < weeks.age ? count : age == weeks.age ? weeks.weekOfAge - 1 : 0
                    let current = age == weeks.age ? completed : nil
                    HStack(spacing: 8) {
                        Text("\(age)")
                            .font(.caption2.monospacedDigit().weight(age == weeks.age ? .bold : .regular))
                            .frame(minWidth: 28, alignment: .trailing)
                        WeekStrip(total: count, completed: completed, current: current, palette: palette,
                                  columns: columns, weeksPerGroup: weeksPerGroup)
                            .frame(height: rowHeight)
                            .overlay {
                                GeometryReader { geometry in
                                    let layout = WeekStripLayout(width: geometry.size.width, maxStep: rowHeight,
                                                                 columns: columns, weeksPerGroup: weeksPerGroup)
                                    ForEach(0..<count, id: \.self) { index in
                                        weekButton(weeks, age: age, index: index,
                                                   layout: layout, rowHeight: rowHeight)
                                        .position(x: layout.x(for: index) + layout.side / 2,
                                                  y: geometry.size.height / 2)
                                    }
                                }
                            }
                    }
                    .padding(.vertical, 2)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Age \(age)")
                    .accessibilityValue(current == nil ? Text("\(completed) of \(count) cells completed") : Text("Currently in week \(weeks.weekOfAge)"))
                    .id(age)
                    .padding(.top, age > 0 && age.isMultiple(of: 10) ? 9 : 0)
                }
            }
            Text("Each row starts on your birthday. The last square covers the remaining days before your next birthday.")
                .font(.footnote)
                .foregroundStyle(palette.secondary)
        }
        .padding(.top, 14)
        .overlay(alignment: .top) { Divider() }
    }

    private func weekButton(_ weeks: LifeWeeks, age: Int, index: Int,
                            layout: WeekStripLayout, rowHeight: CGFloat) -> some View {
        let number = index + 1
        let isSelected = selectedWeek?.age == age && selectedWeek?.number == number
        let isPresented = Binding(
            get: { selectedWeek?.age == age && selectedWeek?.number == number },
            set: { presented in
                if !presented, selectedWeek?.age == age, selectedWeek?.number == number {
                    selectedWeek = nil
                }
            }
        )

        return Button {
            guard let dates = weeks.dates(forWeek: index, at: age) else { return }
            selectedWeek = (age, number, dates)
        } label: {
            Color.clear
                .frame(width: layout.step, height: rowHeight + 4)
                .overlay {
                    if isSelected {
                        Rectangle()
                            .fill(Color(red: 0.73, green: 0.29, blue: 0.12))
                            .overlay { Rectangle().strokeBorder(palette.paper, lineWidth: 1) }
                            .frame(width: layout.side + 2, height: layout.side + 2)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Age \(age), week \(number)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .popover(isPresented: isPresented, arrowEdge: .top) {
            if let week = selectedWeek {
                let start = week.dates.lowerBound.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale))
                let end = week.dates.upperBound.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale))
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 16) {
                        Text("Age \(week.age) · Week \(week.number)").font(.headline)
                        Spacer(minLength: 0)
                        Button {
                            selectedWeek = nil
                        } label: {
                            Image(systemName: "xmark")
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Close week dates")
                        .keyboardShortcut(.cancelAction)
                    }
                    Text(start == end ? start : "\(start) – \(end)")
                        .foregroundStyle(palette.secondary)
                }
                .fixedSize()
                .padding(14)
                .presentationCompactAdaptation(.popover)
            }
        }
    }

    @ViewBuilder
    private var legend: some View {
        legendItem("Past", color: palette.past)
        legendItem("This week", color: palette.ink, outlined: true, fill: palette.currentFill)
        legendItem("Future", color: palette.future)
    }

    private func legendItem(_ title: LocalizedStringKey, color: Color, outlined: Bool = false, fill: Color? = nil) -> some View {
        HStack(spacing: 4) {
            Rectangle()
                .fill(fill ?? (outlined ? .clear : color))
                .overlay { if outlined { Rectangle().strokeBorder(color, lineWidth: 1.5) } }
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
            Text(title)
        }
    }
}
