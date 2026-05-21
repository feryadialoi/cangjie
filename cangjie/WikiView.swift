//
//  WikiView.swift
//  cangjie
//

import SwiftUI

// MARK: - Data models

struct WikiArticle: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let sections: [WikiSection]
}

struct WikiSection: Identifiable {
    let id = UUID()
    let heading: String
    let content: String
    let items: [WikiItem]

    init(_ heading: String, _ content: String = "", items: [WikiItem] = []) {
        self.heading = heading
        self.content = content
        self.items = items
    }
}

struct WikiItem: Identifiable {
    let id = UUID()
    let label: String
    let description: String
    let speakable: String?  // Chinese text to speak, nil for most items

    init(_ label: String, _ description: String, speak: String? = nil) {
        self.label = label
        self.description = description
        self.speakable = speak
    }
}

// MARK: - Content

private let wikiArticles: [WikiArticle] = [

    WikiArticle(
        title: "Hanzi", subtitle: "汉字 · Chinese Characters",
        icon: "character.book.closed.zh", color: .red,
        sections: [
            WikiSection("What is Hanzi?",
                """
                Hanzi (汉字, hànzì) are the logographic characters used to write Chinese. \
                Each character represents a syllable and carries meaning. \
                The system is one of the oldest continuously used writing systems in the world, \
                with oracle bone inscriptions dating back over 3,000 years.
                """),
            WikiSection("Simplified vs Traditional",
                """
                In the 1950s, the People's Republic of China launched a simplification reform \
                to reduce the number of strokes in complex characters and improve literacy. \
                The result was Simplified Chinese (简体字), used in Mainland China and Singapore. \
                Traditional Chinese (繁體字) is retained in Taiwan, Hong Kong, and Macau.
                """,
                items: [
                    WikiItem("爱 → 愛", "love — simplified removes the heart (心) radical inside"),
                    WikiItem("龙 → 龍", "dragon — simplified has 5 strokes vs 16"),
                    WikiItem("书 → 書", "book — 4 strokes vs 10"),
                    WikiItem("车 → 車", "vehicle — 4 strokes vs 7"),
                ]),
            WikiSection("The 8 Stroke Order Rules",
                "Every character follows these rules. Correct stroke order helps with legibility and handwriting speed.",
                items: [
                    WikiItem("1. Top → Bottom", "横 before 竖 when stacked"),
                    WikiItem("2. Left → Right", "left strokes before right"),
                    WikiItem("3. Horizontal → Vertical", "横 before 竖 when crossing"),
                    WikiItem("4. Outside → Inside", "enclosures before contents"),
                    WikiItem("5. Enter then close", "close the box last"),
                    WikiItem("6. Center → Sides", "vertical center stroke first"),
                    WikiItem("7. Right-to-left diagonals first", "撇 before 捺"),
                    WikiItem("8. Dots and minor strokes last", "added after the main structure"),
                ]),
            WikiSection("The 5 Basic Strokes",
                "All characters are built from combinations of these five strokes.",
                items: [
                    WikiItem("横 héng", "horizontal stroke — left to right"),
                    WikiItem("竖 shù", "vertical stroke — top to bottom"),
                    WikiItem("撇 piě", "left-falling stroke — top-right to bottom-left"),
                    WikiItem("捺 nà", "right-falling stroke — top-left to bottom-right"),
                    WikiItem("折 zhé", "turning stroke — changes direction mid-stroke"),
                ]),
            WikiSection("Radicals (部首)",
                """
                A radical (部首, bùshǒu) is a graphical component used to categorize and index characters. \
                There are 214 traditional Kangxi radicals. Knowing radicals helps you guess the meaning \
                or pronunciation of unfamiliar characters. For example:
                """,
                items: [
                    WikiItem("氵(water)", "characters with this often relate to liquids: 河, 海, 泳, 泡"),
                    WikiItem("木 (wood/tree)", "characters related to wood: 树, 桌, 椅, 板"),
                    WikiItem("口 (mouth)", "characters related to speaking or mouth: 吃, 喝, 叫, 唱"),
                    WikiItem("亻(person)", "characters related to people: 你, 他, 们, 作"),
                    WikiItem("心 (heart)", "characters related to emotions: 想, 忘, 情, 感"),
                ]),
            WikiSection("Character Types",
                "",
                items: [
                    WikiItem("Pictographs (象形)", "evolved from drawings: 日 (sun), 月 (moon), 山 (mountain)"),
                    WikiItem("Ideographs (指事)", "abstract concepts: 上 (above), 下 (below), 一二三"),
                    WikiItem("Compound ideographs (会意)", "combined meanings: 明 (bright) = 日 + 月"),
                    WikiItem("Phono-semantic (形声)", "~80% of characters — one part gives meaning, one gives sound"),
                    WikiItem("Loan characters (假借)", "borrowed for sound, original meaning lost"),
                ]),
        ]
    ),

    WikiArticle(
        title: "Pinyin", subtitle: "拼音 · Romanization System",
        icon: "textformat.abc", color: .blue,
        sections: [
            WikiSection("What is Pinyin?",
                """
                Pinyin (拼音, pīnyīn) literally means "spell sound." It is the official romanization \
                system for Standard Mandarin, developed in the 1950s and adopted by the PRC in 1958. \
                Pinyin uses the Latin alphabet plus diacritical marks to represent tones. \
                It is used to teach pronunciation, input Chinese on keyboards, and in dictionaries.
                """),
            WikiSection("The 4 Tones + Neutral",
                "Mandarin is a tonal language — the same syllable with different tones means completely different things.",
                items: [
                    WikiItem("1st tone ā (flat)", "mā 妈 — mother. High, level pitch. Like singing a note.", speak: "妈"),
                    WikiItem("2nd tone á (rising)", "má 麻 — hemp. Rises like asking a question in English.", speak: "麻"),
                    WikiItem("3rd tone ǎ (dipping)", "mǎ 马 — horse. Dips low then rises. The hardest tone.", speak: "马"),
                    WikiItem("4th tone à (falling)", "mà 骂 — scold. Sharp, falling. Like saying 'No!'", speak: "骂"),
                    WikiItem("Neutral tone (light)", "ma 吗 — question particle. Short and unstressed.", speak: "吗"),
                ]),
            WikiSection("Tone Sandhi (变调)",
                "Tones can change when certain syllables are spoken together.",
                items: [
                    WikiItem("Two 3rd tones", "The first becomes a 2nd tone: nǐ hǎo → ní hǎo (你好)"),
                    WikiItem("一 (yī)", "Changes based on what follows: yī, yí, yì depending on next tone"),
                    WikiItem("不 (bù)", "Becomes bú before a 4th tone: bú shì (不是)"),
                ]),
            WikiSection("Initials (声母)",
                "There are 21 initials (consonants that begin a syllable). Key groups to master:",
                items: [
                    WikiItem("b p m f", "labial — lips"),
                    WikiItem("d t n l", "dental — tongue tip to teeth"),
                    WikiItem("g k h", "velar — back of throat"),
                    WikiItem("j q x", "palatal — tongue to palate (no English equivalent)"),
                    WikiItem("zh ch sh r", "retroflex — tongue curled back (unique to Mandarin)"),
                    WikiItem("z c s", "sibilant — tongue behind teeth"),
                ]),
            WikiSection("Finals (韵母)",
                "There are 36 finals (vowel sounds and endings). The trickiest ones:",
                items: [
                    WikiItem("ü / yu", "rounded lips + 'ee' sound. Written as u after j, q, x, y"),
                    WikiItem("er", "like the English 'er' in 'her' — used in 儿化 (erhua)"),
                    WikiItem("-n vs -ng", "前 (qián) vs 强 (qiáng) — nasal endings differ"),
                    WikiItem("ian", "sounds like 'yen', not 'ee-an'"),
                    WikiItem("ui", "sounds like 'way', not 'oo-ee'"),
                ]),
            WikiSection("Common Mistakes",
                "",
                items: [
                    WikiItem("x ≠ sh", "xi (西) — x is softer, made at the palate, not retroflex"),
                    WikiItem("q ≠ ch", "qi (七) — q is palatalized, ch is retroflex"),
                    WikiItem("zh/ch/sh vs z/c/s", "retroflex vs non-retroflex — very different sounds"),
                    WikiItem("ü vs u", "lü (绿 green) vs lu (路 road) — rounded vs unrounded"),
                    WikiItem("3rd tone in isolation", "full 3rd tone sounds like a dip, in speech often just low"),
                ]),
        ]
    ),

    WikiArticle(
        title: "HSK", subtitle: "汉语水平考试 · Proficiency Test",
        icon: "graduationcap", color: .green,
        sections: [
            WikiSection("What is HSK?",
                """
                HSK (汉语水平考试, Hànyǔ Shuǐpíng Kǎoshì) is China's standardized proficiency test \
                for non-native Chinese speakers. It is administered by Hanban (汉办), affiliated with \
                the Chinese Ministry of Education. HSK scores are recognized worldwide for university \
                admission, scholarships, and employment.
                """),
            WikiSection("The New HSK (2021 Reform)",
                """
                In 2021, China introduced a new 9-level framework (新HSK) replacing the old 6-level system. \
                The new system is more rigorous and aligns with international language frameworks like CEFR.
                """,
                items: [
                    WikiItem("HSK 1 — 入门级", "~500 words · Complete beginner · CEFR A1"),
                    WikiItem("HSK 2 — 基础级", "~1,272 words · Basic · CEFR A2"),
                    WikiItem("HSK 3 — 初级", "~2,245 words · Elementary · CEFR B1"),
                    WikiItem("HSK 4 — 中等级", "~3,245 words · Intermediate · CEFR B2"),
                    WikiItem("HSK 5 — 高等级", "~4,316 words · Upper-intermediate · CEFR C1"),
                    WikiItem("HSK 6 — 精通级", "~5,456 words · Advanced · CEFR C2"),
                    WikiItem("HSK 7-8-9", "~11,092 words · Professional / Expert level"),
                ]),
            WikiSection("Old HSK (6 Levels) — Still Widely Referenced",
                "",
                items: [
                    WikiItem("HSK 1", "150 words — basic greetings, numbers, family"),
                    WikiItem("HSK 2", "300 words — daily life, shopping, travel"),
                    WikiItem("HSK 3", "600 words — can handle most daily situations"),
                    WikiItem("HSK 4", "1,200 words — can discuss abstract topics"),
                    WikiItem("HSK 5", "2,500 words — can read newspapers, watch TV"),
                    WikiItem("HSK 6", "5,000+ words — near-native, can write formal essays"),
                ]),
            WikiSection("This App's Coverage",
                "The characters in this app's library are organized by HSK level:",
                items: [
                    WikiItem("Beginner (绿)", "HSK 1 core vocabulary — ~110 characters"),
                    WikiItem("Intermediate (橙)", "HSK 2 vocabulary — ~120 characters"),
                    WikiItem("Advanced (红)", "HSK 3 vocabulary — ~100 characters"),
                ]),
            WikiSection("How to Use HSK for Study",
                "",
                items: [
                    WikiItem("Start with HSK 1", "Master the 150 most common words first — huge daily return"),
                    WikiItem("Learn in context", "Study words in example sentences, not isolation"),
                    WikiItem("Spaced repetition", "Review characters at increasing intervals (SRS)"),
                    WikiItem("Combine skills", "Reading + writing + listening — all reinforce each other"),
                    WikiItem("Register early", "HSK exams run multiple times a year at test centers globally"),
                ]),
            WikiSection("Useful Facts",
                "",
                items: [
                    WikiItem("3,500 characters", "cover ~99.5% of all text in everyday Mandarin"),
                    WikiItem("2,000 characters", "enough to read a newspaper with a dictionary"),
                    WikiItem("1 character ≠ 1 word", "many Chinese words are 2+ characters: 学习, 朋友"),
                    WikiItem("Tones on HSK", "HSK listening tests tones heavily — pinyin accuracy matters"),
                    WikiItem("TOCFL", "Taiwan's equivalent exam, tests Traditional Chinese"),
                ]),
        ]
    ),

    WikiArticle(
        title: "Tone Marks", subtitle: "声调符号 · Diacritics",
        icon: "music.note", color: .purple,
        sections: [
            WikiSection("What Are Tone Marks?",
                """
                Tone marks (声调符号, shēngdiào fúhào) are diacritical symbols placed above the main \
                vowel of a pinyin syllable to indicate which of the four tones (or neutral tone) to use. \
                Without tone marks, the same spelling can represent completely different words.
                """),
            WikiSection("The Four Mark Shapes",
                "",
                items: [
                    WikiItem("ā  (macron)", "1st tone — flat horizontal bar. High and level.", speak: "妈"),
                    WikiItem("á  (acute)", "2nd tone — rising diagonal. Like a question mark going up.", speak: "麻"),
                    WikiItem("ǎ  (caron)", "3rd tone — v-shape / inverted circumflex. Dip then rise.", speak: "马"),
                    WikiItem("à  (grave)", "4th tone — falling diagonal. Sharp and decisive.", speak: "骂"),
                    WikiItem("a  (bare)", "Neutral tone — no mark written. Short and unstressed.", speak: "吗"),
                ]),
            WikiSection("Where to Place the Mark",
                "The mark always goes on the main vowel of the final. Follow these rules in order:",
                items: [
                    WikiItem("Rule 1", "If there is an 'a' or 'e', it always takes the mark: māo, hēi"),
                    WikiItem("Rule 2", "If there is 'ou', the 'o' takes the mark: gǒu, lóu"),
                    WikiItem("Rule 3", "Otherwise, the last vowel takes the mark: guì, duì, liú"),
                ]),
            WikiSection("Tone Mark on ü",
                """
                The letter ü (with umlaut) represents a rounded front vowel. When combined with \
                j, q, x, or y, the two dots are dropped and it is written as u. The tone mark \
                is then placed on the u: ju → jū, qu → qú, xu → xǔ, yu → yù.
                """),
            WikiSection("Typing Tone Marks",
                "On most devices, pinyin input methods handle tones automatically. For manual input:",
                items: [
                    WikiItem("Number method", "Type the syllable + tone number: ma1=mā  ma2=má  ma3=mǎ  ma4=mà"),
                    WikiItem("iOS/macOS", "Long-press vowel keys to get diacritic options"),
                    WikiItem("Input method", "Chinese keyboards auto-apply tones from context"),
                ]),
            WikiSection("Examples Across All Tones",
                "",
                items: [
                    WikiItem("mā / má / mǎ / mà", "妈(mom) / 麻(hemp) / 马(horse) / 骂(scold)", speak: "妈麻马骂"),
                    WikiItem("bāo / báo / bǎo / bào", "包(bag) / 薄(thin) / 宝(treasure) / 抱(hug)", speak: "包薄宝抱"),
                    WikiItem("tāng / táng / tǎng / tàng", "汤(soup) / 糖(sugar) / 躺(lie down) / 烫(scald)", speak: "汤糖躺烫"),
                    WikiItem("shū / shú / shǔ / shù", "书(book) / 熟(cooked) / 鼠(mouse) / 树(tree)", speak: "书熟鼠树"),
                ]),
        ]
    ),

    WikiArticle(
        title: "Shēngmǔ", subtitle: "声母 · Initial Consonants",
        icon: "waveform", color: .orange,
        sections: [
            WikiSection("What Are Shēngmǔ?",
                """
                Shēngmǔ (声母) are the initial consonants that begin a Chinese syllable. \
                There are 21 initials in Standard Mandarin. Every syllable either starts with \
                one of these consonants or begins directly with a vowel (called a zero initial, 零声母).
                """),
            WikiSection("The 6 Groups",
                "Initials are organized by where and how they are articulated:",
                items: [
                    WikiItem("唇音 Labials", "b  p  m  f — lips"),
                    WikiItem("舌尖音 Dental", "d  t  n  l — tongue tip to upper teeth"),
                    WikiItem("舌根音 Velar", "g  k  h — back of tongue to soft palate"),
                    WikiItem("舌面音 Palatal", "j  q  x — tongue body to hard palate"),
                    WikiItem("翘舌音 Retroflex", "zh  ch  sh  r — tongue curled back"),
                    WikiItem("平舌音 Sibilant", "z  c  s — tongue flat behind teeth"),
                ]),
            WikiSection("All 21 Initials with Examples",
                "",
                items: [
                    WikiItem("b", "bā 八 (eight), bǐ 比 (compare)"),
                    WikiItem("p", "pá 爬 (climb), pǔ 普 (universal)"),
                    WikiItem("m", "mā 妈 (mom), mèi 妹 (sister)"),
                    WikiItem("f", "fàn 饭 (rice), fēi 飞 (fly)"),
                    WikiItem("d", "dà 大 (big), dōng 东 (east)"),
                    WikiItem("t", "tā 他 (he), tiān 天 (sky)"),
                    WikiItem("n", "nǐ 你 (you), nián 年 (year)"),
                    WikiItem("l", "lái 来 (come), lǎo 老 (old)"),
                    WikiItem("g", "gǒu 狗 (dog), guó 国 (country)"),
                    WikiItem("k", "kāi 开 (open), kě 可 (can)"),
                    WikiItem("h", "hǎo 好 (good), hé 和 (and)"),
                    WikiItem("j", "jiā 家 (home), jīn 今 (today)"),
                    WikiItem("q", "qù 去 (go), qián 钱 (money)"),
                    WikiItem("x", "xǐ 洗 (wash), xué 学 (study)"),
                    WikiItem("zh", "zhōng 中 (middle), zhè 这 (this)"),
                    WikiItem("ch", "chī 吃 (eat), chē 车 (vehicle)"),
                    WikiItem("sh", "shū 书 (book), shì 是 (to be)"),
                    WikiItem("r", "rén 人 (person), rì 日 (day)"),
                    WikiItem("z", "zài 在 (at), zì 字 (character)"),
                    WikiItem("c", "cài 菜 (dish), cóng 从 (from)"),
                    WikiItem("s", "sān 三 (three), shuō 说 (speak)"),
                ]),
            WikiSection("Retroflex vs Sibilant",
                """
                The most common pronunciation mistake among learners is confusing the retroflex \
                group (zh, ch, sh, r) with the sibilant group (z, c, s).
                """,
                items: [
                    WikiItem("zh vs z", "zhī 知(know) vs zī 资(funds) — curl tongue vs keep flat"),
                    WikiItem("ch vs c", "chī 吃(eat) vs cī 疵(flaw) — aspirated retroflex vs sibilant"),
                    WikiItem("sh vs s", "shū 书(book) vs sū 苏(revive) — retroflex vs dental"),
                    WikiItem("r", "Unique to Mandarin — retroflex, voiced, like English 'r' but curled more"),
                ]),
            WikiSection("Palatals (j, q, x)",
                """
                J, Q, and X only combine with i and ü finals (written as u after these). \
                They never appear with a, o, e, or u (the un-modified u).
                """,
                items: [
                    WikiItem("j + i/ü", "jī 鸡, jiā 家, jū 居, juǎn 卷"),
                    WikiItem("q + i/ü", "qī 七, qián 钱, qū 区, quē 缺"),
                    WikiItem("x + i/ü", "xī 西, xiǎo 小, xū 需, xué 学"),
                ]),
        ]
    ),

    WikiArticle(
        title: "Yùnmǔ", subtitle: "韵母 · Finals",
        icon: "speaker.wave.3", color: .teal,
        sections: [
            WikiSection("What Are Yùnmǔ?",
                """
                Yùnmǔ (韵母) are the finals — the vowel sounds (and any endings) that follow an initial \
                consonant. A syllable in Mandarin = Initial (optional) + Final + Tone. \
                There are 36 finals in Standard Mandarin, organized into four groups.
                """),
            WikiSection("Simple Finals (单韵母) — 6",
                "Single vowel sounds:",
                items: [
                    WikiItem("a", "open 'ah' sound — bā 八, mā 妈"),
                    WikiItem("o", "rounded 'oh' — bō 波, mó 摩"),
                    WikiItem("e", "unrounded, mid-back — hē 喝, gē 歌"),
                    WikiItem("i", "'ee' sound — nǐ 你, jī 鸡"),
                    WikiItem("u", "'oo' sound — shū 书, bù 不"),
                    WikiItem("ü", "rounded front — lü 旅, nü 女 (written as yu alone)"),
                ]),
            WikiSection("Compound Finals (复韵母) — 13",
                "Combinations of two or three vowels:",
                items: [
                    WikiItem("ai", "'eye' — māi 买, tài 太"),
                    WikiItem("ei", "'ay' — měi 美, bèi 被"),
                    WikiItem("ao", "'ow' (as in cow) — māo 猫, hǎo 好"),
                    WikiItem("ou", "'oh' — gǒu 狗, hòu 后"),
                    WikiItem("ia", "yah — jiā 家, xià 下"),
                    WikiItem("ie", "yeh — xiě 写, jiě 姐"),
                    WikiItem("ua", "wah — huā 花, guā 瓜"),
                    WikiItem("uo", "waw — guó 国, zuò 坐"),
                    WikiItem("üe", "yueh — xué 学, yuè 月"),
                    WikiItem("iao", "yow — xiǎo 小, tiào 跳"),
                    WikiItem("iou (iu)", "yo — liú 流, jiǔ 九"),
                    WikiItem("uai", "why — kuài 快, shuài 帅"),
                    WikiItem("uei (ui)", "way — guì 贵, duì 对"),
                ]),
            WikiSection("Nasal Finals (鼻韵母) — 16",
                "Finals ending in -n or -ng nasal consonants:",
                items: [
                    WikiItem("an", "bàn 半, nán 南"),
                    WikiItem("en", "hěn 很, rén 人"),
                    WikiItem("in", "xīn 新, mín 民"),
                    WikiItem("ün (un)", "jùn 俊, yùn 运"),
                    WikiItem("ang", "máng 忙, fāng 方"),
                    WikiItem("eng", "lěng 冷, fēng 风"),
                    WikiItem("ing", "míng 名, tīng 听"),
                    WikiItem("ong", "dōng 东, zhōng 中"),
                    WikiItem("ian", "qián 钱, tiān 天 (sounds like 'yen')"),
                    WikiItem("uan", "wán 完, guān 关"),
                    WikiItem("üan (uan)", "yuǎn 远, juǎn 卷"),
                    WikiItem("iang", "liǎng 两, xiǎng 想"),
                    WikiItem("uang", "zhuāng 装, guāng 光"),
                    WikiItem("iong", "yòng 用, qióng 穷"),
                    WikiItem("ueng", "wēng 翁 — rare"),
                    WikiItem("uen (un)", "wèn 问, lùn 论"),
                ]),
            WikiSection("Special Final",
                "",
                items: [
                    WikiItem("er", "自然 — 儿(ér child), 耳(ěr ear). Also used in 儿化 erhua: 这儿 zhèr"),
                ]),
            WikiSection("Tricky Finals to Remember",
                "",
                items: [
                    WikiItem("ian ≠ 'ee-an'", "Sounds like 'yen' — tiān 天, qián 钱"),
                    WikiItem("iu = iou", "Full form is iou — liú 流 (not 'lyoo')"),
                    WikiItem("ui = uei", "Full form is uei — guì 贵 (sounds like 'gway')"),
                    WikiItem("un = uen", "Full form is uen — wèn 问 (sounds like 'wen')"),
                    WikiItem("ü after j/q/x/y", "Written as u but still pronounced ü — jū 居, yù 玉"),
                ]),
        ]
    ),

    WikiArticle(
        title: "Strokes", subtitle: "笔画 · The Basic Strokes",
        icon: "pencil.tip", color: .brown,
        sections: [
            WikiSection("What Are Strokes?",
                """
                Every Chinese character is composed of strokes (笔画, bǐhuà). A stroke is a single \
                uninterrupted mark of the brush or pen. There are 8 basic stroke types, and all \
                characters — no matter how complex — are built from combinations of these.
                """),
            WikiSection("The 8 Basic Strokes",
                "Each stroke has a name, direction, and typical usage:",
                items: [
                    WikiItem("横 héng", "Horizontal — drawn left to right. Example: 一, 王, 土"),
                    WikiItem("竖 shù", "Vertical — drawn top to bottom. Example: 中, 十, 口"),
                    WikiItem("撇 piě", "Left-falling — sweeps from top-right to bottom-left. Example: 人, 八, 月"),
                    WikiItem("捺 nà", "Right-falling — sweeps from top-left to bottom-right, with a press at end. Example: 人, 大, 木"),
                    WikiItem("点 diǎn", "Dot — a short falling stroke, like a teardrop. Example: 心, 六, 主"),
                    WikiItem("折 zhé", "Turn/hook — changes direction mid-stroke. Example: 口, 山, 女"),
                    WikiItem("钩 gōu", "Hook — a sharp flick at the end of another stroke. Example: 小, 水, 我"),
                    WikiItem("提 tí", "Rising — a short stroke going up-right. Example: 地, 城, 打"),
                ]),
            WikiSection("Stroke Variants",
                "Many strokes appear in combined forms. Common combinations:",
                items: [
                    WikiItem("横折 héngzhé", "Horizontal then turns down — 口, 日, 目"),
                    WikiItem("竖折 shùzhé", "Vertical then turns right — 山, 区, 女"),
                    WikiItem("竖钩 shùgōu", "Vertical with hook at bottom — 小, 水, 忙"),
                    WikiItem("横钩 hénggōu", "Horizontal with hook — 字, 买, 了"),
                    WikiItem("撇折 piězhé", "Left-falling then turns — 么, 去, 公"),
                    WikiItem("横撇 héngpiě", "Horizontal then left-falling — 又, 发, 友"),
                    WikiItem("竖弯钩 shùwāngōu", "Vertical, curves right, hook up — 儿, 元, 先"),
                ]),
            WikiSection("Stroke Count by Character",
                "The number of strokes gives a rough sense of character complexity:",
                items: [
                    WikiItem("1 stroke", "一 (one), 乙 (second heavenly stem)"),
                    WikiItem("2 strokes", "人 (person), 八 (eight), 了 (particle)"),
                    WikiItem("3 strokes", "大 (big), 山 (mountain), 口 (mouth)"),
                    WikiItem("4 strokes", "中 (middle), 手 (hand), 火 (fire)"),
                    WikiItem("6 strokes", "我 (I/me), 好 (good), 字 (character)"),
                    WikiItem("9 strokes", "美 (beautiful), 说 (speak), 很 (very)"),
                    WikiItem("16+ strokes", "龙→龍 (dragon), 凤→鳳 (phoenix)"),
                ]),
            WikiSection("Why Stroke Order Matters",
                """
                Correct stroke order is not arbitrary — it produces natural rhythm, \
                improves legibility at speed, and is essential for handwriting recognition \
                (both by humans and by AI). Following the 8 rules consistently means any \
                character can be written correctly even if you have never seen it before.
                """),
        ]
    ),

    WikiArticle(
        title: "History of Writing", subtitle: "历史 · Evolution of the Script",
        icon: "scroll", color: .indigo,
        sections: [
            WikiSection("From Bones to Brushstrokes",
                """
                Chinese writing has evolved continuously for over three thousand years — \
                one of the longest unbroken writing traditions in human history. Each era \
                produced a new script style shaped by the tools, materials, and purposes \
                of its time. Despite the changes, a reader of modern Chinese can still \
                recognize the logic behind the earliest oracle bone graphs.
                """),
            WikiSection("The Five Major Scripts",
                "Each script succeeded the last while sometimes overlapping in use:",
                items: [
                    WikiItem("甲骨文 Oracle Bone Script (~1200 BCE)",
                        "Divination inscriptions carved on turtle shells and ox scapulae during the Shang dynasty. Pictographic and angular, with great variation between scribes. ~4,000 distinct graphs identified."),
                    WikiItem("金文 Bronze Inscriptions (~1100–221 BCE)",
                        "Cast into bronze ritual vessels during the Zhou dynasty to record dedications, treaties, and royal commands. Rounder and more regular than oracle bone script. Some inscriptions run to hundreds of characters."),
                    WikiItem("篆书 Seal Script (~221 BCE)",
                        "Standardized by the Qin dynasty under Prime Minister Li Si after China's unification. Small seal script (小篆) became the first nationwide standard. Still used today on official seals and in calligraphy art."),
                    WikiItem("隶书 Clerical Script (~206 BCE–220 CE)",
                        "Developed by Han dynasty scribes for speed on bamboo and silk. Flattened the rounded curves of seal script into horizontal strokes with characteristic wave-and-press endings (蚕头燕尾). The direct ancestor of modern script."),
                    WikiItem("楷书 Standard Script (~3rd century CE–present)",
                        "Regularized from clerical script during the Wei-Jin period. Clear, upright strokes with no cursive blending. Became the standard for printing and education, and remains the model script taught to children today."),
                ]),
            WikiSection("Scripts Still in Use",
                "",
                items: [
                    WikiItem("行书 Running Script", "Semi-cursive — strokes connected for speed but still legible. The everyday handwriting of educated Chinese writers."),
                    WikiItem("草书 Cursive Script", "Highly abbreviated — strokes merged and looped. Beautiful but difficult to read without training."),
                    WikiItem("篆书 Seal Script", "Revived in the Ming and Qing dynasties as an art form. Used on personal name seals (印章) to this day."),
                ]),
            WikiSection("Why It Matters for Learners",
                """
                Understanding the history of Chinese script explains why characters look the way \
                they do. A character like 馬 (horse) is recognizable as a stylized animal — \
                its oracle bone form clearly depicted four legs and a mane. Each simplification \
                step preserved meaning while gaining speed. Knowing this makes radicals and \
                component logic far easier to remember.
                """),
        ]
    ),

    WikiArticle(
        title: "Four Treasures", subtitle: "文房四宝 · Treasures of the Study",
        icon: "paintbrush", color: .mint,
        sections: [
            WikiSection("What Are the Four Treasures?",
                """
                文房四宝 (wénfáng sìbǎo) — the Four Treasures of the Study — are the four \
                essential tools of Chinese calligraphy and scholarly writing: brush, ink stick, \
                inkstone, and paper. Together they have defined the practice of writing and \
                painting in China for over two thousand years. Producing fine specimens of \
                each became an art in itself, and gifting a scholar a set of treasures was \
                a mark of deep respect.
                """),
            WikiSection("毛笔 The Brush",
                """
                The Chinese brush (毛笔, máobǐ) consists of animal hairs — rabbit, weasel, \
                goat, or wolf — bound inside a bamboo or wood handle. The tip comes to a fine \
                point and holds a large reservoir of ink, allowing strokes that vary from \
                hair-thin to bold in a single movement. Brushes are graded by hair type \
                (hard, soft, or mixed) and tip length. A well-maintained brush can last years. \
                The brush replaced the bamboo stylus by the Han dynasty and has remained \
                the primary calligraphy tool ever since.
                """),
            WikiSection("墨 The Ink Stick",
                """
                Ink sticks (墨, mò) are made from compressed soot — pine wood carbon or \
                oil lamp soot — bound with animal-hide glue and pressed into decorated molds. \
                The calligrapher grinds the stick on an inkstone with a small amount of water \
                to produce fresh ink of the desired concentration. Pre-ground bottled ink is \
                common today, but traditionalists argue it lacks the depth of freshly ground ink. \
                Hui ink (徽墨, Huīmò) — from Anhui province — is considered the finest, \
                prized for its deep black tone and subtle gloss.
                """),
            WikiSection("砚台 The Inkstone",
                """
                The inkstone (砚台, yàntái) is a carved stone slab with a shallow well to \
                hold water and a grinding surface for the ink stick. A good inkstone grinds \
                finely without wearing the ink stick too quickly and retains ink without \
                drying out. The four most celebrated types are the Duan inkstone (端砚) from \
                Guangdong, the She inkstone (歙砚) from Anhui, the Tao inkstone (洮砚) from \
                Gansu, and the Chengni inkstone (澄泥砚) from Shanxi. Antique inkstones by \
                famous carvers can command prices in the millions at auction.
                """),
            WikiSection("纸 Paper",
                """
                Paper was invented in China during the Han dynasty (around 105 CE, attributed \
                to Cai Lun). For calligraphy, Xuan paper (宣纸, Xuānzhǐ) — made in Jing \
                County, Anhui — is the gold standard. It is produced from the bark of the \
                wingceltis tree and rice straw, resulting in a sheet that is simultaneously \
                absorbent and durable. Xuan paper spreads ink in a characteristic bloom \
                (渗化) that is impossible to replicate with Western papers. It can survive \
                for centuries without yellowing and is used for both calligraphy and \
                traditional ink painting (水墨画).
                """),
            WikiSection("Significance Today",
                "",
                items: [
                    WikiItem("Calligraphy education", "School children in China and Taiwan still learn brush calligraphy as part of the curriculum"),
                    WikiItem("Cultural identity", "The four treasures appear in poetry, painting, and literature as symbols of scholarly virtue"),
                    WikiItem("Living craft", "Master craftsmen in Anhui, Guangdong, and Shanxi continue making all four using traditional methods"),
                    WikiItem("Collector's market", "Antique brushes, ink sticks, and inkstones are actively traded — a Song-dynasty inkstone is a serious investment"),
                ]),
        ]
    ),

    WikiArticle(
        title: "Famous Calligraphers", subtitle: "书法家 · Masters of the Brush",
        icon: "signature", color: .cyan,
        sections: [
            WikiSection("The Art of Calligraphy",
                """
                Chinese calligraphy (书法, shūfǎ) is considered one of the highest art forms \
                in East Asian culture — on par with painting and poetry. A calligrapher is \
                judged not only on visual beauty but on the energy (气韵, qìyùn), rhythm, \
                and character expressed through the brushwork. The greatest masters are \
                studied and copied by students to this day, centuries after their deaths.
                """),
            WikiSection("王羲之 Wang Xizhi (303–361 CE)",
                """
                Wang Xizhi (王羲之) is revered as the Sage of Calligraphy (书圣, shūshèng) — \
                the single most influential figure in the entire tradition. A Jin dynasty \
                official and scholar, he refined running script (行书) and standard script \
                to a level of elegance never matched before or since. His masterpiece, the \
                Preface to the Orchid Pavilion Poems (兰亭序, Lántíng Xù, 353 CE), written \
                at a spring gathering of poets, is considered the greatest running script work \
                in history. Wang reportedly composed it while slightly tipsy on rice wine and \
                could never reproduce its spontaneity when he tried again sober. The original \
                is believed to have been buried with Emperor Taizong of Tang, who was obsessed \
                with it — only rubbings and copies survive.
                """),
            WikiSection("颜真卿 Yan Zhenqing (709–785 CE)",
                """
                Yan Zhenqing (颜真卿) was a Tang dynasty statesman and calligrapher whose \
                standard script style (颜体, Yán tǐ) is one of the four canonical models \
                still studied today. Where Wang Xizhi's style is fluid and aristocratic, \
                Yan's strokes are thick, powerful, and monumental — reflecting the man himself, \
                who was known for his unyielding integrity. He died at age 76 refusing to \
                submit to a rebel general. His Yan Family Temple Stele (颜氏家庙碑) and \
                Duobao Pagoda Stele (多宝塔碑) remain standard copybook texts for beginners. \
                His cursive work, the Manuscript on a Nephew's Death (祭侄文稿), is called \
                "the second greatest calligraphy under heaven."
                """),
            WikiSection("柳公权 Liu Gongquan (778–865 CE)",
                """
                Liu Gongquan (柳公权) was another Tang dynasty master whose standard script \
                style (柳体, Liǔ tǐ) is the fourth of the canonical models. His strokes are \
                slender, crisp, and architecturally precise — sharply contrasting with \
                Yan Zhenqing's heavy boldness. A famous saying attributed to Emperor Muzong \
                of Tang captures his philosophy: "Your brushwork is excellent when your heart \
                is upright" (心正则笔正). Liu served eight emperors and was celebrated as \
                much for his moral character as for his art. His Diamond Sutra stele and \
                Mysterious Pagoda Stele (玄秘塔碑) are among the most copied works in \
                calligraphy history.
                """),
            WikiSection("欧阳询 Ouyang Xun (557–641 CE)",
                """
                Ouyang Xun (欧阳询) was an early Tang dynasty calligrapher who codified \
                standard script into a rigorous, geometric system (欧体, Ōu tǐ) that \
                became the foundation for the other three canonical styles. His characters \
                are tightly structured, upright, and precise — almost architectural in \
                their regularity. He compiled the earliest known rhyme dictionary and wrote \
                the definitive essay on the thirty-six rules of calligraphy composition. \
                His Jiucheng Palace Eulogy (九成宫醴泉铭, 632 CE) is the most studied \
                standard script stele in existence and the first copybook recommended \
                to nearly every beginning calligraphy student in China.
                """),
            WikiSection("The Four Canonical Styles",
                "Together these four masters define the standard script tradition:",
                items: [
                    WikiItem("欧体 Ōu tǐ (Ouyang Xun)", "Geometric, upright, architecturally precise — the classic beginner's model"),
                    WikiItem("颜体 Yán tǐ (Yan Zhenqing)", "Bold, powerful, monumental — conveys moral gravity"),
                    WikiItem("柳体 Liǔ tǐ (Liu Gongquan)", "Slender, crisp, sharply structured — elegant restraint"),
                    WikiItem("赵体 Zhào tǐ (Zhao Mengfu)", "Smooth, graceful, slightly cursive — refined and aristocratic (Yuan dynasty)"),
                ]),
        ]
    ),

    WikiArticle(
        title: "Character Types", subtitle: "字类 · The Six Categories",
        icon: "list.bullet.indent", color: .pink,
        sections: [
            WikiSection("六书 — The Six Writings",
                """
                Classical Chinese linguistics classified all characters into six categories \
                (六书, liùshū), first systematized by the Han dynasty scholar Xu Shen in his \
                dictionary Shuowen Jiezi (说文解字, ~100 CE). The six categories describe \
                how characters were originally created — not how they are used today. \
                Understanding them illuminates why characters look the way they do and \
                helps learners recognize patterns across thousands of characters.
                """),
            WikiSection("1. 象形 Pictographic",
                """
                Pictographic characters (象形, xiàngxíng) evolved from drawings of physical \
                objects. The earliest oracle bone forms are recognizable as stylized pictures \
                that were gradually straightened and regularized into modern strokes. \
                These are the most intuitive category but represent only a small fraction \
                of the total character set.
                """,
                items: [
                    WikiItem("日 rì (sun)", "Oracle bone form: a circle with a dot in the center → simplified to a rectangle with a crossbar"),
                    WikiItem("月 yuè (moon)", "Oracle bone form: a crescent → modern form retains the curve"),
                    WikiItem("山 shān (mountain)", "Three peaks drawn in profile — still visually clear today"),
                    WikiItem("水 shuǐ (water)", "Wavy lines representing flowing water → became 氵as a radical"),
                    WikiItem("木 mù (tree)", "A trunk with branches above and roots below"),
                    WikiItem("鸟 niǎo (bird)", "Stylized bird with beak, wing, and tail"),
                ]),
            WikiSection("2. 指事 Indicative",
                """
                Indicative characters (指事, zhǐshì) represent abstract concepts using \
                symbolic marks — often by adding a mark to an existing pictograph to \
                indicate a location or abstract idea. There are very few pure indicatives \
                in the language.
                """,
                items: [
                    WikiItem("上 shàng (above)", "A mark above the base line — contrast with 下 (below)"),
                    WikiItem("下 xià (below)", "A mark below the base line"),
                    WikiItem("本 běn (root/origin)", "木 (tree) with a mark at the base indicating the root"),
                    WikiItem("末 mò (tip/end)", "木 (tree) with a mark at the top indicating the tip"),
                    WikiItem("一 二 三", "Abstract numerical concepts represented by horizontal strokes"),
                ]),
            WikiSection("3. 会意 Ideographic (Compound)",
                """
                Compound ideographic characters (会意, huìyì) combine two or more \
                existing characters, merging their meanings to create a new concept. \
                The logic is often poetic but not always transparent in modern simplified form.
                """,
                items: [
                    WikiItem("明 míng (bright)", "日 (sun) + 月 (moon) = brilliance from two light sources"),
                    WikiItem("休 xiū (rest)", "亻(person) + 木 (tree) = a person leaning against a tree"),
                    WikiItem("森 sēn (forest)", "Three 木 (tree) = many trees together"),
                    WikiItem("好 hǎo (good)", "女 (woman) + 子 (child) — traditional interpretation: a woman with a child"),
                    WikiItem("鑫 xīn (prosperous)", "Three 金 (gold) = abundant wealth — common in business names"),
                    WikiItem("众 zhòng (crowd)", "Three 人 (person) = many people together"),
                ]),
            WikiSection("4. 形声 Phono-Semantic (Compound)",
                """
                Phono-semantic characters (形声, xíngshēng) are by far the largest category — \
                comprising approximately 90% of all Chinese characters. Each character has \
                two components: a semantic radical (形旁) that hints at the meaning category, \
                and a phonetic component (声旁) that originally indicated the pronunciation. \
                The phonetic match is often imperfect in modern Mandarin due to sound shifts \
                over millennia, but the pattern still provides useful clues.
                """,
                items: [
                    WikiItem("河 hé (river)", "氵(water radical) + 可 kě (phonetic) → a body of water, sounds roughly like 可"),
                    WikiItem("妈 mā (mother)", "女 (woman radical) + 马 mǎ (phonetic) → female, sounds like 马"),
                    WikiItem("铜 tóng (copper)", "钅(metal radical) + 同 tóng (phonetic) → a metal, same sound as 同"),
                    WikiItem("清 qīng (clear)", "氵(water radical) + 青 qīng (phonetic) → clear water, same sound as 青"),
                    WikiItem("语 yǔ (language)", "讠(speech radical) + 吾 wú (phonetic) → speech-related, approximate sound"),
                    WikiItem("~90% of characters", "Almost every character you learn at HSK 3 and above follows this pattern"),
                ]),
            WikiSection("5. 假借 Loan Characters",
                """
                Loan characters (假借, jiǎjiè) were borrowed for their sound alone, \
                with the original meaning abandoned. This happened when a concept \
                needed a written form but no suitable character existed — scribes \
                borrowed an existing character that sounded similar, regardless of \
                its original meaning.
                """,
                items: [
                    WikiItem("来 lái (come)", "Originally pictured a wheat plant; borrowed for the verb 'to come' due to sound similarity"),
                    WikiItem("我 wǒ (I/me)", "Originally depicted a type of weapon; borrowed as the first-person pronoun"),
                    WikiItem("北 běi (north)", "Originally showed two people back to back; borrowed for the direction 'north'"),
                    WikiItem("Modern usage", "Many classical loan characters have since received dedicated new characters for their original meanings"),
                ]),
            WikiSection("6. 转注 Derivative Characters",
                """
                Derivative characters (转注, zhuǎnzhù) are the most debated category — \
                scholars disagree on the exact definition. The traditional interpretation \
                is that two characters with the same radical and related meanings could \
                be used interchangeably or to gloss each other. The example given in \
                Shuowen Jiezi is 考 (to examine) and 老 (old) — both relate to age \
                and were once used to define each other. This category has limited \
                practical relevance for modern learners.
                """,
                items: [
                    WikiItem("考 kǎo / 老 lǎo", "The classic example — related meanings, share the 老 component, historically cross-glossed"),
                    WikiItem("Scholarly debate", "Some linguists argue 转注 describes semantic extension rather than a character-creation method"),
                    WikiItem("Practical note", "Focus on the first four categories — they explain the vast majority of characters you will encounter"),
                ]),
            WikiSection("Quick Reference",
                "How the six categories break down in practice:",
                items: [
                    WikiItem("象形 Pictographic", "~4% of characters — intuitive, visually motivated"),
                    WikiItem("指事 Indicative", "~1% — abstract marks added to pictographs"),
                    WikiItem("会意 Ideographic", "~13% — meaning combined from two components"),
                    WikiItem("形声 Phono-semantic", "~82–90% — one semantic + one phonetic component"),
                    WikiItem("假借 Loan", "Sound-borrowed — historical, not a productive category today"),
                    WikiItem("转注 Derivative", "Disputed — not practically relevant for learners"),
                ]),
        ]
    ),

    WikiArticle(
        title: "Tang Poetry", subtitle: "唐诗 · The Golden Age of Chinese Verse",
        icon: "text.quote", color: .indigo,
        sections: [
            WikiSection("What is Tang Poetry?",
                """
                The Tang dynasty (618–907 CE) produced the greatest flowering of poetry in \
                Chinese history — and arguably in world literature. In fewer than three \
                centuries, approximately 50,000 poems by around 2,300 named poets were \
                preserved, collected in the imperially commissioned anthology 全唐诗 \
                (Quán Táng Shī). Poetry was not merely art; it was the language of the \
                educated class. Imperial examinations tested verse composition, and \
                officials, monks, merchants, and courtesans alike wrote and exchanged \
                poems as a matter of daily life. The forms, images, and phrases of Tang \
                poetry continue to echo through modern Chinese speech, idiom, and literature.
                """),
            WikiSection("The Four Masters",
                "Four poets define the Tang poetic tradition:",
                items: [
                    WikiItem("李白 Lǐ Bái — The Poet Immortal (诗仙)",
                        "Li Bai (701–762 CE) wrote with ecstatic energy, sweeping imagery, and romantic freedom. His verse celebrates wine, moonlight, friendship, and the open road. Famous line — 举头望明月，低头思故乡 (I lift my head to gaze at the bright moon; I bow my head and think of home).",
                        speak: "举头望明月，低头思故乡"),
                    WikiItem("杜甫 Dù Fǔ — The Poet Sage (诗圣)",
                        "Du Fu (712–770 CE) is regarded as the moral conscience of Chinese poetry. His verse chronicles the suffering of the An Lushan Rebellion with unflinching compassion. Famous line — 烽火连三月，家书抵万金 (Beacon fires burn for three months; a letter from home is worth ten thousand gold).",
                        speak: "烽火连三月，家书抵万金"),
                    WikiItem("王维 Wáng Wéi — The Poet Buddha (诗佛)",
                        "Wang Wei (699–761 CE) was a Buddhist practitioner whose nature poetry achieves a quiet, meditative stillness found nowhere else in the tradition. He was also a painter, and his verse is often described as paintings made of words. Famous line — 行到水穷处，坐看云起时 (Walking until the water ends; sitting to watch clouds rise).",
                        speak: "行到水穷处，坐看云起时"),
                    WikiItem("白居易 Bái Jūyì — The People's Poet",
                        "Bai Juyi (772–846 CE) deliberately wrote in clear, accessible language — legend says he revised each poem until an illiterate old woman could understand it. His ballads (长恨歌 Song of Everlasting Regret, 琵琶行 Ballad of the Pipa) were memorized across China and copied as far as Japan and Korea. Famous line — 同是天涯沦落人，相逢何必曾相识 (Both of us adrift at the edge of the world — why need we have met before to feel such kinship).",
                        speak: "同是天涯沦落人，相逢何必曾相识"),
                ]),
            WikiSection("Poetic Forms",
                "Tang poetry developed three principal forms:",
                items: [
                    WikiItem("绝句 Juéjù — Quatrain (4 lines)",
                        "The most compact form: four lines of either five characters (五言绝句) or seven characters (七言绝句). Lines 2 and 4 must rhyme; tonal contrast governs the pattern of level (平) and oblique (仄) tones across each line. Most of the famous poems learned by Chinese schoolchildren are 绝句."),
                    WikiItem("律诗 Lǜshī — Regulated Verse (8 lines)",
                        "Eight lines of five or seven characters each, with strict tonal rules, mandatory rhyme on even lines, and required parallelism in couplets 2–3 and 4–5. The two middle couplets must pair grammatical categories exactly: noun against noun, verb against verb, number against number. Composing a flawless 律诗 was the ultimate test of a Tang scholar's skill."),
                    WikiItem("词 Cí — Song Lyric",
                        "Lyrics written to pre-existing musical tunes, with irregular line lengths dictated by the tune pattern (词牌). Though 词 flourished mainly in the Song dynasty, its roots lie in the late Tang. Unlike 绝句 and 律诗, line lengths vary throughout the poem, giving 词 a flowing, song-like quality."),
                ]),
            WikiSection("Five Famous Poems",
                "Five iconic poems every learner encounters:",
                items: [
                    WikiItem("静夜思 Jìng Yè Sī — Quiet Night Thoughts (李白)",
                        "床前明月光，疑是地上霜。举头望明月，低头思故乡。\n(Chuáng qián míng yuè guāng, yí shì dì shàng shuāng. Jǔ tóu wàng míng yuè, dī tóu sī gùxiāng.)\nMoonlight before my bed — could it be frost on the ground? I lift my head to gaze at the bright moon; I bow my head and think of home.\nNote: One of the most memorized poems in the Chinese language. A perfect 五言绝句 — 20 characters that capture homesickness with perfect simplicity.",
                        speak: "床前明月光，疑是地上霜。举头望明月，低头思故乡。"),
                    WikiItem("春晓 Chūn Xiǎo — Spring Dawn (孟浩然)",
                        "春眠不觉晓，处处闻啼鸟。夜来风雨声，花落知多少。\n(Chūn mián bù jué xiǎo, chùchù wén tí niǎo. Yè lái fēngyǔ shēng, huā luò zhī duō shǎo.)\nSleeping through spring, unaware of dawn — birds call from every direction. Last night: the sound of wind and rain. How many blossoms have fallen?\nNote: Another 五言绝句. Captures the bittersweet feeling of waking in spring — beauty and loss in the same breath.",
                        speak: "春眠不觉晓，处处闻啼鸟。夜来风雨声，花落知多少。"),
                    WikiItem("登鹳雀楼 Dēng Guàn Què Lóu — Ascending Stork Tower (王之涣)",
                        "白日依山尽，黄河入海流。欲穷千里目，更上一层楼。\n(Bái rì yī shān jìn, Huáng Hé rù hǎi liú. Yù qióng qiān lǐ mù, gèng shàng yī céng lóu.)\nThe white sun sets behind the mountains; the Yellow River flows into the sea. To see a thousand li further — climb one more storey.\nNote: The final couplet became a proverb for ambition and self-improvement, quoted to this day in motivational contexts.",
                        speak: "白日依山尽，黄河入海流。欲穷千里目，更上一层楼。"),
                    WikiItem("相思 Xiāng Sī — Longing (王维)",
                        "红豆生南国，春来发几枝。愿君多采撷，此物最相思。\n(Hóngdòu shēng nán guó, chūn lái fā jǐ zhī. Yuàn jūn duō cǎixié, cǐ wù zuì xiāngsī.)\nRed beans grow in the southern lands; in spring, how many new branches sprout? I hope you gather handfuls — these berries carry the most longing.\nNote: Red beans (相思豆) became the symbol of romantic longing across Chinese culture. The word 相思 still means yearning or lovesickness today.",
                        speak: "红豆生南国，春来发几枝。愿君多采撷，此物最相思。"),
                    WikiItem("江雪 Jiāng Xuě — River Snow (柳宗元)",
                        "千山鸟飞绝，万径人踪灭。孤舟蓑笠翁，独钓寒江雪。\n(Qiān shān niǎo fēi jué, wàn jìng rén zōng miè. Gū zhōu suō lì wēng, dú diào hán jiāng xuě.)\nA thousand mountains — no bird in flight. Ten thousand paths — no human trace. A lone boat: an old man in straw cape and hat, fishing alone in the cold river snow.\nNote: Written in exile, this poem distills solitude into 20 characters of absolute silence. Each line builds the emptiness — then the final image lands with striking force.",
                        speak: "千山鸟飞绝，万径人踪灭。孤舟蓑笠翁，独钓寒江雪。"),
                ]),
            WikiSection("Learning Tips",
                """
                Tang poetry is one of the most effective — and most overlooked — tools for \
                Chinese language learning. Here is why it works and how to use it.
                """,
                items: [
                    WikiItem("Rhythm aids memorization",
                        "The strict tonal patterns of 绝句 and 律诗 create a musical cadence that makes lines stick in memory. Reciting poetry aloud trains the ear to hear tonal contrast in ways that vocabulary drilling cannot replicate."),
                    WikiItem("4-character patterns appear in modern Chinese",
                        "Countless 成语 (chéngyǔ, four-character idioms) are either direct quotations from Tang poems or paraphrases of their imagery. Knowing 举头望明月 makes 望月思乡 and dozens of related idioms instantly comprehensible."),
                    WikiItem("Vocabulary density",
                        "Because Tang poems are short and every character carries weight, they expose you to high-frequency classical vocabulary — 月 (moon), 山 (mountain), 江 (river), 归 (return) — in contexts you will never forget. A single 20-character poem can anchor ten new words."),
                    WikiItem("Start with 五言绝句",
                        "Five-character quatrains (五言绝句) are the gentlest entry point: short, dense with imagery, and composed of mostly common characters. 静夜思, 春晓, and 江雪 are ideal first poems. Master these three before moving to 七言 forms."),
                    WikiItem("Use TTS to hear the tones",
                        "Tap the speaker icon on any poem item to hear it read aloud. Listen for the tonal contrast between lines — this is the music of the form. Mimic the rhythm, not just the individual syllables."),
                ]),
        ]
    ),
]

// MARK: - Wiki tab root

struct WikiView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Page header
                VStack(alignment: .leading, spacing: 4) {
                    Text(L.wikiTitle)
                        .font(Font.custom("Georgia", size: 38))
                        .foregroundColor(CJColors.inkDynamic)
                    Text(L.wikiSubtitle)
                        .font(Font.custom("Georgia", size: 14).italic())
                        .foregroundColor(CJColors.inkMuteDynamic)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 12)
                .background(CJColors.paperDynamic)

                HairlineRule()

                // Article list — dictionary style with hairline dividers
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(wikiArticles) { article in
                            NavigationLink(destination: WikiArticleView(article: article)) {
                                WikiRowView(article: article)
                            }
                            .buttonStyle(PlainButtonStyle())

                            HairlineRule()
                                .padding(.leading, 16)
                        }
                    }
                    .background(CJColors.paperDynamic)
                }
                .background(CJColors.paperDynamic)
            }
            .background(CJColors.paperDynamic)
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
    }
}

struct WikiRowView: View {
    let article: WikiArticle

    var body: some View {
        HStack(spacing: 14) {
            // Icon — paperDeep rounded square, inkMid symbol
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(CJColors.paperDeepDynamic)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )
                Image(systemName: article.icon)
                    .font(.system(size: 16, weight: .light))
                    .foregroundColor(CJColors.inkMidDynamic)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 3) {
                Text(article.title)
                    .font(Font.custom("Georgia", size: 17))
                    .foregroundColor(CJColors.inkDynamic)
                Text(article.subtitle)
                    .font(Font.custom("Georgia", size: 13).italic())
                    .foregroundColor(CJColors.inkMidDynamic)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(CJColors.inkFaintDynamic)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(CJColors.paperDynamic)
    }
}

// MARK: - Article detail

struct WikiArticleView: View {
    let article: WikiArticle

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header — large Georgia title
                VStack(alignment: .leading, spacing: 6) {
                    Text(article.title)
                        .font(Font.custom("Georgia", size: 38))
                        .foregroundColor(CJColors.inkDynamic)
                    Text(article.subtitle)
                        .font(Font.custom("Georgia", size: 15).italic())
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                .padding(.top, 8)

                HairlineRule()

                if article.title == "Strokes" {
                    StrokeGalleryView()
                }

                ForEach(article.sections) { section in
                    WikiSectionView(section: section, accentColor: article.color)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(CJColors.paperDynamic)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

// MARK: - Stroke gallery

private struct StrokeShape {
    let name: String        // romanized name
    let chinese: String     // character name
    let direction: String   // human-readable direction description
    let draw: (CGSize) -> Path
    // Returns the endpoint of the path for arrow placement
    let endpoint: (CGSize) -> CGPoint
}

private let strokeShapes: [StrokeShape] = [

    StrokeShape(
        name: "Héng", chinese: "横",
        direction: "left → right (horizontal)",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.12, y: s.height * 0.5))
            p.addLine(to: CGPoint(x: s.width * 0.88, y: s.height * 0.5))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.88, y: s.height * 0.5) }
    ),

    StrokeShape(
        name: "Shù", chinese: "竖",
        direction: "top → bottom (vertical)",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.5, y: s.height * 0.08))
            p.addLine(to: CGPoint(x: s.width * 0.5, y: s.height * 0.92))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.5, y: s.height * 0.92) }
    ),

    StrokeShape(
        name: "Piě", chinese: "撇",
        direction: "top-right → bottom-left",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.68, y: s.height * 0.1))
            p.addQuadCurve(
                to: CGPoint(x: s.width * 0.1, y: s.height * 0.9),
                control: CGPoint(x: s.width * 0.35, y: s.height * 0.45)
            )
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.1, y: s.height * 0.9) }
    ),

    StrokeShape(
        name: "Nà", chinese: "捺",
        direction: "top-left → bottom-right, press at end",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.18, y: s.height * 0.1))
            p.addCurve(
                to: CGPoint(x: s.width * 0.9, y: s.height * 0.78),
                control1: CGPoint(x: s.width * 0.38, y: s.height * 0.28),
                control2: CGPoint(x: s.width * 0.72, y: s.height * 0.58)
            )
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.9, y: s.height * 0.78) }
    ),

    StrokeShape(
        name: "Diǎn", chinese: "点",
        direction: "top → bottom-right, short press",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.35, y: s.height * 0.2))
            p.addCurve(
                to: CGPoint(x: s.width * 0.65, y: s.height * 0.75),
                control1: CGPoint(x: s.width * 0.65, y: s.height * 0.22),
                control2: CGPoint(x: s.width * 0.72, y: s.height * 0.55)
            )
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.65, y: s.height * 0.75) }
    ),

    StrokeShape(
        name: "Tí", chinese: "提",
        direction: "bottom-left → top-right (rising)",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.12, y: s.height * 0.78))
            p.addLine(to: CGPoint(x: s.width * 0.88, y: s.height * 0.22))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.88, y: s.height * 0.22) }
    ),

    StrokeShape(
        name: "Héngzhé", chinese: "横折",
        direction: "left → right, then turns down",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.12, y: s.height * 0.28))
            p.addLine(to: CGPoint(x: s.width * 0.82, y: s.height * 0.28))
            p.addLine(to: CGPoint(x: s.width * 0.82, y: s.height * 0.88))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.82, y: s.height * 0.88) }
    ),

    StrokeShape(
        name: "Shùzhé", chinese: "竖折",
        direction: "top → down, then turns right",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.32, y: s.height * 0.12))
            p.addLine(to: CGPoint(x: s.width * 0.32, y: s.height * 0.78))
            p.addLine(to: CGPoint(x: s.width * 0.88, y: s.height * 0.78))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.88, y: s.height * 0.78) }
    ),

    StrokeShape(
        name: "Shùgōu", chinese: "竖钩",
        direction: "top → down, flick left at bottom",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.5, y: s.height * 0.08))
            p.addLine(to: CGPoint(x: s.width * 0.5, y: s.height * 0.82))
            p.addLine(to: CGPoint(x: s.width * 0.22, y: s.height * 0.62))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.22, y: s.height * 0.62) }
    ),

    StrokeShape(
        name: "Wāngōu", chinese: "弯钩",
        direction: "top → curves right → flick up",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.38, y: s.height * 0.08))
            p.addCurve(
                to: CGPoint(x: s.width * 0.72, y: s.height * 0.88),
                control1: CGPoint(x: s.width * 0.38, y: s.height * 0.55),
                control2: CGPoint(x: s.width * 0.82, y: s.height * 0.72)
            )
            p.addLine(to: CGPoint(x: s.width * 0.5, y: s.height * 0.72))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.5, y: s.height * 0.72) }
    ),

    StrokeShape(
        name: "Shùwāngōu", chinese: "竖弯钩",
        direction: "top → down, curves right, flick up",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.32, y: s.height * 0.08))
            p.addLine(to: CGPoint(x: s.width * 0.32, y: s.height * 0.72))
            p.addCurve(
                to: CGPoint(x: s.width * 0.85, y: s.height * 0.88),
                control1: CGPoint(x: s.width * 0.32, y: s.height * 0.9),
                control2: CGPoint(x: s.width * 0.58, y: s.height * 0.92)
            )
            p.addLine(to: CGPoint(x: s.width * 0.85, y: s.height * 0.62))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.85, y: s.height * 0.62) }
    ),

    StrokeShape(
        name: "Héngōu", chinese: "横钩",
        direction: "left → right, flick down-left at end",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.12, y: s.height * 0.42))
            p.addLine(to: CGPoint(x: s.width * 0.82, y: s.height * 0.42))
            p.addLine(to: CGPoint(x: s.width * 0.62, y: s.height * 0.65))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.62, y: s.height * 0.65) }
    ),

    StrokeShape(
        name: "Piězhé", chinese: "撇折",
        direction: "top-right → down-left, turns right",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.62, y: s.height * 0.12))
            p.addLine(to: CGPoint(x: s.width * 0.28, y: s.height * 0.62))
            p.addLine(to: CGPoint(x: s.width * 0.82, y: s.height * 0.88))
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.82, y: s.height * 0.88) }
    ),

    StrokeShape(
        name: "Héngpiě", chinese: "横撇",
        direction: "left → right, then sweeps down-left",
        draw: { s in
            var p = Path()
            p.move(to: CGPoint(x: s.width * 0.15, y: s.height * 0.35))
            p.addLine(to: CGPoint(x: s.width * 0.75, y: s.height * 0.35))
            p.addQuadCurve(
                to: CGPoint(x: s.width * 0.18, y: s.height * 0.88),
                control: CGPoint(x: s.width * 0.55, y: s.height * 0.58)
            )
            return p
        },
        endpoint: { s in CGPoint(x: s.width * 0.18, y: s.height * 0.88) }
    ),
]

struct StrokeGalleryView: View {
    let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CJSectionHeader(label: "Stroke Shapes & Directions", marker: "§")

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(strokeShapes, id: \.name) { stroke in
                    StrokeCell(stroke: stroke)
                }
            }

            HairlineRule().padding(.top, 4)
        }
    }
}

private struct StrokeCell: View {
    let stroke: StrokeShape

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(CJColors.paperDeepDynamic)

                GeometryReader { geo in
                    // Stroke path
                    stroke.draw(geo.size)
                        .stroke(CJColors.inkDynamic, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))

                    // Start dot (moss)
                    Circle()
                        .fill(CJColors.mossDynamic)
                        .frame(width: 8, height: 8)
                        .position(startPoint(geo.size))

                    // End arrowhead (vermillion)
                    ArrowHead(angle: arrowAngle(geo.size))
                        .fill(CJColors.vermillionDynamic)
                        .frame(width: 10, height: 10)
                        .position(stroke.endpoint(geo.size))
                }
                .padding(10)
            }
            .frame(height: 90)

            // Name row
            HStack(spacing: 4) {
                Text(stroke.chinese)
                    .font(CJFont.hanLarge(18))
                    .foregroundColor(CJColors.inkDynamic)
                Text(stroke.name)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(CJColors.inkMidDynamic)
            }

            // Direction label
            Label(stroke.direction, systemImage: "arrow.right")
                .font(.caption2)
                .foregroundColor(CJColors.inkFaintDynamic)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .cjCard(cornerRadius: 12)
    }

    private func startPoint(_ s: CGSize) -> CGPoint {
        let path = stroke.draw(s)
        var result = CGPoint(x: s.width * 0.5, y: s.height * 0.5)
        path.forEach { el in
            if case .move(let to) = el { result = to }
        }
        return CGPoint(x: result.x, y: result.y)
    }

    private func arrowAngle(_ s: CGSize) -> Double {
        let end = stroke.endpoint(s)
        let mid = samplePoint(s, t: 0.75)
        let dx = end.x - mid.x
        let dy = end.y - mid.y
        return atan2(dy, dx)
    }

    private func samplePoint(_ s: CGSize, t: CGFloat) -> CGPoint {
        var pts: [CGPoint] = []
        stroke.draw(s).forEach { el in
            switch el {
            case .move(let to): pts.append(to)
            case .line(let to): pts.append(to)
            case .quadCurve(let to, _): pts.append(to)
            case .curve(let to, _, _): pts.append(to)
            default: break
            }
        }
        guard pts.count >= 2 else { return pts.first ?? .zero }
        let i = max(0, pts.count - 2)
        return pts[i]
    }
}

private struct ArrowHead: Shape {
    let angle: Double

    func path(in rect: CGRect) -> Path {
        let cx = rect.midX, cy = rect.midY
        let r = min(rect.width, rect.height) / 2
        var p = Path()
        let tip    = CGPoint(x: cx + r * CGFloat(cos(angle)),       y: cy + r * CGFloat(sin(angle)))
        let left   = CGPoint(x: cx + r * CGFloat(cos(angle + 2.4)), y: cy + r * CGFloat(sin(angle + 2.4)))
        let right  = CGPoint(x: cx + r * CGFloat(cos(angle - 2.4)), y: cy + r * CGFloat(sin(angle - 2.4)))
        p.move(to: tip)
        p.addLine(to: left)
        p.addLine(to: right)
        p.closeSubpath()
        return p
    }
}

struct WikiSectionView: View {
    let section: WikiSection
    let accentColor: Color
    @StateObject private var speech = ChineseSpeechSynthesizer()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CJSectionHeader(label: section.heading, marker: "§")

            // Content text — paperCard box with indented body text
            if !section.content.isEmpty {
                Text(section.content)
                    .font(Font.custom("Georgia", size: 15))
                    .foregroundColor(CJColors.inkSoftDynamic)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cjCard(cornerRadius: 14)
            }

            // Items — single card, hairline dividers between rows
            if !section.items.isEmpty {
                VStack(spacing: 0) {
                    ForEach(Array(section.items.enumerated()), id: \.element.id) { idx, item in
                        WikiItemRow(item: item, speech: speech)
                        if idx < section.items.count - 1 {
                            HairlineRule()
                                .padding(.leading, 16)
                        }
                    }
                }
                .cjCard(cornerRadius: 14)
            }
        }
    }
}

private struct WikiItemRow: View {
    let item: WikiItem
    let speech: ChineseSpeechSynthesizer

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                // Label — larger, ink, serif
                Text(item.label)
                    .font(Font.custom("Georgia", size: 17))
                    .foregroundColor(CJColors.inkDynamic)
                    .fixedSize(horizontal: false, vertical: true)
                // Description — italic, inkMid
                if !item.description.isEmpty {
                    Text(item.description)
                        .font(Font.custom("Georgia", size: 13).italic())
                        .foregroundColor(CJColors.inkMidDynamic)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer()
            if let text = item.speakable {
                SpeakerButton(action: { speech.speak(text) }, size: 30)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    WikiView()
}
