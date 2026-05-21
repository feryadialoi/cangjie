//
//  TodayView.swift
//  cangjie
//

import SwiftUI

struct TodayView: View {
    @ObservedObject private var database = ChineseCharacterDatabase.shared
    @ObservedObject private var srs = SRSStore.shared
    @StateObject private var speechSynthesizer = ChineseSpeechSynthesizer()
    @State private var selectedCharacter: ChineseCharacter?
    @State private var showingReview = false
    @State private var showingFlashcards = false
    @State private var showingListening = false
    @State private var showingSentenceBuilder = false
    @State private var showingStoryMode = false
    @AppStorage("dailyGoal") private var dailyGoal: Int = 20
    @AppStorage("dailyCardsReviewed") private var dailyCardsReviewed: Int = 0
    @AppStorage("dailyGoalDate") private var dailyGoalDate: String = ""

    private var todayCardsReviewed: Int {
        let today = DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .none)
        return dailyGoalDate == today ? dailyCardsReviewed : 0
    }

    // Pick today's character deterministically by day-of-era (matches widget formula)
    private var todayCharacter: ChineseCharacter? {
        guard !database.characters.isEmpty else { return nil }
        let dayNumber = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 1
        let index = dayNumber % database.characters.count
        return database.characters[index]
    }

    // Recently added — use first 6 HSK1 chars as "recently studied" placeholder
    private var recentCharacters: [ChineseCharacter] {
        Array(database.characters.prefix(6))
    }

    // 60 rotating facts — one per day, same seed as the daily character
    private let dailyFacts: [String] = [
        "The character 愁 (sorrow) combines 秋 (autumn) and 心 (heart) — ancient Chinese saw autumn as the season of melancholy.",
        "Chinese has been written continuously for over 3,000 years, making it the world's oldest continuously used writing system.",
        "The character 明 (bright) combines 日 (sun) and 月 (moon) — two sources of natural light joined into one idea.",
        "There are over 50,000 Chinese characters in total, but only about 2,500 are needed for everyday literacy.",
        "The four treasures of the study (文房四宝) are brush, ink stick, inkstone, and paper.",
        "Oracle bone script (甲骨文), the earliest form of Chinese writing, was used to record divination results around 1200 BCE.",
        "The character 森 (forest) is simply 木 (tree) written three times — repetition creates abundance in Chinese.",
        "Chinese tones are not about volume — they describe the pitch contour of a syllable. Mandarin has four tones plus a neutral tone.",
        "The radical 女 (woman) appears in 好 (good), 妈 (mother), and 姐 (elder sister) — many characters related to people contain it.",
        "Wang Xizhi (王羲之), the 4th-century calligrapher, is revered as the 'Sage of Calligraphy.' His work 兰亭序 is considered the finest cursive script ever written.",
        "The character 休 (rest) shows a person 人 leaning against a tree 木 — a pictographic story of taking a break.",
        "HSK 1 covers only 150 words — enough to introduce yourself, count to 100, and ask for directions.",
        "The Chinese writing system uses no alphabet. Each character is a syllable that carries meaning — it is a logographic system.",
        "The Kangxi Dictionary (康熙字典), compiled in 1716, organized 47,035 characters under 214 radicals still used today.",
        "The character 泪 (tear) is made of 水 (water) and 目 (eye) — water from the eye.",
        "Cangjie (倉頡), a legendary official of the Yellow Emperor, is credited with inventing Chinese writing after observing bird tracks.",
        "The Great Wall took centuries to build and is called 万里长城 — the '10,000 li long wall.' One li is about 500 meters.",
        "Chinese uses measure words (量词). You do not say 'three books'; you say '三本书' — three flat-bound books.",
        "The character 家 (home/family) shows a pig 豕 under a roof 宀 — in ancient times, a home that had livestock was a prosperous family.",
        "Seal script (篆书) was the standard writing style of the Qin dynasty (221–206 BCE) and is still used on official seals today.",
        "The expression 马到成功 (mǎ dào chénggū) means 'success upon the horse's arrival' — wishing someone instant achievement.",
        "The character 听 (to listen) in simplified Chinese contains 口 (mouth) and 斤 (axe) — radically simplified from the traditional form 聽.",
        "Confucius (孔子) said: 学而时习之，不亦说乎 — 'To learn and then practice what you have learned — is that not a joy?'",
        "The stroke order for Chinese characters is not arbitrary: it follows rules — top before bottom, left before right, outside before inside.",
        "The character 囚 (prisoner) shows a person 人 inside an enclosure 口 (box) — a person trapped.",
        "In Chinese poetry, the number 三 (three) often means 'many' rather than exactly three. 三人行，必有我师 means 'among any group, there is always someone to learn from.'",
        "The character 鱼 (fish) evolved from a pictograph of a fish with scales, tail, and fins — you can still see the outline in the traditional form 魚.",
        "Chinese brush calligraphy has eight fundamental strokes, named after the character 永 (eternal) — the 永字八法.",
        "The word for 'crisis' in Chinese, 危机 (wēijī), contains both 危 (danger) and 机 (opportunity) — a nuance often cited in speeches.",
        "HSK 3 requires about 600 words — enough for basic conversations about work, family, health, and travel.",
        "The character 爱 (love) in simplified form lost the 心 (heart) radical in simplification. The traditional 愛 still contains a heart.",
        "China's four great classical novels include 红楼梦 (Dream of the Red Chamber), considered the pinnacle of Chinese literary fiction.",
        "The radicals 氵(water) and 火 (fire) are among the most common. 氵appears in 河 (river), 海 (sea), 泳 (swim), and hundreds more.",
        "The character 品 (quality/character) is three 口 (mouth) stacked — voices in agreement produce quality judgment.",
        "Chinese New Year follows a lunisolar calendar. The Spring Festival (春节) marks the start of the year with fireworks to ward off the mythical beast Nian (年).",
        "The philosopher Laozi wrote 道德经 (Tao Te Ching) in approximately 81 short chapters — one of the most translated books in history.",
        "To master 2,000 characters, a learner typically needs 1,200–1,500 hours of study. Native children learn through immersion over 6–8 years.",
        "The character 木 (tree) is a pictograph. Add a horizontal line at the base to get 本 (root/origin). Add it near the top to get 末 (tip/end).",
        "Chengyu (成语) are four-character idioms with origins in classical literature. There are over 5,000 commonly used ones.",
        "The four tones of Mandarin: 1st (flat, mā), 2nd (rising, má), 3rd (dipping, mǎ), 4th (falling, mà). The syllable 'ma' alone has four distinct meanings.",
        "The character 北 (north) originally depicted two people standing back to back — ancient Chinese faced south, putting north behind them.",
        "Traditional Chinese is still used in Taiwan, Hong Kong, and Macau. Simplified Chinese was introduced in mainland China in the 1950s.",
        "The word 再见 (zàijiàn) means 'goodbye' — literally 'again see.' You are promising to see someone again.",
        "The character 心 (heart) appears as a radical in hundreds of characters: 思 (think), 忘 (forget), 忍 (endure), 恨 (hate).",
        "Classical Chinese poetry uses strict tonal patterns and rhyme schemes. The Tang dynasty (618–907 CE) is considered the golden age of Chinese poetry.",
        "The character 日 (sun/day) evolved from a circle with a dot in the centre — a pictograph of the sun. Over centuries it became a rectangle.",
        "The phrase 一石二鸟 (yī shí èr niǎo) means 'one stone, two birds' — the Chinese equivalent of killing two birds with one stone.",
        "Pinyin was developed in the 1950s as a Romanization system for Mandarin. It was officially adopted by China in 1958 and the UN in 1979.",
        "The character 雨 (rain) shows raindrops falling from clouds — one of the most visually intuitive pictographs in modern Chinese.",
        "The Tang poet Du Fu (杜甫) and Li Bai (李白) are often paired as China's two greatest poets — their styles contrasted: Du Fu reflective, Li Bai lyrical.",
        "The character 人 (person) is a simple two-stroke pictograph of a walking human — one of the first characters Chinese children learn.",
        "HSK 5 covers 2,500 words and is roughly equivalent to C1 level — comfortable reading newspapers and watching films without subtitles.",
        "The character 中 (middle/China) depicts an arrow hitting the centre of a target — perfect aim is the middle.",
        "The Silk Road connected China to Central Asia, the Middle East, and Europe for over 1,000 years, carrying silk, spices, and ideas.",
        "Zhuyin (注音符号), also called Bopomofo, is a phonetic system used in Taiwan instead of Pinyin. It has 37 symbols.",
        "The character 好 (good) combines 女 (woman) and 子 (child) — a woman with a child was considered a good and complete picture.",
        "Chinese has no plurals, no verb conjugation, and no grammatical gender — making its grammar simpler than many European languages.",
        "The phrase 加油 (jiā yóu) literally means 'add oil' — it is the universal Chinese cheer for encouragement and perseverance.",
        "The character 龙 (dragon) — 龍 in traditional form — appears in Chinese culture as a symbol of imperial power, good fortune, and strength.",
        "The Book of Songs (诗经), compiled around 600 BCE, is China's oldest poetry anthology and contains 305 poems still studied today.",
    ]

    private var todayFact: String {
        let dayNumber = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 1
        return dailyFacts[dayNumber % dailyFacts.count]
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE · MMMM d"
        return f.string(from: Date())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                masthead
                if let char = todayCharacter {
                    featuredCharacter(char)
                }
                didYouKnowCard
                quickActions
                recentSection
                collectionsSection
            }
            .padding(.bottom, 100)
        }
        .background(CJColors.paperDynamic.ignoresSafeArea())
        .sheet(item: $selectedCharacter) { character in
            NavigationView {
                CharacterDetailView(character: character, speechSynthesizer: speechSynthesizer)
            }
            .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(isPresented: $showingReview) {
            SRSReviewView()
                .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(isPresented: $showingFlashcards) {
            FlashcardView()
                .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(isPresented: $showingListening) {
            ListeningView()
                .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(isPresented: $showingSentenceBuilder) {
            SentenceBuilderView()
                .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(isPresented: $showingStoryMode) {
            StoryModeView()
                .presentationBackground(CJColors.paperDynamic)
        }
    }

    // MARK: - Masthead

    private var masthead: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(dateString.uppercased())
                .font(.system(size: 10, weight: .regular))
                .kerning(2.5)
                .foregroundColor(CJColors.inkMuteDynamic)

            HStack(alignment: .lastTextBaseline, spacing: 0) {
                Text("Cangjie")
                    .font(Font.custom("Georgia", size: 42))
                    .kerning(-0.5)
                    .foregroundColor(CJColors.inkDynamic)
                Text(" 倉頡")
                    .font(CJFont.hanLarge(28))
                    .foregroundColor(CJColors.vermillionDynamic)
            }
            .padding(.top, 14)

            Text(L.tagline)
                .font(Font.custom("Georgia", size: 13).italic())
                .foregroundColor(CJColors.inkMuteDynamic)
                .padding(.top, 6)

            // Daily goal progress
            let progress = min(1.0, Double(todayCardsReviewed) / Double(dailyGoal))
            let isComplete = todayCardsReviewed >= dailyGoal
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(L.dailyGoal)
                        .font(.system(size: 10, weight: .semibold))
                        .kerning(1.0)
                        .foregroundColor(CJColors.inkMuteDynamic)
                    Spacer()
                    Text(isComplete ? L.goalComplete : "\(todayCardsReviewed) / \(dailyGoal) cards")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(isComplete ? CJColors.mossDynamic : CJColors.inkMuteDynamic)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(CJColors.paperEdgeDynamic)
                            .frame(height: 4)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(isComplete ? CJColors.mossDynamic : CJColors.vermillionDynamic)
                            .frame(width: geo.size.width * progress, height: 4)
                    }
                }
                .frame(height: 4)
            }
            .padding(.top, 16)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 16)
        .overlay(alignment: .bottom) {
            HairlineRule()
        }
    }

    // MARK: - Featured character

    private func featuredCharacter(_ char: ChineseCharacter) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text("◆")
                    .foregroundColor(CJColors.vermillionDynamic)
                    .font(.system(size: 10))
                Text(L.todayCharacter)
                    .font(.system(size: 10, weight: .regular))
                    .kerning(2.5)
                    .foregroundColor(CJColors.inkMuteDynamic)
            }
            .padding(.top, 22)

            Button {
                selectedCharacter = char
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    // Top row — hanzi + info
                    HStack(alignment: .top, spacing: 22) {
                        // Character box
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(CJColors.paperDynamic)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                                )
                            Text(char.character)
                                .font(CJFont.hanLarge(72))
                                .foregroundColor(CJColors.inkDynamic)
                        }
                        .frame(width: 96, height: 96)

                        VStack(alignment: .leading, spacing: 4) {
                            PinyinText(text: char.pinyin, size: 22)
                            Text(char.meaning)
                                .font(Font.custom("Georgia", size: 15).italic())
                                .foregroundColor(CJColors.inkSoftDynamic)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                                .padding(.top, 2)
                            HStack(spacing: 10) {
                                HSKBadge(level: char.hskLevel)
                                if char.strokes.count > 0 {
                                    Text("\(char.strokes.count) strokes")
                                        .font(.system(size: 9.5, weight: .regular))
                                        .kerning(1.5)
                                        .foregroundColor(CJColors.inkMuteDynamic)
                                }
                            }
                            .padding(.top, 8)
                        }
                        .padding(.top, 4)
                    }

                    // Etymology excerpt
                    if !char.examples.isEmpty {
                        HairlineRule()
                            .padding(.top, 16)
                        HStack(spacing: 12) {
                            ForEach(char.examples.prefix(2)) { example in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(example.phrase)
                                        .font(CJFont.hanLarge(18))
                                        .foregroundColor(CJColors.inkDynamic)
                                    Text(example.meaning)
                                        .font(Font.custom("Georgia", size: 11).italic())
                                        .foregroundColor(CJColors.inkMuteDynamic)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if example.id != char.examples.prefix(2).last?.id {
                                    Rectangle()
                                        .fill(CJColors.ruleDynamic)
                                        .frame(width: 0.5)
                                        .frame(height: 32)
                                }
                            }
                        }
                        .padding(.top, 14)
                    }

                    // Read more
                    Text(L.readFullEntry)
                        .font(.system(size: 11, weight: .semibold))
                        .kerning(1.5)
                        .foregroundColor(CJColors.vermillionDynamic)
                        .padding(.top, 14)
                }
                .padding(22)
                .background(CJColors.paperCardDynamic)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }

    // MARK: - Did You Know card

    private var didYouKnowCard: some View {
        ZStack(alignment: .topTrailing) {
            // Decorative faint 知 character
            Text("知")
                .font(CJFont.hanLarge(48))
                .foregroundColor(CJColors.inkFaintDynamic.opacity(0.15))
                .padding(.top, 12)
                .padding(.trailing, 14)

            VStack(alignment: .leading, spacing: 10) {
                Text(L.didYouKnow)
                    .font(.system(size: 9, weight: .semibold))
                    .kerning(2.0)
                    .foregroundColor(CJColors.vermillionDynamic)

                Text(todayFact)
                    .font(Font.custom("Georgia", size: 15).italic())
                    .foregroundColor(CJColors.inkSoftDynamic)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(CJColors.paperCardDynamic)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
            )
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
    }

    // MARK: - Quick actions

    private var quickActions: some View {
        VStack(spacing: 10) {
            // SRS review row — only shown when cards are due
            if srs.dueCount > 0 {
                Button { showingReview = true } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(CJColors.paperDeepDynamic)
                            Image(systemName: "rectangle.stack")
                                .font(.system(size: 18, weight: .light))
                                .foregroundColor(CJColors.vermillionDynamic)
                        }
                        .frame(width: 44, height: 44)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(L.reviewDueCards)
                                .font(Font.custom("Georgia", size: 16))
                                .foregroundColor(CJColors.inkDynamic)
                            Text("\(srs.dueCount) \(srs.dueCount == 1 ? L.cardReady : L.cardsReady)")
                                .font(.system(size: 13))
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .light))
                            .foregroundColor(CJColors.inkFaintDynamic)
                    }
                    .padding(14)
                    .cjCard(cornerRadius: 14)
                }
                .buttonStyle(PlainButtonStyle())
            }

            // Flashcard row
            Button { showingFlashcards = true } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(CJColors.paperDeepDynamic)
                        Image(systemName: "rectangle.on.rectangle")
                            .font(.system(size: 18, weight: .light))
                            .foregroundColor(CJColors.indigoDynamic)
                    }
                    .frame(width: 44, height: 44)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(L.flashcardDrill)
                            .font(Font.custom("Georgia", size: 16))
                            .foregroundColor(CJColors.inkDynamic)
                        Text(L.flashcardSub)
                            .font(.system(size: 13))
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .light))
                        .foregroundColor(CJColors.inkFaintDynamic)
                }
                .padding(14)
                .cjCard(cornerRadius: 14)
            }
            .buttonStyle(PlainButtonStyle())

            // Listening row
            Button { showingListening = true } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(CJColors.paperDeepDynamic)
                        Image(systemName: "ear")
                            .font(.system(size: 18, weight: .light))
                            .foregroundColor(CJColors.mossDynamic)
                    }
                    .frame(width: 44, height: 44)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(L.listeningDrill)
                            .font(Font.custom("Georgia", size: 16))
                            .foregroundColor(CJColors.inkDynamic)
                        Text(L.listeningSub)
                            .font(.system(size: 13))
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .light))
                        .foregroundColor(CJColors.inkFaintDynamic)
                }
                .padding(14)
                .cjCard(cornerRadius: 14)
            }
            .buttonStyle(PlainButtonStyle())

            // Sentence builder row
            Button { showingSentenceBuilder = true } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(CJColors.paperDeepDynamic)
                        Image(systemName: "text.word.spacing")
                            .font(.system(size: 18, weight: .light))
                            .foregroundColor(Color(light: Color(hex: "#9A6A1F"), dark: Color(hex: "#C49040")))
                    }
                    .frame(width: 44, height: 44)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(L.sentenceBuilder)
                            .font(Font.custom("Georgia", size: 16))
                            .foregroundColor(CJColors.inkDynamic)
                        Text(L.sentenceSub)
                            .font(.system(size: 13))
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .light))
                        .foregroundColor(CJColors.inkFaintDynamic)
                }
                .padding(14)
                .cjCard(cornerRadius: 14)
            }
            .buttonStyle(PlainButtonStyle())

            // Story Mode row
            Button { showingStoryMode = true } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(CJColors.paperDeepDynamic)
                        Image(systemName: "bubble.left.and.bubble.right")
                            .font(.system(size: 18, weight: .light))
                            .foregroundColor(CJColors.mossDynamic)
                    }
                    .frame(width: 44, height: 44)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Story Mode")
                            .font(Font.custom("Georgia", size: 16))
                            .foregroundColor(CJColors.inkDynamic)
                        Text("AI conversation practice")
                            .font(.system(size: 13))
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .light))
                        .foregroundColor(CJColors.inkFaintDynamic)
                }
                .padding(14)
                .cjCard(cornerRadius: 14)
            }
            .buttonStyle(PlainButtonStyle())

            HStack(spacing: 10) {
                TodayQuickAction(icon: "camera.viewfinder", label: L.scanHanzi, sub: L.useCamera)
                TodayQuickAction(icon: "pencil.and.scribble", label: L.practice, sub: L.traceToday)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 28)
    }

    // MARK: - Recent section

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            CJSectionHeader(label: L.recentlyStudied, marker: "§")
                .padding(.horizontal, 24)
                .padding(.top, 28)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 8) {
                ForEach(recentCharacters) { char in
                    Button {
                        selectedCharacter = char
                    } label: {
                        VStack(spacing: 8) {
                            Text(char.character)
                                .font(CJFont.hanLarge(36))
                                .foregroundColor(CJColors.inkDynamic)
                            PinyinText(text: char.pinyin, size: 12)
                            Text(char.meaning)
                                .font(Font.custom("Georgia", size: 11).italic())
                                .foregroundColor(CJColors.inkMuteDynamic)
                                .lineLimit(1)
                        }
                        .padding(.vertical, 14)
                        .padding(.horizontal, 8)
                        .frame(maxWidth: .infinity)
                        .background(CJColors.paperCardDynamic)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 18)
        }
    }

    // MARK: - Collections

    private var collectionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            CJSectionHeader(label: L.collections, marker: "§")
                .padding(.horizontal, 24)
                .padding(.top, 28)

            VStack(spacing: 8) {
                CollectionRow(
                    title: "Mountains & Waters",
                    sub: "山水 · landscape primer",
                    count: 24,
                    accent: CJColors.mossDynamic
                )
                CollectionRow(
                    title: "The Eight Principles",
                    sub: "永字八法 · fundamentals",
                    count: 8,
                    accent: CJColors.vermillionDynamic
                )
                CollectionRow(
                    title: "Heart Radical",
                    sub: "心 · emotion & thought",
                    count: 36,
                    accent: CJColors.indigoDynamic
                )
            }
            .padding(.horizontal, 24)
        }
    }
}

// MARK: - Supporting views

private struct TodayQuickAction: View {
    let icon: String
    let label: String
    let sub: String

    var body: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(CJColors.paperDeepDynamic)
                    .frame(width: 34, height: 34)
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundColor(CJColors.inkDynamic)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(Font.custom("Georgia", size: 14).weight(.medium))
                    .foregroundColor(CJColors.inkDynamic)
                Text(sub)
                    .font(Font.custom("Georgia", size: 11).italic())
                    .foregroundColor(CJColors.inkMuteDynamic)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CJColors.paperCardDynamic)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
        )
    }
}

private struct CollectionRow: View {
    let title: String
    let sub: String
    let count: Int
    let accent: Color

    var body: some View {
        HStack(spacing: 14) {
            Rectangle()
                .fill(accent)
                .frame(width: 4, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 1))

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(Font.custom("Georgia", size: 15).weight(.medium))
                    .foregroundColor(CJColors.inkDynamic)
                Text(sub)
                    .font(Font.custom("Georgia", size: 12.5).italic())
                    .foregroundColor(CJColors.inkMuteDynamic)
            }

            Spacer()

            Text("\(count)")
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(CJColors.inkMuteDynamic)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(CJColors.paperCardDynamic)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
        )
    }
}
