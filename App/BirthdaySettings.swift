import SwiftUI

struct BirthdaySettings: View {
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @Binding var display: CalendarDisplay
    @State private var yearInput: String
    @FocusState private var yearIsFocused: Bool
    @ScaledMetric(relativeTo: .body) private var yearFieldWidth: CGFloat = 84
    @State private var year: Int
    @State private var month: Int
    @State private var day: Int
    @State private var saveFailed = false
    private let calendar: Calendar
    private let today: Date
    private let earliestYear: Int
    private let isFirstSetup: Bool
    let onSave: (Date) -> Bool

    init(birthday: Date?, display: Binding<CalendarDisplay>, onSave: @escaping (Date) -> Bool) {
        let calendar = Calendar(identifier: .gregorian)
        let now = Date.now
        let initialDate = min(birthday ?? now, now)
        let initialYear = calendar.component(.year, from: initialDate)
        isFirstSetup = birthday == nil
        self.calendar = calendar
        today = now
        earliestYear = min(1900, initialYear)
        _yearInput = State(initialValue: birthday == nil ? "" : String(initialYear))
        _year = State(initialValue: initialYear)
        _month = State(initialValue: calendar.component(.month, from: initialDate))
        _day = State(initialValue: calendar.component(.day, from: initialDate))
        self.onSave = onSave
        _display = display
    }

    private var currentYear: Int { calendar.component(.year, from: today) }
    private var currentMonth: Int { calendar.component(.month, from: today) }

    private var enteredYear: Int? {
        let input = yearInput.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: .widthInsensitive, locale: nil)
        guard let value = Int(input), (earliestYear...currentYear).contains(value) else {
            return nil
        }
        return value
    }

    private var lastMonth: Int {
        year == currentYear ? currentMonth : 12
    }

    private var lastDay: Int {
        if year == currentYear && month == currentMonth {
            return calendar.component(.day, from: today)
        }
        guard let firstOfMonth = calendar.date(from: DateComponents(year: year, month: month, day: 1)),
              let days = calendar.range(of: .day, in: .month, for: firstOfMonth) else {
            return 1
        }
        return days.count
    }

    private var selectedDate: Date? {
        guard let enteredYear, enteredYear == year else { return nil }
        return calendar.date(from: DateComponents(year: enteredYear, month: month, day: day))
    }

    private var palette: CalendarPalette { CalendarPalette(theme: display.theme) }

    private var monthNames: [String] {
        var localizedCalendar = calendar
        localizedCalendar.locale = locale
        return localizedCalendar.standaloneMonthSymbols
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("BIRTHDAY")
                    .font(.caption.weight(.semibold))
                    .tracking(1)
                    .accessibilityAddTraits(.isHeader)

                field("Year") {
                    TextField("Year", text: $yearInput, prompt: Text("e.g. 1995"))
                        .textFieldStyle(.plain)
                        .multilineTextAlignment(.trailing)
                        #if os(iOS)
                        .keyboardType(.numberPad)
                        #endif
                        .focused($yearIsFocused)
                        .frame(width: yearFieldWidth)
                        .padding(.vertical, 5)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(yearIsFocused ? palette.ink : palette.future)
                                .frame(height: yearIsFocused ? 2 : 1)
                                .allowsHitTesting(false)
                        }
                }
                field("Month") {
                    Picker("Month", selection: $month) {
                        ForEach(1...lastMonth, id: \.self) { value in
                            Text(monthNames[value - 1]).tag(value)
                        }
                    }
                    .labelsHidden()
                }
                field("Day") {
                    Picker("Day", selection: $day) {
                        ForEach(1...lastDay, id: \.self) { value in
                            Text("\(value)").tag(value)
                        }
                    }
                    .labelsHidden()
                }

                Group {
                    if !yearInput.isEmpty && enteredYear == nil {
                        Text("Enter a year between \(String(earliestYear)) and \(String(currentYear)).")
                    } else {
                        Text("Your birthday is stored on this device and shared with your Life Calendar widget.")
                    }
                }
                .font(.footnote)
                .foregroundStyle(palette.secondary)
                .padding(.top, 12)

                if !isFirstSetup {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("DISPLAY")
                            .font(.caption.weight(.semibold))
                            .tracking(1)
                            .accessibilityAddTraits(.isHeader)
                        field("Language") {
                            Picker("Language", selection: $display.language) {
                                ForEach(CalendarLanguage.allCases, id: \.self) { language in
                                    if language == .system {
                                        Text("System").tag(language)
                                    } else {
                                        Text(verbatim: language.title).tag(language)
                                    }
                                }
                            }
                            .labelsHidden()
                        }
                        field("Theme") {
                            HStack(spacing: 8) {
                                HStack(spacing: 3) {
                                    Rectangle().fill(palette.past)
                                    Rectangle().fill(palette.currentFill ?? .clear)
                                        .overlay { Rectangle().strokeBorder(palette.ink, lineWidth: 1) }
                                    Rectangle().fill(palette.future)
                                }
                                .frame(width: 42, height: 12)
                                .accessibilityHidden(true)
                                Picker("Theme", selection: $display.theme) {
                                    ForEach(CalendarTheme.allCases, id: \.self) { theme in
                                        Text(theme.title).tag(theme)
                                    }
                                }
                                .labelsHidden()
                            }
                        }
                        Toggle("Show Age", isOn: $display.showsAge)
                        Toggle("Show Remaining Lifetime", isOn: $display.showsRemaining)
                        Stepper(value: $display.targetAge, in: 1...150) {
                            Text("Target Age: \(display.targetAge)")
                        }
                        Picker("Remaining Time Unit", selection: $display.remainingUnit) {
                            ForEach(RemainingUnit.allCases, id: \.self) { unit in
                                Text(unit.title).tag(unit)
                            }
                        }
                        Text("Display changes apply immediately.")
                            .font(.footnote)
                            .foregroundStyle(palette.secondary)
                    }
                    .padding(.top, 24)
                }

                HStack(spacing: 20) {
                    Spacer(minLength: 0)
                    Button("Cancel") { dismiss() }
                        .padding(.vertical, 10)
                    Button(action: save) {
                        Text("Save")
                            .fontWeight(.semibold)
                            .padding(.horizontal, 22)
                            .frame(minHeight: 44)
                            .foregroundStyle(selectedDate == nil ? palette.secondary : palette.paper)
                            .background(selectedDate == nil ? palette.future : palette.ink,
                                        in: RoundedRectangle(cornerRadius: 5))
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(selectedDate == nil)
                }
                .buttonStyle(.plain)
                .padding(.top, 24)
            }
            .padding(24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        #if os(macOS)
        .frame(minWidth: 390, idealWidth: 440, minHeight: 400, idealHeight: 420)
        #endif
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Text(isFirstSetup ? LocalizedStringKey("Set Birthday") : LocalizedStringKey("Settings"))
                    .font(.largeTitle.bold())
                    .tracking(-1)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close Settings")
                .keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(palette.paper)
            .overlay(alignment: .bottom) { Divider() }
        }
        .background(palette.paper)
        .foregroundStyle(palette.ink)
        .pickerStyle(.menu)
        .tint(palette.ink)
        .onChange(of: enteredYear) {
            if let enteredYear {
                year = enteredYear
                month = min(month, lastMonth)
                day = min(day, lastDay)
            }
        }
        .onChange(of: month) {
            day = min(day, lastDay)
        }
        .alert("Couldn’t Save Birthday", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    private func field<Control: View>(_ title: LocalizedStringKey, @ViewBuilder control: () -> Control) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                Text(title)
                    .accessibilityHidden(true)
                Spacer(minLength: 4)
                control()
            }
            .frame(minHeight: 48)
            Rectangle()
                .fill(palette.future)
                .frame(height: 1)
        }
    }

    private func save() {
        guard let selectedDate, selectedDate <= .now, onSave(selectedDate) else {
            saveFailed = true
            return
        }
        dismiss()
    }
}
