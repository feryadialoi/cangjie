//
//  PoemWidget.swift
//  widget
//

import WidgetKit
import SwiftUI

private struct CJ {
    static var paper:   Color { Color(red: 0.957, green: 0.933, blue: 0.875) }
    static var ink:     Color { Color(red: 0.106, green: 0.094, blue: 0.071) }
    static var inkMute: Color { Color(red: 0.545, green: 0.510, blue: 0.459) }
}

// MARK: - Poem data (same 20 poems as TodayView)

struct WidgetPoem {
    let title: String
    let author: String
    let dynasty: String
    let firstLine: String   // just first line for widget
    let lines: [String]
}

private let poems: [WidgetPoem] = [
    WidgetPoem(title: "静夜思", author: "李白", dynasty: "唐", firstLine: "床前明月光，疑是地上霜。", lines: ["床前明月光，疑是地上霜。", "举头望明月，低头思故乡。"]),
    WidgetPoem(title: "春晓", author: "孟浩然", dynasty: "唐", firstLine: "春眠不觉晓，处处闻啼鸟。", lines: ["春眠不觉晓，处处闻啼鸟。", "夜来风雨声，花落知多少。"]),
    WidgetPoem(title: "登鹳雀楼", author: "王之涣", dynasty: "唐", firstLine: "白日依山尽，黄河入海流。", lines: ["白日依山尽，黄河入海流。", "欲穷千里目，更上一层楼。"]),
    WidgetPoem(title: "相思", author: "王维", dynasty: "唐", firstLine: "红豆生南国，春来发几枝。", lines: ["红豆生南国，春来发几枝。", "愿君多采撷，此物最相思。"]),
    WidgetPoem(title: "悯农", author: "李绅", dynasty: "唐", firstLine: "锄禾日当午，汗滴禾下土。", lines: ["锄禾日当午，汗滴禾下土。", "谁知盘中餐，粒粒皆辛苦。"]),
    WidgetPoem(title: "江雪", author: "柳宗元", dynasty: "唐", firstLine: "千山鸟飞绝，万径人踪灭。", lines: ["千山鸟飞绝，万径人踪灭。", "孤舟蓑笠翁，独钓寒江雪。"]),
    WidgetPoem(title: "望庐山瀑布", author: "李白", dynasty: "唐", firstLine: "日照香炉生紫烟，遥看瀑布挂前川。", lines: ["日照香炉生紫烟，遥看瀑布挂前川。", "飞流直下三千尺，疑是银河落九天。"]),
    WidgetPoem(title: "赠汪伦", author: "李白", dynasty: "唐", firstLine: "李白乘舟将欲行，忽闻岸上踏歌声。", lines: ["李白乘舟将欲行，忽闻岸上踏歌声。", "桃花潭水深千尺，不及汪伦送我情。"]),
    WidgetPoem(title: "早发白帝城", author: "李白", dynasty: "唐", firstLine: "朝辞白帝彩云间，千里江陵一日还。", lines: ["朝辞白帝彩云间，千里江陵一日还。", "两岸猿声啼不住，轻舟已过万重山。"]),
    WidgetPoem(title: "春望", author: "杜甫", dynasty: "唐", firstLine: "国破山河在，城春草木深。", lines: ["国破山河在，城春草木深。", "感时花溅泪，恨别鸟惊心。"]),
    WidgetPoem(title: "山行", author: "杜牧", dynasty: "唐", firstLine: "远上寒山石径斜，白云生处有人家。", lines: ["远上寒山石径斜，白云生处有人家。", "停车坐爱枫林晚，霜叶红于二月花。"]),
    WidgetPoem(title: "竹里馆", author: "王维", dynasty: "唐", firstLine: "独坐幽篁里，弹琴复长啸。", lines: ["独坐幽篁里，弹琴复长啸。", "深林人不知，明月来相照。"]),
    WidgetPoem(title: "凉州词", author: "王翰", dynasty: "唐", firstLine: "葡萄美酒夜光杯，欲饮琵琶马上催。", lines: ["葡萄美酒夜光杯，欲饮琵琶马上催。", "醉卧沙场君莫笑，古来征战几人回。"]),
    WidgetPoem(title: "枫桥夜泊", author: "张继", dynasty: "唐", firstLine: "月落乌啼霜满天，江枫渔火对愁眠。", lines: ["月落乌啼霜满天，江枫渔火对愁眠。", "姑苏城外寒山寺，夜半钟声到客船。"]),
    WidgetPoem(title: "游子吟", author: "孟郊", dynasty: "唐", firstLine: "慈母手中线，游子身上衣。", lines: ["慈母手中线，游子身上衣。", "临行密密缝，意恐迟迟归。", "谁言寸草心，报得三春晖。"]),
    WidgetPoem(title: "泊船瓜洲", author: "王安石", dynasty: "宋", firstLine: "京口瓜洲一水间，钟山只隔数重山。", lines: ["京口瓜洲一水间，钟山只隔数重山。", "春风又绿江南岸，明月何时照我还。"]),
    WidgetPoem(title: "题西林壁", author: "苏轼", dynasty: "宋", firstLine: "横看成岭侧成峰，远近高低各不同。", lines: ["横看成岭侧成峰，远近高低各不同。", "不识庐山真面目，只缘身在此山中。"]),
    WidgetPoem(title: "如梦令", author: "李清照", dynasty: "宋", firstLine: "常记溪亭日暮，沉醉不知归路。", lines: ["常记溪亭日暮，沉醉不知归路。", "兴尽晚回舟，误入藕花深处。", "争渡，争渡，惊起一滩鸥鹭。"]),
    WidgetPoem(title: "黄鹤楼送孟浩然之广陵", author: "李白", dynasty: "唐", firstLine: "故人西辞黄鹤楼，烟花三月下扬州。", lines: ["故人西辞黄鹤楼，烟花三月下扬州。", "孤帆远影碧空尽，唯见长江天际流。"]),
    WidgetPoem(title: "水调歌头", author: "苏轼", dynasty: "宋", firstLine: "明月几时有？把酒问青天。", lines: ["明月几时有？把酒问青天。", "但愿人长久，千里共婵娟。"]),
]

private func todayPoem(for date: Date) -> WidgetPoem {
    let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 1
    return poems[day % poems.count]
}

// MARK: - Timeline entry

struct PoemEntry: TimelineEntry {
    let date: Date
    let poem: WidgetPoem
}

// MARK: - Provider

struct PoemProvider: TimelineProvider {
    func placeholder(in context: Context) -> PoemEntry {
        PoemEntry(date: .now, poem: poems[0])
    }
    func getSnapshot(in context: Context, completion: @escaping (PoemEntry) -> Void) {
        completion(PoemEntry(date: .now, poem: todayPoem(for: .now)))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<PoemEntry>) -> Void) {
        let entry = PoemEntry(date: .now, poem: todayPoem(for: .now))
        let nextMidnight = Calendar.current.nextDate(after: .now,
            matching: DateComponents(hour: 0, minute: 0), matchingPolicy: .nextTime) ?? Date().addingTimeInterval(86400)
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }
}

// MARK: - Pinyin line view (widget, always-on)

private struct PoemLineView: View {
    let line: String
    let fontSize: CGFloat

    private func isCJK(_ s: String) -> Bool {
        guard let v = s.unicodeScalars.first?.value else { return false }
        return (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v)
    }

    // Simple pinyin lookup table for common poem characters
    private func simplePinyin(_ char: String) -> String {
        let table: [String: String] = [
            "床":"chuáng","前":"qián","明":"míng","月":"yuè","光":"guāng",
            "疑":"yí","是":"shì","地":"dì","上":"shàng","霜":"shuāng",
            "举":"jǔ","头":"tóu","望":"wàng","低":"dī","思":"sī","故":"gù","乡":"xiāng",
            "春":"chūn","眠":"mián","不":"bù","觉":"jué","晓":"xiǎo",
            "处":"chù","闻":"wén","啼":"tí","鸟":"niǎo",
            "夜":"yè","来":"lái","风":"fēng","雨":"yǔ","声":"shēng",
            "花":"huā","落":"luò","知":"zhī","多":"duō","少":"shǎo",
            "白":"bái","日":"rì","依":"yī","山":"shān","尽":"jìn",
            "黄":"huáng","河":"hé","入":"rù","海":"hǎi","流":"liú",
            "欲":"yù","穷":"qióng","千":"qiān","里":"lǐ","目":"mù",
            "更":"gèng","一":"yī","层":"céng","楼":"lóu",
            "红":"hóng","豆":"dòu","生":"shēng","南":"nán","国":"guó",
            "发":"fā","几":"jǐ","枝":"zhī",
            "愿":"yuàn","君":"jūn","采":"cǎi","撷":"xié","此":"cǐ","物":"wù","最":"zuì","相":"xiāng",
            "锄":"chú","禾":"hé","当":"dāng","午":"wǔ","汗":"hàn","滴":"dī","下":"xià","土":"tǔ",
            "谁":"shuí","盘":"pán","中":"zhōng","餐":"cān","粒":"lì","皆":"jiē","辛":"xīn","苦":"kǔ",
            "飞":"fēi","绝":"jué","万":"wàn","径":"jìng","人":"rén","踪":"zōng","灭":"miè",
            "孤":"gū","舟":"zhōu","蓑":"suō","笠":"lì","翁":"wēng","独":"dú","钓":"diào","寒":"hán","江":"jiāng","雪":"xuě",
        ]
        return table[char] ?? ""
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 1) {
            ForEach(Array(line.map { String($0) }.enumerated()), id: \.offset) { _, char in
                if isCJK(char) {
                    VStack(spacing: 0) {
                        let py = simplePinyin(char)
                        if !py.isEmpty {
                            Text(py)
                                .font(.system(size: max(fontSize * 0.5, 7)))
                                .foregroundStyle(CJ.inkMute)
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                        } else {
                            Text(" ").font(.system(size: max(fontSize * 0.5, 7)))
                        }
                        Text(char)
                            .font(.system(size: fontSize))
                            .foregroundStyle(CJ.ink)
                    }
                } else {
                    Text(char)
                        .font(.system(size: fontSize))
                        .foregroundStyle(CJ.ink)
                        .padding(.bottom, 2)
                }
            }
        }
    }
}

// MARK: - View

struct PoemWidgetView: View {
    let entry: PoemEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
#if os(iOS)
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("\(entry.poem.title) · \(entry.poem.author)")
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
                ForEach(Array(entry.poem.lines.prefix(2).enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .font(.system(size: 11))
                        .lineLimit(1)
                }
            }
        case .accessoryInline:
            Text("诗 \(entry.poem.title) · \(entry.poem.lines.first ?? "")")
                .lineLimit(1)
#endif
        default:
            ZStack {
                CJ.paper
                VStack(alignment: .leading, spacing: 6) {
                    // Header
                    HStack {
                        Text("诗")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(CJ.inkMute)
                        Text("POEM OF THE DAY")
                            .font(.system(size: 9, weight: .semibold))
                            .kerning(1.5)
                            .foregroundStyle(CJ.inkMute)
                        Spacer()
                    }

                    // Title + author
                    HStack(alignment: .lastTextBaseline, spacing: 6) {
                        Text(entry.poem.title)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(CJ.ink)
                        Text("\(entry.poem.author) · \(entry.poem.dynasty)")
                            .font(.system(size: 9))
                            .foregroundStyle(CJ.inkMute)
                    }

                    // Poem lines with pinyin
                    VStack(alignment: .leading, spacing: 4) {
                        let linesToShow = family == .systemLarge ? entry.poem.lines : Array(entry.poem.lines.prefix(2))
                        ForEach(linesToShow, id: \.self) { line in
                            PoemLineView(line: line, fontSize: family == .systemLarge ? 14 : 12)
                        }
                    }

                    Spacer()
                }
                .padding(12)
            }
        }
    }
}

private var poemWidgetFamilies: [WidgetFamily] {
#if os(iOS)
    [.systemMedium, .systemLarge, .accessoryRectangular, .accessoryInline]
#else
    [.systemMedium, .systemLarge]
#endif
}

// MARK: - Widget

struct PoemWidget: Widget {
    let kind = "PoemWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PoemProvider()) { entry in
            PoemWidgetView(entry: entry)
                .containerBackground(CJ.paper, for: .widget)
        }
        .configurationDisplayName("Poem of the Day")
        .description("A daily classical Chinese poem with pinyin.")
        .supportedFamilies(poemWidgetFamilies)
    }
}
