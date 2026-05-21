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
