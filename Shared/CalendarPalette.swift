import SwiftUI

struct CalendarPalette {
    let ink: Color
    let paper: Color
    let past: Color
    let future: Color
    let secondary: Color
    let currentFill: Color?

    init(theme: CalendarTheme) {
        let accent: UInt32?
        let colors: (UInt32, UInt32, UInt32, UInt32, UInt32)
        switch theme {
        case .standard:
            accent = nil
            colors = (0x191918, 0xF8F6EF, 0x222220, 0xDEDCD5, 0x595650)
        case .sage:
            accent = 0xC7E747
            colors = (0x23382D, 0xEEF2E8, 0x395B45, 0xCCD9C8, 0x4D6153)
        case .slate:
            accent = 0xFFAA42
            colors = (0x24344A, 0xEEF2F7, 0x415C7C, 0xCCD7E5, 0x4D5E74)
        case .clay:
            accent = 0x38C8BA
            colors = (0x512D24, 0xFAEFE6, 0xA05A43, 0xEBD4CA, 0x704E43)
        }
        currentFill = accent.map(Self.color)
        ink = Self.color(colors.0)
        paper = Self.color(colors.1)
        past = Self.color(colors.2)
        future = Self.color(colors.3)
        secondary = Self.color(colors.4)
    }

    private static func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 255) / 255,
              green: Double((hex >> 8) & 255) / 255,
              blue: Double(hex & 255) / 255)
    }
}
