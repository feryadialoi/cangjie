//
//  DesignSystem.swift
//  cangjie
//
//  Editorial Paper Tones design system — warm paper + ink + vermillion (seal red).
//

import SwiftUI

// MARK: - Color Tokens

struct CJColors {

    // MARK: Paper / backgrounds
    static var paper: Color             { Color("DS_paper") }
    static var paperCard: Color         { Color("DS_paperCard") }
    static var paperDeep: Color         { Color("DS_paperDeep") }
    static var paperEdge: Color         { Color("DS_paperEdge") }

    // MARK: Ink / text
    static var ink: Color               { Color("DS_ink") }
    static var inkSoft: Color           { Color("DS_inkSoft") }
    static var inkMid: Color            { Color("DS_inkMid") }
    static var inkMute: Color           { Color("DS_inkMute") }
    static var inkFaint: Color          { Color("DS_inkFaint") }

    // MARK: Rules / dividers
    static var rule: Color              { Color("DS_rule") }
    static var ruleFaint: Color         { Color("DS_ruleFaint") }

    // MARK: Accent — vermillion
    static var vermillion: Color        { Color("DS_vermillion") }
    static var vermDim: Color           { Color("DS_vermDim") }
    static var vermBg: Color            { Color("DS_vermBg") }

    // MARK: Secondary accents
    static var indigo: Color            { Color("DS_indigo") }
    static var indigoBg: Color          { Color("DS_indigoBg") }
    static var moss: Color              { Color("DS_moss") }
    static var mossBg: Color            { Color("DS_mossBg") }
}

// MARK: - Named color assets (light / dark)
// Since we can't add asset catalog entries in code, we use a SwiftUI-compatible
// approach: define a custom Color extension that reads light/dark at render time.

extension Color {
    init(light: Color, dark: Color) {
        self.init(UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(dark)
                : UIColor(light)
        })
    }
}

// Override CJColors to use inline light/dark pairs (no asset catalog needed)
extension CJColors {
    static var paperDynamic: Color      { Color(light: Color(hex: "#F4EEDF"), dark: Color(hex: "#13110C")) }
    static var paperCardDynamic: Color  { Color(light: Color(hex: "#FBF7EC"), dark: Color(hex: "#1A1812")) }
    static var paperDeepDynamic: Color  { Color(light: Color(hex: "#EDE5D0"), dark: Color(hex: "#0D0B07")) }
    static var paperEdgeDynamic: Color  { Color(light: Color(hex: "#E1D7BD"), dark: Color(hex: "#2A2620")) }

    static var inkDynamic: Color        { Color(light: Color(hex: "#1B1812"), dark: Color(hex: "#F2EAD3")) }
    static var inkSoftDynamic: Color    { Color(light: Color(hex: "#2E2A22"), dark: Color(hex: "#D8CFB4")) }
    static var inkMidDynamic: Color     { Color(light: Color(hex: "#5C544A"), dark: Color(hex: "#9C9382")) }
    static var inkMuteDynamic: Color    { Color(light: Color(hex: "#8B8275"), dark: Color(hex: "#6E665A")) }
    static var inkFaintDynamic: Color   { Color(light: Color(hex: "#B5AC9A"), dark: Color(hex: "#4A443C")) }

    static var ruleDynamic: Color       { Color(light: Color(hex: "#D6CCB4"), dark: Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(white: 0.95, alpha: 0.16)
            : UIColor(hex: "#D6CCB4")
    })) }
    static var ruleFaintDynamic: Color  { Color(light: Color(hex: "#E5DCC6"), dark: Color(hex: "#252219")) }

    static var vermillionDynamic: Color { Color(light: Color(hex: "#B83A2A"), dark: Color(hex: "#E5604E")) }
    static var vermDimDynamic: Color    { Color(light: Color(hex: "#D87264"), dark: Color(hex: "#C0584A")) }
    static var vermBgDynamic: Color     { Color(light: Color(hex: "#EFD9D2"), dark: Color(hex: "#2A1814")) }

    static var indigoDynamic: Color     { Color(light: Color(hex: "#2A4561"), dark: Color(hex: "#7A93B8")) }
    static var indigoBgDynamic: Color   { Color(light: Color(hex: "#D9DFE6"), dark: Color(hex: "#1A2230")) }
    static var mossDynamic: Color       { Color(light: Color(hex: "#5C6A38"), dark: Color(hex: "#A9B984")) }
    static var mossBgDynamic: Color     { Color(light: Color(hex: "#D9DEC4"), dark: Color(hex: "#1E2214")) }
}

// MARK: - Hex color initializer

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b, a: UInt64
        switch hex.count {
        case 3:
            (r, g, b, a) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17, 255)
        case 6:
            (r, g, b, a) = (int >> 16, int >> 8 & 0xFF, int & 0xFF, 255)
        case 8:
            (r, g, b, a) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b, a) = (0, 0, 0, 255)
        }
        self.init(.sRGB,
                  red:   Double(r) / 255,
                  green: Double(g) / 255,
                  blue:  Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b, a: UInt64
        switch hex.count {
        case 3:
            (r, g, b, a) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17, 255)
        case 6:
            (r, g, b, a) = (int >> 16, int >> 8 & 0xFF, int & 0xFF, 255)
        case 8:
            (r, g, b, a) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b, a) = (0, 0, 0, 255)
        }
        self.init(red: CGFloat(r) / 255, green: CGFloat(g) / 255,
                  blue: CGFloat(b) / 255, alpha: CGFloat(a) / 255)
    }
}

// MARK: - HSK Level colors

struct HSKColors {
    static func foreground(for level: Int) -> Color {
        switch level {
        case 1: return CJColors.mossDynamic
        case 2: return CJColors.indigoDynamic
        case 3: return Color(light: Color(hex: "#9A6A1F"), dark: Color(hex: "#C49040"))
        case 4: return CJColors.vermillionDynamic
        case 5: return Color(light: Color(hex: "#6A3E78"), dark: Color(hex: "#A87ABE"))
        default: return Color(light: Color(hex: "#3D3A33"), dark: Color(hex: "#BEB8A8"))
        }
    }
}

// MARK: - Typography helpers

struct CJFont {
    /// Large display hanzi — Noto Serif SC (Song-style brush serif, matches design)
    static func hanLarge(_ size: CGFloat) -> Font {
        Font.custom("NotoSerifSC-Regular", size: size)
    }

    /// Medium/small hanzi — Noto Serif SC
    static func hanSmall(_ size: CGFloat) -> Font {
        Font.custom("NotoSerifSC-Regular", size: size)
    }

    /// Italic serif for pinyin / body
    static func pinyinSerif(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.custom("Georgia", size: size)
            .fallback(Font.system(size: size, design: .serif))
            .weight(weight)
    }

    /// Display serif for headers
    static func displaySerif(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        Font.custom("Georgia", size: size)
            .fallback(Font.system(size: size, design: .serif))
            .weight(weight)
    }
}

private extension Font {
    func fallback(_ fallback: Font) -> Font {
        // SwiftUI uses the custom font if available; if the font name fails to load
        // the system falls back automatically, so we just return self.
        return self
    }
}

// MARK: - Reusable components

/// Hairline 0.5pt rule in rule color
struct HairlineRule: View {
    var color: Color = CJColors.ruleDynamic

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(height: 0.5)
    }
}

/// Card modifier: paperCard background + hairline border + corner radius
struct CJCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 14

    func body(content: Content) -> some View {
        content
            .background(CJColors.paperCardDynamic)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
            )
    }
}

extension View {
    func cjCard(cornerRadius: CGFloat = 14) -> some View {
        modifier(CJCardModifier(cornerRadius: cornerRadius))
    }
}

/// HSK Badge — hairline bordered capsule, level color text, no fill, ALL CAPS
struct HSKBadge: View {
    let level: Int

    var body: some View {
        let color = HSKColors.foreground(for: level)
        let label = level >= 7 ? "HSK 7" : "HSK \(level)"

        Text(label.uppercased())
            .font(.system(size: 9, weight: .semibold, design: .default))
            .kerning(0.5)
            .foregroundColor(color)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .overlay(
                Capsule()
                    .strokeBorder(color, lineWidth: 0.5)
            )
    }
}

/// Section header: italic vermillion marker + ALL CAPS label + hairline rule
struct CJSectionHeader: View {
    let label: String
    /// Roman numeral or § marker
    var marker: String = "§"

    var body: some View {
        HStack(spacing: 8) {
            Text(marker)
                .font(Font.custom("Georgia", size: 13).italic())
                .foregroundColor(CJColors.vermillionDynamic)

            Text(label.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .kerning(1.2)
                .foregroundColor(CJColors.inkMidDynamic)

            HairlineRule()
        }
    }
}

/// Pinyin text — italic serif, vermillion
struct PinyinText: View {
    let text: String
    var size: CGFloat = 16

    var body: some View {
        Text(text)
            .font(Font.custom("Georgia", size: size).italic())
            .foregroundColor(CJColors.vermillionDynamic)
    }
}

/// Large Han character display — Songti SC serif
struct HanText: View {
    let text: String
    var size: CGFloat = 80

    var body: some View {
        Text(text)
            .font(CJFont.hanLarge(size))
            .foregroundColor(CJColors.inkDynamic)
    }
}

/// Vermillion seal stamp — tilted red square with white hanzi, matches Claude Design
struct SealStamp: View {
    let hanzi: String
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.18)
                .fill(CJColors.vermillionDynamic)
                .shadow(color: CJColors.vermillionDynamic.opacity(0.35), radius: 4, x: 0, y: 2)
            Text(hanzi)
                .font(CJFont.hanLarge(size * 0.60))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(-3))
    }
}

/// Ghost circle speaker button — hairline border, transparent bg, inkMid icon
struct SpeakerButton: View {
    let action: () -> Void
    var size: CGFloat = 32

    var body: some View {
        Button(action: action) {
            Image(systemName: "speaker.wave.2")
                .font(.system(size: size * 0.38, weight: .light))
                .foregroundColor(CJColors.inkMidDynamic)
                .frame(width: size, height: size)
                .background(Color.clear)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/// Crosshair grid canvas for large character display
struct CrosshairGrid: View {
    var body: some View {
        Canvas { ctx, size in
            var path = Path()
            // Vertical center
            path.move(to: CGPoint(x: size.width / 2, y: 4))
            path.addLine(to: CGPoint(x: size.width / 2, y: size.height - 4))
            // Horizontal center
            path.move(to: CGPoint(x: 4, y: size.height / 2))
            path.addLine(to: CGPoint(x: size.width - 4, y: size.height / 2))
            ctx.stroke(path,
                       with: .color(CJColors.ruleDynamic.opacity(0.6)),
                       style: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
        }
    }
}
