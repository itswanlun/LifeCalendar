import SwiftUI

struct WeekStripLayout {
    let step: CGFloat
    let weeksPerGroup: Int?
    private static let groupGapRatio: CGFloat = 0.6

    init(width: CGFloat, maxStep: CGFloat, columns: Int, weeksPerGroup: Int?) {
        self.weeksPerGroup = weeksPerGroup
        let groupGaps = weeksPerGroup.map { (columns - 1) / $0 } ?? 0
        let widthInSteps = CGFloat(columns) + CGFloat(groupGaps) * Self.groupGapRatio
        step = min(width / widthInSteps, maxStep)
    }

    var side: CGFloat { step - min(4, step * 0.18) }

    func x(for column: Int) -> CGFloat {
        let precedingGroups = weeksPerGroup.map { column / $0 } ?? 0
        return (CGFloat(column) + CGFloat(precedingGroups) * Self.groupGapRatio) * step
    }
}

struct WeekStrip: View {
    let total: Int
    let completed: Int
    let current: Int?
    let palette: CalendarPalette
    var columns: Int = 53
    var weeksPerGroup: Int? = nil

    var body: some View {
        Canvas { context, size in
            let rows = (total + columns - 1) / columns
            let layout = WeekStripLayout(width: size.width, maxStep: size.height / CGFloat(rows),
                                         columns: columns, weeksPerGroup: weeksPerGroup)
            for index in 0..<total {
                let column = index % columns
                let side = layout.side
                let rect = CGRect(x: layout.x(for: column),
                                  y: CGFloat(index / columns) * layout.step,
                                  width: side, height: side)
                if index == current {
                    if let fill = palette.currentFill {
                        context.fill(Path(rect), with: .color(fill))
                    }
                    let stroke = min(2, side * 0.20)
                    context.stroke(Path(rect.insetBy(dx: stroke / 2, dy: stroke / 2)),
                                   with: .color(palette.ink), lineWidth: stroke)
                } else {
                    let color = index < completed ? palette.past : palette.future
                    context.fill(Path(rect), with: .color(color))
                }
            }
        }
        .accessibilityHidden(true)
    }
}
