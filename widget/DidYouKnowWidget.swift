//
//  DidYouKnowWidget.swift
//  widget
//

import WidgetKit
import SwiftUI

private struct CJ {
    static var paper:  Color { Color(red: 0.957, green: 0.933, blue: 0.875) }
    static var ink:    Color { Color(red: 0.106, green: 0.094, blue: 0.071) }
    static var inkMute: Color { Color(red: 0.545, green: 0.510, blue: 0.459) }
}

// MARK: - Facts (same 60 facts as TodayView)

private let facts: [String] = [
    "The character 愁 (sorrow) combines 秋 (autumn) and 心 (heart) — ancient Chinese saw autumn as the season of melancholy.",
    "Chinese has been written continuously for over 3,000 years — the world's oldest continuously used writing system.",
    "The character 明 (bright) combines 日 (sun) and 月 (moon) — two sources of natural light joined into one idea.",
    "There are over 50,000 Chinese characters, but only about 2,500 are needed for everyday literacy.",
    "The four treasures of the study (文房四宝) are brush, ink stick, inkstone, and paper.",
    "Oracle bone script (甲骨文) was used to record divination results around 1200 BCE.",
    "The character 森 (forest) is simply 木 (tree) written three times — repetition creates abundance.",
    "Chinese tones describe the pitch contour of a syllable. Mandarin has four tones plus a neutral tone.",
    "The radical 女 (woman) appears in 好 (good), 妈 (mother), and 姐 (elder sister).",
    "Wang Xizhi (王羲之) is revered as the 'Sage of Calligraphy.' His 兰亭序 is considered the finest cursive script ever written.",
    "The character 休 (rest) shows a person 人 leaning against a tree 木 — a pictographic story of taking a break.",
    "HSK 1 covers only 150 words — enough to introduce yourself, count to 100, and ask for directions.",
    "Chinese uses no alphabet. Each character is a syllable that carries meaning — a logographic system.",
    "The Kangxi Dictionary (康熙字典), compiled in 1716, organized 47,035 characters under 214 radicals.",
    "The character 泪 (tear) is made of 水 (water) and 目 (eye) — water from the eye.",
    "Cangjie (倉頡), a legendary official of the Yellow Emperor, invented Chinese writing after observing bird tracks.",
    "The Great Wall is called 万里长城 — the '10,000 li long wall.' One li is about 500 meters.",
    "Chinese uses measure words (量词). You say '三本书' — three flat-bound books, not simply 'three books'.",
    "The character 家 (home) shows a pig 豕 under a roof 宀 — a home with livestock was a prosperous family.",
    "Seal script (篆书) was the standard writing of the Qin dynasty and is still used on official seals today.",
    "The expression 马到成功 means 'success upon the horse's arrival' — wishing someone instant achievement.",
    "The character 听 (listen) in simplified Chinese contains 口 (mouth) and 斤 (axe).",
    "Confucius said: 学而时习之，不亦说乎 — 'To learn and practice what you've learned — is that not a joy?'",
    "Stroke order for Chinese characters follows rules: top before bottom, left before right, outside before inside.",
    "The character 囚 (prisoner) shows a person 人 inside an enclosure 口 — a person trapped.",
    "In Chinese poetry, 三 (three) often means 'many.' 三人行，必有我师 means 'in any group, there is always someone to learn from.'",
    "The character 鱼 (fish) evolved from a pictograph of a fish with scales, tail, and fins.",
    "Chinese brush calligraphy has eight fundamental strokes, named after the character 永 (eternal) — 永字八法.",
    "The word for 'crisis' in Chinese, 危机, contains both 危 (danger) and 机 (opportunity).",
    "HSK 3 requires about 600 words — enough for conversations about work, family, health, and travel.",
    "The character 爱 (love) in simplified form lost its 心 (heart). The traditional 愛 still contains a heart.",
    "China's four great classical novels include 红楼梦 (Dream of the Red Chamber).",
    "The radicals 氵(water) and 火 (fire) are among the most common in Chinese characters.",
    "The character 品 (quality) is three 口 (mouth) stacked — voices in agreement produce quality judgment.",
    "Chinese New Year follows a lunisolar calendar. The Spring Festival (春节) marks the new year.",
    "Laozi wrote 道德经 in approximately 81 short chapters — one of the most translated books in history.",
    "To master 2,000 characters typically requires 1,200–1,500 hours of study.",
    "Add a line at the base of 木 (tree) to get 本 (root/origin). Add it near the top to get 末 (tip/end).",
    "Chengyu (成语) are four-character idioms with origins in classical literature. There are over 5,000.",
    "Mandarin's four tones: flat (mā), rising (má), dipping (mǎ), falling (mà) — 'ma' has four distinct meanings.",
    "The character 北 (north) originally depicted two people standing back to back.",
    "Traditional Chinese is still used in Taiwan, Hong Kong, and Macau.",
    "再见 (goodbye) literally means 'again see' — you are promising to see someone again.",
    "The character 心 (heart) appears as a radical in 思 (think), 忘 (forget), 忍 (endure), 恨 (hate).",
    "The Tang dynasty (618–907 CE) is considered the golden age of Chinese poetry.",
    "The character 日 (sun) evolved from a circle with a dot — a pictograph of the sun.",
    "Chinese has no grammatical gender, no verb conjugation, and no plural forms.",
    "The character 人 (person) is one of the simplest — two strokes depicting a person standing.",
    "The Silk Road connected China to the Mediterranean world for over 1,500 years.",
    "The character 中 (middle/China) depicts an arrow hitting the center of a target.",
    "Li Bai (李白) wrote over 1,000 poems. He is known as the 'Poet Immortal' (诗仙).",
    "The character 水 (water) is a pictograph of a flowing river with currents.",
    "Chinese calligraphy is considered one of the highest art forms — as important as painting.",
    "The phrase 加油 (jiā yóu) literally means 'add oil' but is used to cheer someone on.",
    "The character 山 (mountain) depicts three peaks — the classic silhouette of a mountain range.",
    "Du Fu (杜甫) is known as the 'Poet Sage' (诗圣) for his humanist, socially conscious verse.",
    "The character 火 (fire) is a pictograph of flames — you can see the shape in its strokes.",
    "一石二鸟 (one stone two birds) is the Chinese equivalent of 'killing two birds with one stone.'",
    "The character 雨 (rain) depicts raindrops falling from a cloud — still recognizable today.",
    "Wang Wei (王维) was a poet, painter, and musician — known as the 'Poet Buddha' (诗佛).",
]

private func todayFact(for date: Date) -> String {
    let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 1
    return facts[day % facts.count]
}

// MARK: - Timeline entry

struct DidYouKnowEntry: TimelineEntry {
    let date: Date
    let fact: String
}

// MARK: - Provider

struct DidYouKnowProvider: TimelineProvider {
    func placeholder(in context: Context) -> DidYouKnowEntry {
        DidYouKnowEntry(date: .now, fact: facts[0])
    }
    func getSnapshot(in context: Context, completion: @escaping (DidYouKnowEntry) -> Void) {
        completion(DidYouKnowEntry(date: .now, fact: todayFact(for: .now)))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<DidYouKnowEntry>) -> Void) {
        let entry = DidYouKnowEntry(date: .now, fact: todayFact(for: .now))
        let nextMidnight = Calendar.current.nextDate(after: .now,
            matching: DateComponents(hour: 0, minute: 0), matchingPolicy: .nextTime) ?? Date().addingTimeInterval(86400)
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }
}

// MARK: - View

struct DidYouKnowWidgetView: View {
    let entry: DidYouKnowEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        ZStack {
            CJ.paper
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("知")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(CJ.inkMute)
                    Text("DID YOU KNOW")
                        .font(.system(size: 9, weight: .semibold))
                        .kerning(1.5)
                        .foregroundStyle(CJ.inkMute)
                    Spacer()
                }
                Text(entry.fact)
                    .font(.system(size: family == .systemLarge ? 14 : 12))
                    .foregroundStyle(CJ.ink)
                    .lineLimit(family == .systemLarge ? 8 : 5)
                Spacer()
            }
            .padding(14)
        }
    }
}

// MARK: - Widget

struct DidYouKnowWidget: Widget {
    let kind = "DidYouKnowWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DidYouKnowProvider()) { entry in
            DidYouKnowWidgetView(entry: entry)
                .containerBackground(CJ.paper, for: .widget)
        }
        .configurationDisplayName("Did You Know")
        .description("A daily Chinese culture or language fact.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
