//
//  widget.swift
//  widget
//

import WidgetKit
import SwiftUI
import SQLite3

// MARK: - Daily character data (self-contained, no dependency on main app target)

struct DailyCharacter {
    let character: String
    let traditional: String?
    let pinyin: String
    let meaning: String
    let hskLevel: Int
}

// MARK: - Database access (widget reads bundled DB via SQLite3 directly)

private func loadDailyCharacter(for date: Date) -> DailyCharacter {
    guard let url = Bundle.main.url(forResource: "cangjie", withExtension: "sqlite") else {
        return sampleChar
    }

    var db: OpaquePointer?
    guard sqlite3_open_v2(url.path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else {
        return sampleChar
    }
    defer { sqlite3_close(db) }

    // Get total count
    var countStmt: OpaquePointer?
    var total = 0
    if sqlite3_prepare_v2(db, "SELECT COUNT(*) FROM characters", -1, &countStmt, nil) == SQLITE_OK {
        if sqlite3_step(countStmt) == SQLITE_ROW {
            total = Int(sqlite3_column_int(countStmt, 0))
        }
    }
    sqlite3_finalize(countStmt)
    guard total > 0 else { return sampleChar }

    // Stable daily index — same character all day, different every day
    let dayNumber = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 1
    let offset = dayNumber % total

    var stmt: OpaquePointer?
    let sql = "SELECT character, traditional, pinyin, meaning, hsk_level FROM characters LIMIT 1 OFFSET ?"
    guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return sampleChar }
    defer { sqlite3_finalize(stmt) }

    sqlite3_bind_int(stmt, 1, Int32(offset))
    guard sqlite3_step(stmt) == SQLITE_ROW else { return sampleChar }

    func col(_ i: Int32) -> String? {
        guard let ptr = sqlite3_column_text(stmt, i) else { return nil }
        return String(cString: ptr)
    }

    return DailyCharacter(
        character: col(0) ?? "字",
        traditional: col(1),
        pinyin: col(2) ?? "",
        meaning: col(3) ?? "",
        hskLevel: Int(sqlite3_column_int(stmt, 4))
    )
}

private let sampleChar = DailyCharacter(
    character: "字",
    traditional: nil,
    pinyin: "zì",
    meaning: "character; word; written symbol",
    hskLevel: 1
)

// MARK: - Timeline Entry

struct DailyHanziEntry: TimelineEntry {
    let date: Date
    let char: DailyCharacter
}

// MARK: - Timeline Provider

struct DailyHanziProvider: TimelineProvider {
    func placeholder(in context: Context) -> DailyHanziEntry {
        DailyHanziEntry(date: .now, char: sampleChar)
    }

    func getSnapshot(in context: Context, completion: @escaping (DailyHanziEntry) -> Void) {
        completion(DailyHanziEntry(date: .now, char: loadDailyCharacter(for: .now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DailyHanziEntry>) -> Void) {
        let now = Date()
        let char = loadDailyCharacter(for: now)
        let entry = DailyHanziEntry(date: now, char: char)

        // Refresh at midnight so the character changes each day
        let nextMidnight = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(86400)

        let timeline = Timeline(entries: [entry], policy: .after(nextMidnight))
        completion(timeline)
    }
}

// MARK: - Color helpers (inline, no UIColor dependency in widget)

private func hexColor(_ hex: String, opacity: Double = 1) -> Color {
    let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
    var int: UInt64 = 0
    Scanner(string: hex).scanHexInt64(&int)
    let r = Double(int >> 16) / 255
    let g = Double(int >> 8 & 0xFF) / 255
    let b = Double(int & 0xFF) / 255
    return Color(.sRGB, red: r, green: g, blue: b, opacity: opacity)
}

private struct CJ {
    static var paper:      Color { Color(red: 0.957, green: 0.933, blue: 0.875) } // #F4EEDF
    static var paperCard:  Color { Color(red: 0.984, green: 0.969, blue: 0.925) } // #FBF7EC
    static var ink:        Color { Color(red: 0.106, green: 0.094, blue: 0.071) } // #1B1812
    static var inkMid:     Color { Color(red: 0.361, green: 0.329, blue: 0.290) } // #5C544A
    static var inkMute:    Color { Color(red: 0.545, green: 0.510, blue: 0.459) } // #8B8275
    static var vermillion: Color { Color(red: 0.722, green: 0.227, blue: 0.165) } // #B83A2A
    static var vermBg:     Color { Color(red: 0.937, green: 0.851, blue: 0.824) } // #EFD9D2

    static func hskColor(for level: Int) -> Color {
        switch level {
        case 1: return hexColor("#5C6A38")   // moss
        case 2: return hexColor("#4A7A5C")   // teal
        case 3: return hexColor("#2A4561")   // indigo
        case 4: return hexColor("#B83A2A")   // vermillion
        case 5: return hexColor("#7A3B8C")   // purple
        default: return hexColor("#1B1812")  // near-black
        }
    }
}

// MARK: - Small Widget (home screen 2×2)

struct SmallWidgetView: View {
    let entry: DailyHanziEntry

    var body: some View {
        ZStack {
            CJ.paper
            VStack(spacing: 0) {
                // HSK badge
                HStack {
                    Text("HSK \(entry.char.hskLevel)")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(CJ.hskColor(for: entry.char.hskLevel))
                    Spacer()
                    Text("每日一字")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundStyle(CJ.inkMute)
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)

                Spacer()

                // Main character
                Text(entry.char.character)
                    .font(.system(size: 54, weight: .regular))
                    .foregroundStyle(CJ.ink)

                Spacer()

                // Pinyin
                Text(entry.char.pinyin)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(CJ.vermillion)
                    .padding(.bottom, 4)

                // Meaning — truncated
                Text(entry.char.meaning)
                    .font(.system(size: 9))
                    .foregroundStyle(CJ.inkMid)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 10)
                    .padding(.bottom, 12)
            }
        }
    }
}

// MARK: - Medium Widget (home screen 4×2)

struct MediumWidgetView: View {
    let entry: DailyHanziEntry

    var body: some View {
        ZStack {
            CJ.paper
            HStack(spacing: 0) {
                // Left — character + pinyin
                VStack(spacing: 4) {
                    Text(entry.char.character)
                        .font(.system(size: 60, weight: .regular))
                        .foregroundStyle(CJ.ink)

                    if let trad = entry.char.traditional {
                        Text(trad)
                            .font(.system(size: 13))
                            .foregroundStyle(CJ.inkMute)
                    }

                    Text(entry.char.pinyin)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(CJ.vermillion)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)

                // Divider
                Rectangle()
                    .fill(hexColor("#D6CCB4"))
                    .frame(width: 0.5)
                    .padding(.vertical, 20)

                // Right — metadata
                VStack(alignment: .leading, spacing: 6) {
                    Label("HSK \(entry.char.hskLevel)", systemImage: "graduationcap.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(CJ.hskColor(for: entry.char.hskLevel))

                    Text(entry.char.meaning)
                        .font(.system(size: 11))
                        .foregroundStyle(CJ.inkMid)
                        .lineLimit(4)
                        .fixedSize(horizontal: false, vertical: false)

                    Spacer()

                    Text("每日一字")
                        .font(.system(size: 9))
                        .foregroundStyle(CJ.inkMute)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
            }
        }
    }
}

// MARK: - Large Widget (home screen 4×4)

struct LargeWidgetView: View {
    let entry: DailyHanziEntry

    var body: some View {
        ZStack {
            CJ.paper
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("每日一字")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(CJ.inkMute)
                    Spacer()
                    Text("HSK \(entry.char.hskLevel)")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(CJ.hskColor(for: entry.char.hskLevel))
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                Spacer()

                // Main character — large
                Text(entry.char.character)
                    .font(.system(size: 120, weight: .ultraLight))
                    .foregroundStyle(CJ.ink)

                if let trad = entry.char.traditional {
                    Text("Traditional: \(trad)")
                        .font(.system(size: 13))
                        .foregroundStyle(CJ.inkMute)
                        .padding(.top, 4)
                }

                Spacer()

                // Divider
                Rectangle()
                    .fill(Color(red: 0.839, green: 0.800, blue: 0.706))
                    .frame(height: 0.5)
                    .padding(.horizontal, 20)

                // Bottom — pinyin + meaning
                VStack(spacing: 6) {
                    Text(entry.char.pinyin)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(CJ.vermillion)

                    Text(entry.char.meaning)
                        .font(.system(size: 13))
                        .foregroundStyle(CJ.inkMid)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.horizontal, 20)
                }
                .padding(.vertical, 16)
            }
        }
    }
}

// MARK: - Lock screen circular

struct LockScreenCircularView: View {
    let entry: DailyHanziEntry

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Text(entry.char.character)
                .font(.system(size: 28, weight: .regular))
        }
    }
}

// MARK: - Lock screen inline (single line)

struct LockScreenInlineView: View {
    let entry: DailyHanziEntry

    var body: some View {
        // Inline accessory renders as a single line of text
        Text("\(entry.char.character)  \(entry.char.pinyin)  \(entry.char.meaning)")
            .lineLimit(1)
    }
}

// MARK: - Lock screen rectangular (small block)

struct LockScreenRectangularView: View {
    let entry: DailyHanziEntry

    var body: some View {
        HStack(spacing: 8) {
            Text(entry.char.character)
                .font(.system(size: 28, weight: .regular))

            VStack(alignment: .leading, spacing: 1) {
                Text(entry.char.pinyin)
                    .font(.system(size: 11, weight: .semibold))
                Text(entry.char.meaning)
                    .font(.system(size: 10))
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Entry View dispatcher

struct DailyHanziEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: DailyHanziEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
#if os(iOS)
        case .accessoryCircular:
            LockScreenCircularView(entry: entry)
        case .accessoryInline:
            LockScreenInlineView(entry: entry)
        case .accessoryRectangular:
            LockScreenRectangularView(entry: entry)
#endif
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Supported families

private var supportedWidgetFamilies: [WidgetFamily] {
#if os(iOS)
    [.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryInline, .accessoryRectangular]
#else
    [.systemSmall, .systemMedium, .systemLarge]
#endif
}

// MARK: - Widget definition

struct DailyHanziWidget: Widget {
    let kind = "DailyHanziWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DailyHanziProvider()) { entry in
            DailyHanziEntryView(entry: entry)
                .containerBackground(CJ.paper, for: .widget)
                .widgetURL(URL(string: "cangjie://daily-hanzi/\(entry.char.character.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "")"))
        }
        .configurationDisplayName("Daily Hanzi")
        .description("A new Chinese character every day.")
        .supportedFamilies(supportedWidgetFamilies)
    }
}

// MARK: - Previews

#Preview("Small", as: .systemSmall) {
    DailyHanziWidget()
} timeline: {
    DailyHanziEntry(date: .now, char: sampleChar)
}

#Preview("Medium", as: .systemMedium) {
    DailyHanziWidget()
} timeline: {
    DailyHanziEntry(date: .now, char: sampleChar)
}

#if os(iOS)
#Preview("Lock Inline", as: .accessoryInline) {
    DailyHanziWidget()
} timeline: {
    DailyHanziEntry(date: .now, char: sampleChar)
}

#Preview("Lock Rect", as: .accessoryRectangular) {
    DailyHanziWidget()
} timeline: {
    DailyHanziEntry(date: .now, char: sampleChar)
}
#endif
