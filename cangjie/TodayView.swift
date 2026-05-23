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

    // MARK: - Di Zi Gui verses

    struct DiZiGuiVerse {
        let chapter: String
        let lines: [String]
        let translation: String
        let note: String
    }

    private let diZiGuiVerses: [DiZiGuiVerse] = [
        DiZiGuiVerse(
            chapter: "总叙",
            lines: ["弟子规，圣人训。", "首孝弟，次谨信。"],
            translation: "The Standards for Being a Good Student and Child are the teachings of the sages. First comes filial piety and fraternal love; next comes carefulness and trustworthiness.",
            note: "The opening verses establish the four pillars of the text: filial piety (孝), fraternal love (弟), caution (谨), and trustworthiness (信)."
        ),
        DiZiGuiVerse(
            chapter: "总叙",
            lines: ["泛爱众，而亲仁。", "有余力，则学文。"],
            translation: "Love all people broadly, and draw close to those of benevolence. If energy remains after these, then study the arts and literature.",
            note: "Li Yuxiu places moral cultivation above scholarly achievement — virtue first, knowledge second."
        ),
        DiZiGuiVerse(
            chapter: "入则孝",
            lines: ["父母呼，应勿缓。", "父母命，行勿懒。"],
            translation: "When parents call, respond without delay. When parents give a command, carry it out without laziness.",
            note: "The first duty of filial piety is attentiveness — a child who is slow to respond shows inattention; one who is slow to act shows disrespect."
        ),
        DiZiGuiVerse(
            chapter: "入则孝",
            lines: ["父母教，须敬听。", "父母责，须顺承。"],
            translation: "When parents instruct, you must listen respectfully. When parents reprove you, you must accept it graciously.",
            note: "Accepting correction without resentment is considered a mark of genuine filial character, not mere outward compliance."
        ),
        DiZiGuiVerse(
            chapter: "入则孝",
            lines: ["冬则温，夏则凊。", "晨则省，昏则定。"],
            translation: "In winter, warm their bed; in summer, cool it. In the morning, pay your respects; in the evening, make sure they are settled.",
            note: "These lines describe the ancient ritual of 温凊定省, four acts of daily care that became synonymous with filial devotion."
        ),
        DiZiGuiVerse(
            chapter: "入则孝",
            lines: ["出必告，反必面。", "居有常，业无变。"],
            translation: "When you go out, always inform your parents; when you return, present yourself to them. Keep regular habits and do not change your vocation rashly.",
            note: "Informing parents of one's comings and goings reflects care for their peace of mind — they worry when they do not know where their child is."
        ),
        DiZiGuiVerse(
            chapter: "入则孝",
            lines: ["亲所好，力为具。", "亲所恶，谨为去。"],
            translation: "What your parents love, strive to provide. What your parents dislike, diligently remove.",
            note: "Filial piety is not passive obedience — it requires active attention to the preferences and aversions of one's parents."
        ),
        DiZiGuiVerse(
            chapter: "入则孝",
            lines: ["身有伤，贻亲忧。", "德有伤，贻亲羞。"],
            translation: "If your body is harmed, you cause your parents grief. If your virtue is harmed, you cause your parents shame.",
            note: "This verse reflects Confucius's teaching that the body received from one's parents must be preserved — physical and moral integrity are both owed to them."
        ),
        DiZiGuiVerse(
            chapter: "入则孝",
            lines: ["亲爱我，孝何难。", "亲憎我，孝方贤。"],
            translation: "If parents love us, what difficulty is there in being filial? If parents are harsh toward us, then filial piety truly shows virtue.",
            note: "True filial piety is tested when affection is absent — serving loving parents is easy; serving difficult ones is the genuine measure of character."
        ),
        DiZiGuiVerse(
            chapter: "出则弟",
            lines: ["兄道友，弟道恭。", "兄弟睦，孝在中。"],
            translation: "An elder brother should be friendly; a younger brother should be respectful. When siblings are harmonious, filial piety is already present within.",
            note: "Sibling harmony is viewed as an extension of filial piety — a family at peace within reflects well on the parents who raised its children."
        ),
        DiZiGuiVerse(
            chapter: "出则弟",
            lines: ["财物轻，怨何生。", "言语忍，忿自泯。"],
            translation: "When material things are treated lightly, how can resentment arise? When harsh words are swallowed, anger dissolves of itself.",
            note: "Most family quarrels begin with money or words — the text teaches that restraint in both prevents lasting rifts."
        ),
        DiZiGuiVerse(
            chapter: "出则弟",
            lines: ["或饮食，或坐走。", "长者先，幼者后。"],
            translation: "Whether eating and drinking, or sitting and walking — elders go first, the young follow after.",
            note: "Yielding priority to elders in daily acts — at the table, through a door, along a path — trains the habit of deference."
        ),
        DiZiGuiVerse(
            chapter: "谨",
            lines: ["朝起早，夜眠迟。", "老易至，惜此时。"],
            translation: "Rise early in the morning; go to bed late at night. Old age comes easily — cherish this time.",
            note: "A reminder that youth and vitality are fleeting; the diligent student does not squander waking hours."
        ),
        DiZiGuiVerse(
            chapter: "谨",
            lines: ["置冠服，有定位。", "勿乱顿，致污秽。"],
            translation: "Place your hat and clothing in their fixed positions. Do not toss them about or let them become soiled.",
            note: "Orderliness in small things — where one puts one's hat — cultivates the orderliness of mind needed for larger duties."
        ),
        DiZiGuiVerse(
            chapter: "谨",
            lines: ["步从容，立端正。", "揖深圆，拜恭敬。"],
            translation: "Walk at an unhurried pace; stand upright and correct. When bowing, bend deeply and fully; when prostrating, be reverent.",
            note: "Proper carriage was considered a reflection of inner cultivation — how one moves and greets others reveals one's level of self-discipline."
        ),
        DiZiGuiVerse(
            chapter: "信",
            lines: ["凡出言，信为先。", "诈与妄，奚可焉。"],
            translation: "In all speech, trustworthiness comes first. Deceit and falsehood — how can these be tolerated?",
            note: "The chapter on trustworthiness (信) opens with this absolute: one's words must be reliable, or one's character is worthless."
        ),
        DiZiGuiVerse(
            chapter: "信",
            lines: ["话说多，不如少。", "惟其是，勿佞巧。"],
            translation: "Better to speak little than much. Say only what is true; do not be clever or flattering.",
            note: "Conciseness and honesty are paired virtues — voluble speech and flattery both erode trust."
        ),
        DiZiGuiVerse(
            chapter: "信",
            lines: ["见人善，即思齐。", "纵去远，以渐跻。"],
            translation: "When you see another's virtue, resolve at once to match it. Even if you are far behind, gradually you will draw level.",
            note: "The gaze turned outward — observing others' goodness as a spur to one's own improvement — is a distinctly Confucian method of self-cultivation."
        ),
        DiZiGuiVerse(
            chapter: "信",
            lines: ["见人恶，即内省。", "有则改，无加警。"],
            translation: "When you see another's fault, look within yourself. If you share the fault, correct it; if not, take it as a warning.",
            note: "Self-examination triggered by witnessing others' failures prevents complacency and cultivates humility."
        ),
        DiZiGuiVerse(
            chapter: "泛爱众",
            lines: ["凡是人，皆须爱。", "天同覆，地同载。"],
            translation: "All human beings deserve to be loved. The same sky covers us all; the same earth supports us all.",
            note: "This verse grounds universal benevolence in a shared cosmos — common sky and earth make all people kin."
        ),
        DiZiGuiVerse(
            chapter: "泛爱众",
            lines: ["行高者，名自高。", "人所重，非貌高。"],
            translation: "Those of lofty conduct earn high reputation of themselves. What people esteem is not a lofty appearance.",
            note: "Reputation flows from character, not from display — a caution against mistaking the respect given to appearance for genuine esteem."
        ),
        DiZiGuiVerse(
            chapter: "亲仁",
            lines: ["同是人，类不齐。", "流俗众，仁者希。"],
            translation: "All are human, yet people are not equal in kind. Those who follow vulgar customs are many; those of true benevolence are rare.",
            note: "The chapter on drawing close to the benevolent begins by acknowledging scarcity — virtue is uncommon, which is why seeking it out matters."
        ),
        DiZiGuiVerse(
            chapter: "亲仁",
            lines: ["果仁者，人多畏。", "言不讳，色不媚。"],
            translation: "A truly benevolent person earns the awe of many. Their words are without taboo; their expression is never flattering.",
            note: "True benevolence is marked by directness, not agreeableness — the virtuous person speaks truth even when it is unwelcome."
        ),
        DiZiGuiVerse(
            chapter: "余力学文",
            lines: ["不力行，但学文。", "长浮华，成何人。"],
            translation: "If you do not put virtue into practice but only study literature, you will grow vain and empty — what kind of person will you become?",
            note: "The closing chapter warns against learning divorced from action — knowledge without practice produces hollow scholars."
        ),
        DiZiGuiVerse(
            chapter: "余力学文",
            lines: ["但力行，不学文。", "任己见，昧理真。"],
            translation: "If you only act without studying, you follow your own opinions and remain blind to true principles.",
            note: "The counter-warning: practice without learning leads to stubbornness and ignorance. Both are needed — learning and action must reinforce each other."
        ),
    ]

    private var todayDiZiGui: DiZiGuiVerse {
        let dayNumber = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 1
        return diZiGuiVerses[dayNumber % diZiGuiVerses.count]
    }

    // MARK: - Daily poems

    struct DailyPoem {
        let title: String
        let author: String
        let dynasty: String
        let lines: [String]
        let translation: String
        let note: String
    }

    private let dailyPoems: [DailyPoem] = [
        DailyPoem(
            title: "静夜思",
            author: "李白",
            dynasty: "唐",
            lines: ["床前明月光，", "疑是地上霜。", "举头望明月，", "低头思故乡。"],
            translation: "Moonlight before my bed — I wonder if it is frost on the ground. I raise my head and gaze at the bright moon; I lower my head and think of home.",
            note: "One of the most memorised poems in the Chinese language, written while Li Bai was travelling far from his hometown."
        ),
        DailyPoem(
            title: "春晓",
            author: "孟浩然",
            dynasty: "唐",
            lines: ["春眠不觉晓，", "处处闻啼鸟。", "夜来风雨声，", "花落知多少。"],
            translation: "Sleeping in spring, I do not notice dawn; everywhere I hear birds singing. Last night came the sound of wind and rain — how many petals have fallen?",
            note: "A serene quatrain capturing the gentle melancholy of a spring morning, composed by the great nature poet Meng Haoran."
        ),
        DailyPoem(
            title: "登鹳雀楼",
            author: "王之涣",
            dynasty: "唐",
            lines: ["白日依山尽，", "黄河入海流。", "欲穷千里目，", "更上一层楼。"],
            translation: "The white sun sets behind the mountains; the Yellow River flows onward into the sea. To see a thousand li further, climb yet one more storey.",
            note: "A celebrated poem about ambition and perspective, written atop Stork Tower in Shanxi. Its final couplet became a timeless Chinese proverb."
        ),
        DailyPoem(
            title: "相思",
            author: "王维",
            dynasty: "唐",
            lines: ["红豆生南国，", "春来发几枝。", "愿君多采撷，", "此物最相思。"],
            translation: "Red beans grow in the southern land; when spring comes, how many branches will sprout? I hope you will gather plenty of them — this fruit stirs longing most of all.",
            note: "Wang Wei uses the red bean, a traditional symbol of love and longing, to express deep friendship and yearning for an absent companion."
        ),
        DailyPoem(
            title: "悯农",
            author: "李绅",
            dynasty: "唐",
            lines: ["锄禾日当午，", "汗滴禾下土。", "谁知盘中餐，", "粒粒皆辛苦。"],
            translation: "Hoeing millet in the midday sun, sweat drips down onto the soil. Who among those who eat their dinner knows that every grain was hard-won?",
            note: "This compassionate poem, taught to every Chinese child, honours the toil of farmers and is a reminder never to waste food."
        ),
        DailyPoem(
            title: "江雪",
            author: "柳宗元",
            dynasty: "唐",
            lines: ["千山鸟飞绝，", "万径人踪灭。", "孤舟蓑笠翁，", "独钓寒江雪。"],
            translation: "A thousand mountains — not a bird in flight. Ten thousand paths — not a human trace. A lone boat, an old man in straw cape and hat, fishing alone in the cold river snow.",
            note: "Written in political exile, Liu Zongyuan's stark winter landscape reflects his own profound solitude and unyielding spirit."
        ),
        DailyPoem(
            title: "望庐山瀑布",
            author: "李白",
            dynasty: "唐",
            lines: ["日照香炉生紫烟，", "遥看瀑布挂前川。", "飞流直下三千尺，", "疑是银河落九天。"],
            translation: "Sunlight on the Incense Burner Peak kindles purple mist; in the distance the waterfall hangs before the river. The torrent plunges straight down three thousand feet — I wonder if the Milky Way is falling from the ninth heaven.",
            note: "Li Bai's signature hyperbole transforms Lushan Falls into a cosmic spectacle, demonstrating his unmatched gift for romantic exaggeration."
        ),
        DailyPoem(
            title: "赠汪伦",
            author: "李白",
            dynasty: "唐",
            lines: ["李白乘舟将欲行，", "忽闻岸上踏歌声。", "桃花潭水深千尺，", "不及汪伦送我情。"],
            translation: "Li Bai was about to sail away when suddenly he heard stamping and singing on the shore. Though the Peach Blossom Pool is a thousand feet deep, it cannot match Wang Lun's feeling in seeing me off.",
            note: "A warm farewell poem addressed to a local host; Li Bai cheekily writes himself into the third person, comparing deep water to deeper friendship."
        ),
        DailyPoem(
            title: "黄鹤楼送孟浩然之广陵",
            author: "李白",
            dynasty: "唐",
            lines: ["故人西辞黄鹤楼，", "烟花三月下扬州。", "孤帆远影碧空尽，", "唯见长江天际流。"],
            translation: "My old friend bids farewell at Yellow Crane Tower, sailing east to Yangzhou amid the mist-blossomed third month. The lone sail's far shadow vanishes into the blue sky, leaving only the Yangtze flowing to the horizon.",
            note: "Li Bai watches his friend Meng Haoran sail away; the poem's last image — a river meeting the sky — has become an icon of parting."
        ),
        DailyPoem(
            title: "泊船瓜洲",
            author: "王安石",
            dynasty: "宋",
            lines: ["京口瓜洲一水间，", "钟山只隔数重山。", "春风又绿江南岸，", "明月何时照我还？"],
            translation: "Jingkou and Guazhou are separated by a single stretch of water; Zhongshan lies behind only a few mountain ridges. The spring wind has greened the southern banks again — when will the bright moon light my return?",
            note: "Wang Anshi reportedly revised the single character 绿 (to green) dozens of times before settling on it — a celebrated story in Chinese literary history."
        ),
        DailyPoem(
            title: "水调歌头·明月几时有",
            author: "苏轼",
            dynasty: "宋",
            lines: ["明月几时有？", "把酒问青天。", "但愿人长久，", "千里共婵娟。"],
            translation: "When did the bright moon first appear? I raise my wine cup and ask the blue sky. May we all live long and share this beautiful moonlight, even a thousand li apart.",
            note: "Written on the Mid-Autumn Festival while separated from his brother, Su Shi's masterpiece is sung as a song and recited at family reunions to this day."
        ),
        DailyPoem(
            title: "题西林壁",
            author: "苏轼",
            dynasty: "宋",
            lines: ["横看成岭侧成峰，", "远近高低各不同。", "不识庐山真面目，", "只缘身在此山中。"],
            translation: "Viewed from the front, a range of ridges; from the side, a lone peak — near and far, high and low, each view differs. I cannot see Lushan's true face because I am standing inside the mountain.",
            note: "Su Shi's philosophical poem argues that one's perspective shapes one's understanding — a Chinese equivalent of not seeing the wood for the trees."
        ),
        DailyPoem(
            title: "如梦令",
            author: "李清照",
            dynasty: "宋",
            lines: ["常记溪亭日暮，", "沉醉不知归路。", "兴尽晚回舟，", "误入藕花深处。"],
            translation: "I often recall that dusk at the riverside pavilion — drunk with pleasure, I lost my way home. Returning late by boat when the fun was done, I drifted deep into the lotus blossoms.",
            note: "Li Qingzhao, China's greatest female poet, captures the joyful abandon of youth in this brief, luminous lyric about a boating excursion."
        ),
        DailyPoem(
            title: "早发白帝城",
            author: "李白",
            dynasty: "唐",
            lines: ["朝辞白帝彩云间，", "千里江陵一日还。", "两岸猿声啼不住，", "轻舟已过万重山。"],
            translation: "At dawn I left White Emperor City amid coloured clouds; a thousand li to Jiangling — returned in a single day. On both banks the gibbons cried without ceasing, and already my light boat had passed ten thousand mountains.",
            note: "Written after receiving a pardon during exile, Li Bai's jubilation at freedom bursts from every line — the swift river mirrors his sudden joy."
        ),
        DailyPoem(
            title: "春望",
            author: "杜甫",
            dynasty: "唐",
            lines: ["国破山河在，", "城春草木深。", "感时花溅泪，", "恨别鸟惊心。"],
            translation: "The nation is broken, yet mountains and rivers remain; spring comes to the city, but grass and trees grow deep and wild. Moved by the times, even flowers draw tears; grieving separation, even birds startle the heart.",
            note: "Written during the An Lushan Rebellion while Du Fu was trapped in the occupied capital, this poem balances natural beauty against political devastation."
        ),
        DailyPoem(
            title: "山行",
            author: "杜牧",
            dynasty: "唐",
            lines: ["远上寒山石径斜，", "白云生处有人家。", "停车坐爱枫林晚，", "霜叶红于二月花。"],
            translation: "A stone path slants up into the cold mountain; white clouds rise where a village lies. I stop the carriage — I love the maple forest at dusk: its frost-red leaves are redder than February blossoms.",
            note: "Du Mu's autumn poem is beloved for its unexpected conclusion, declaring autumn leaves more brilliant than spring flowers — an optimistic reversal of convention."
        ),
        DailyPoem(
            title: "竹里馆",
            author: "王维",
            dynasty: "唐",
            lines: ["独坐幽篁里，", "弹琴复长啸。", "深林人不知，", "明月来相照。"],
            translation: "Sitting alone in a secluded bamboo grove, I play my lute and whistle long. Deep in the forest, no one knows I am here — only the bright moon comes to shine on me.",
            note: "A perfect image of the recluse-poet ideal: Wang Wei withdraws from society, and nature — personified by the moon — becomes his sole companion."
        ),
        DailyPoem(
            title: "凉州词",
            author: "王翰",
            dynasty: "唐",
            lines: ["葡萄美酒夜光杯，", "欲饮琵琶马上催。", "醉卧沙场君莫笑，", "古来征战几人回？"],
            translation: "Grape wine in a luminous jade cup — we are about to drink when the pipa on horseback urges us on. Laugh not if we lie drunk on the battlefield; since ancient times, how many soldiers have ever returned?",
            note: "This frontier poem captures the fatalism and bravado of Tang military life — soldiers seize one last pleasure before marching to uncertain fate."
        ),
        DailyPoem(
            title: "枫桥夜泊",
            author: "张继",
            dynasty: "唐",
            lines: ["月落乌啼霜满天，", "江枫渔火对愁眠。", "姑苏城外寒山寺，", "夜半钟声到客船。"],
            translation: "The moon sets, crows cry, frost fills the sky; riverside maples and fishing lanterns face my sleepless sorrow. From Cold Mountain Temple outside Gusu city, the midnight bell reaches this traveller's boat.",
            note: "Zhang Ji is otherwise little-known, yet this single poem — inspired by a sleepless night moored near Suzhou — is among the most recited in the Chinese canon."
        ),
        DailyPoem(
            title: "游子吟",
            author: "孟郊",
            dynasty: "唐",
            lines: ["慈母手中线，", "游子身上衣。", "临行密密缝，", "意恐迟迟归。", "谁言寸草心，", "报得三春晖。"],
            translation: "Thread in a loving mother's hands, clothing on a wandering son's back. At his departure she stitches close and tight, fearing he will be long delayed. Who can say that the heart of an inch of grass can repay the warmth of three months of spring sun?",
            note: "Meng Jiao wrote this at fifty upon finally returning home; the poem's closing metaphor of grass and sunlight became the definitive Chinese image of filial devotion."
        ),
    ]

    private var todayPoem: DailyPoem {
        let dayNumber = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 1
        return dailyPoems[dayNumber % dailyPoems.count]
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
                poemOfTheDayCard
                diZiGuiCard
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
        .sheet(isPresented: $showingPoemList) {
            PoemListView(poems: dailyPoems, speechSynthesizer: speechSynthesizer)
                .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(isPresented: $showingDiZiGuiList) {
            DiZiGuiListView(verses: diZiGuiVerses, speechSynthesizer: speechSynthesizer)
                .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(item: $poemShareImage) { img in
            ShareSheet(items: [img])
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

    // MARK: - Poem of the Day card

    @State private var showPoemPinyin = false
    @State private var showingPoemList = false
    @State private var showDiZiGuiPinyin = false
    @State private var showingDiZiGuiList = false
    @State private var poemShareImage: UIImage? = nil

    private var poemOfTheDayCard: some View {
        let poem = todayPoem
        return VStack(alignment: .leading, spacing: 0) {
            // Section label row
            HStack(spacing: 6) {
                Text("POEM OF THE DAY")
                    .font(.system(size: 9, weight: .semibold))
                    .kerning(2.0)
                    .foregroundColor(CJColors.indigoDynamic)
                Text("诗")
                    .font(CJFont.hanSmall(14))
                    .foregroundColor(CJColors.inkFaintDynamic)
                Spacer()
                // Pinyin toggle
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) { showPoemPinyin.toggle() }
                } label: {
                    HStack(spacing: 3) {
                        Text("pīn")
                            .font(.system(size: 9))
                        Text("拼")
                            .font(CJFont.hanSmall(12))
                    }
                    .foregroundColor(showPoemPinyin ? CJColors.indigoDynamic : CJColors.inkFaintDynamic)
                }
            }

            // Header row — title · author · dynasty
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(poem.title)
                    .font(Font.custom("Georgia", size: 15))
                    .foregroundColor(CJColors.inkDynamic)
                Text("  ")
                Text(poem.author)
                    .font(.system(size: 12))
                    .foregroundColor(CJColors.inkMuteDynamic)
                Text(" · ")
                    .font(.system(size: 12))
                    .foregroundColor(CJColors.inkFaintDynamic)
                Text(poem.dynasty)
                    .font(.system(size: 12))
                    .foregroundColor(CJColors.inkMuteDynamic)
            }
            .padding(.top, 10)

            // Poem lines — always spaced evenly, pinyin shown/hidden via opacity
            VStack(alignment: .leading, spacing: 8) {
                ForEach(poem.lines, id: \.self) { line in
                    PoemLineWithPinyin(line: line, showPinyin: showPoemPinyin)
                }
            }
            .padding(.top, 12)

            // Hairline rule
            HairlineRule()
                .padding(.top, 14)

            // Translation
            Text(poem.translation)
                .font(Font.custom("Georgia", size: 13).italic())
                .foregroundColor(CJColors.inkMuteDynamic)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)

            // Note
            Text(poem.note)
                .font(.system(size: 11))
                .foregroundColor(CJColors.inkFaintDynamic)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)

            // Footer — browse link + speaker + share
            HStack {
                Button {
                    showingPoemList = true
                } label: {
                    Text("Browse all poems →")
                        .font(.system(size: 11, weight: .semibold))
                        .kerning(0.5)
                        .foregroundColor(CJColors.indigoDynamic)
                }
                Spacer()
                HStack(spacing: 8) {
                    PoemShareButton(poem: poem) { img in
                        poemShareImage = img
                    }
                    PoemSpeakerButton(text: poem.lines.joined(), synthesizer: speechSynthesizer)
                }
            }
            .padding(.top, 12)
        }
        .padding(20)
        .background(CJColors.paperCardDynamic)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
        )
        .padding(.horizontal, 24)
        .padding(.top, 4)
    }

    // MARK: - Di Zi Gui card

    private var diZiGuiCard: some View {
        let verse = todayDiZiGui
        return VStack(alignment: .leading, spacing: 0) {
            // Section label row
            HStack(spacing: 6) {
                Text("DI ZI GUI")
                    .font(.system(size: 9, weight: .semibold))
                    .kerning(2.0)
                    .foregroundColor(CJColors.mossDynamic)
                Text("弟子规")
                    .font(CJFont.hanSmall(14))
                    .foregroundColor(CJColors.inkFaintDynamic)
                Spacer()
                // Pinyin toggle
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) { showDiZiGuiPinyin.toggle() }
                } label: {
                    HStack(spacing: 3) {
                        Text("pīn")
                            .font(.system(size: 9))
                        Text("拼")
                            .font(CJFont.hanSmall(12))
                    }
                    .foregroundColor(showDiZiGuiPinyin ? CJColors.mossDynamic : CJColors.inkFaintDynamic)
                }
            }

            // Chapter label
            Text(verse.chapter)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(CJColors.inkMuteDynamic)
                .padding(.top, 8)

            // Verse lines
            VStack(alignment: .leading, spacing: 8) {
                ForEach(verse.lines, id: \.self) { line in
                    PoemLineWithPinyin(line: line, showPinyin: showDiZiGuiPinyin)
                }
            }
            .padding(.top, 12)

            HairlineRule()
                .padding(.top, 14)

            // Translation
            Text(verse.translation)
                .font(Font.custom("Georgia", size: 13).italic())
                .foregroundColor(CJColors.inkMuteDynamic)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)

            // Note
            Text(verse.note)
                .font(.system(size: 11))
                .foregroundColor(CJColors.inkFaintDynamic)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)

            // Footer
            HStack {
                Button {
                    showingDiZiGuiList = true
                } label: {
                    Text("Browse all verses →")
                        .font(.system(size: 11, weight: .semibold))
                        .kerning(0.5)
                        .foregroundColor(CJColors.mossDynamic)
                }
                Spacer()
                PoemSpeakerButton(text: verse.lines.joined(), synthesizer: speechSynthesizer)
            }
            .padding(.top, 12)
        }
        .padding(20)
        .background(CJColors.paperCardDynamic)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
        )
        .padding(.horizontal, 24)
        .padding(.top, 4)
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

// MARK: - Poem list view

struct PoemListView: View {
    let poems: [TodayView.DailyPoem]
    let speechSynthesizer: ChineseSpeechSynthesizer
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPoem: TodayView.DailyPoem? = nil

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()
                List {
                    ForEach(poems, id: \.title) { poem in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                Text(poem.title)
                                    .font(CJFont.hanSmall(18))
                                    .foregroundColor(CJColors.inkDynamic)
                                Text(poem.author)
                                    .font(.system(size: 12))
                                    .foregroundColor(CJColors.inkMuteDynamic)
                                Text("·")
                                    .foregroundColor(CJColors.inkFaintDynamic)
                                Text(poem.dynasty)
                                    .font(.system(size: 12))
                                    .foregroundColor(CJColors.inkMuteDynamic)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .light))
                                    .foregroundColor(CJColors.inkFaintDynamic)
                            }
                            // Always show pinyin — compact natural flow
                            PoemLineWithPinyin(line: poem.lines.first ?? "", fontSize: 16, compact: true, showPinyin: true)
                        }
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedPoem = poem }
                        .listRowBackground(CJColors.paperDynamic)
                        .listRowSeparatorTint(CJColors.ruleDynamic)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("诗 Poems")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .sheet(item: $selectedPoem) { poem in
                PoemDetailView(poem: poem, speechSynthesizer: speechSynthesizer)
                    .presentationBackground(CJColors.paperDynamic)
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Poem detail view

struct PoemDetailView: View {
    let poem: TodayView.DailyPoem
    let speechSynthesizer: ChineseSpeechSynthesizer
    @Environment(\.dismiss) private var dismiss
    @State private var showPinyin = false
    @State private var shareImage: UIImage? = nil

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text(poem.title)
                            .font(CJFont.hanLarge(36))
                            .foregroundColor(CJColors.inkDynamic)
                        HStack(spacing: 8) {
                            Text(poem.author)
                                .font(Font.custom("Georgia", size: 15))
                                .foregroundColor(CJColors.inkMuteDynamic)
                            Text("·")
                                .foregroundColor(CJColors.inkFaintDynamic)
                            Text(poem.dynasty + "代")
                                .font(Font.custom("Georgia", size: 15))
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 20)

                    HairlineRule()

                    // Poem lines — always evenly spaced, pinyin fades in/out
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(poem.lines, id: \.self) { line in
                            PoemLineWithPinyin(line: line, fontSize: 26, compact: false, showPinyin: showPinyin)
                                .padding(.horizontal, 24)
                        }
                    }
                    .padding(.vertical, 20)

                    HairlineRule()

                    // Translation
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Translation")
                            .font(.system(size: 10, weight: .semibold))
                            .kerning(1.5)
                            .foregroundColor(CJColors.inkMuteDynamic)
                        Text(poem.translation)
                            .font(Font.custom("Georgia", size: 15).italic())
                            .foregroundColor(CJColors.inkSoftDynamic)
                        Text(poem.note)
                            .font(.system(size: 12))
                            .foregroundColor(CJColors.inkFaintDynamic)
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)
                }
            }
            .background(CJColors.paperDynamic.ignoresSafeArea())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        Button {
                            withAnimation { showPinyin.toggle() }
                        } label: {
                            HStack(spacing: 3) {
                                Text("pīn")
                                    .font(.system(size: 10))
                                Text("拼")
                                    .font(CJFont.hanSmall(13))
                            }
                            .foregroundColor(showPinyin ? CJColors.indigoDynamic : CJColors.inkMuteDynamic)
                        }
                        PoemShareButton(poem: poem) { img in
                            shareImage = img
                        }
                        PoemSpeakerButton(text: poem.lines.joined(), synthesizer: speechSynthesizer)
                    }
                }
            }
            .sheet(item: $shareImage) { img in
                ShareSheet(items: [img])
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - UIImage Identifiable for sheet(item:)

extension UIImage: @retroactive Identifiable {
    public var id: ObjectIdentifier { ObjectIdentifier(self) }
}

// MARK: - Make DailyPoem Identifiable for sheet(item:)

extension TodayView.DailyPoem: Identifiable {
    var id: String { title + author }
}

// MARK: - Poem share button + card renderer

private struct PoemShareButton: View {
    let poem: TodayView.DailyPoem
    let onReady: (UIImage) -> Void
    @State private var isRendering = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button {
            guard !isRendering else { return }
            isRendering = true

            // Pre-resolve pinyin on main thread — DB must not be touched from background
            let db = ChineseCharacterDatabase.shared
            var pinyinMap: [String: String] = [:]
            for line in poem.lines {
                for char in line.map({ String($0) }) {
                    if let py = db.findCharacter(char)?.pinyin, !py.isEmpty {
                        pinyinMap[char] = py
                    } else {
                        pinyinMap[char] = systemPinyin(for: char)
                    }
                }
            }

            let cardSize = CGSize(width: 1080, height: 1800)
            let scheme = colorScheme
            DispatchQueue.global(qos: .userInitiated).async {
                let card = PoemShareCard(poem: poem, pinyinMap: pinyinMap, size: cardSize, colorScheme: scheme)
                let renderer = ImageRenderer(content: card)
                renderer.proposedSize = ProposedViewSize(width: cardSize.width, height: cardSize.height)
                renderer.scale = 2.0
                let img = renderer.uiImage
                DispatchQueue.main.async {
                    isRendering = false
                    if let img { onReady(img) }
                }
            }
        } label: {
            Image(systemName: isRendering ? "ellipsis" : "square.and.arrow.up")
                .font(.system(size: 16, weight: .light))
                .foregroundColor(CJColors.inkMidDynamic)
                .frame(width: 32, height: 32)
                .background(Color.clear)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                .animation(.easeInOut(duration: 0.15), value: isRendering)
        }
        .disabled(isRendering)
    }
}

private struct PoemShareCard: View {
    let poem: TodayView.DailyPoem
    let pinyinMap: [String: String]
    let size: CGSize
    var colorScheme: ColorScheme = .light

    // Raw colors — no Color(hex:) or dynamic colors, safe on background thread
    private var paper: Color {
        colorScheme == .dark
            ? Color(red: 0.102, green: 0.094, blue: 0.082)
            : Color(red: 0.961, green: 0.941, blue: 0.910)
    }
    private var ink: Color {
        colorScheme == .dark
            ? Color(red: 0.871, green: 0.839, blue: 0.784)
            : Color(red: 0.102, green: 0.071, blue: 0.035)
    }
    private var indigo: Color {
        colorScheme == .dark
            ? Color(red: 0.478, green: 0.569, blue: 0.898)
            : Color(red: 0.239, green: 0.310, blue: 0.627)
    }
    private var inkMute:  Color { ink.opacity(0.55) }
    private var inkFaint: Color { ink.opacity(0.28) }

    private var pad:       CGFloat { size.width * 0.11 }
    private var hanziSize: CGFloat { size.width * 0.067 }
    private var pinyinSize: CGFloat { hanziSize * 0.30 }

    private var contentWidth: CGFloat { size.width - pad * 2 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            paper

            VStack(alignment: .leading, spacing: 0) {
                Text("POEM OF THE DAY  诗")
                    .font(.system(size: size.width * 0.022, weight: .semibold))
                    .kerning(4)
                    .foregroundColor(indigo)

                Text(poem.title)
                    .font(Font.custom("Georgia", size: size.width * 0.067))
                    .foregroundColor(ink)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: contentWidth, alignment: .leading)
                    .padding(.top, size.width * 0.028)

                Text("\(poem.author)  ·  \(poem.dynasty)")
                    .font(.system(size: size.width * 0.028))
                    .foregroundColor(inkMute)
                    .padding(.top, size.width * 0.011)

                VStack(alignment: .leading, spacing: size.width * 0.022) {
                    ForEach(poem.lines, id: \.self) { line in
                        SharePoemLine(
                            line: line,
                            pinyinMap: pinyinMap,
                            hanziSize: hanziSize,
                            pinyinSize: pinyinSize,
                            ink: ink,
                            indigo: indigo
                        )
                    }
                }
                .padding(.top, size.width * 0.044)

                Rectangle()
                    .fill(inkFaint)
                    .frame(width: contentWidth, height: 1)
                    .padding(.top, size.width * 0.044)

                Text(poem.translation)
                    .font(Font.custom("Georgia", size: size.width * 0.026).italic())
                    .foregroundColor(inkMute)
                    .lineSpacing(size.width * 0.011)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: contentWidth, alignment: .leading)
                    .padding(.top, size.width * 0.033)

                Text(poem.note)
                    .font(.system(size: size.width * 0.022))
                    .foregroundColor(inkFaint)
                    .lineSpacing(size.width * 0.007)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: contentWidth, alignment: .leading)
                    .padding(.top, size.width * 0.020)

                Text("Cangjie 倉頡")
                    .font(.system(size: size.width * 0.024, weight: .light))
                    .kerning(2)
                    .foregroundColor(inkFaint)
                    .frame(width: contentWidth, alignment: .trailing)
                    .padding(.top, size.width * 0.044)
            }
            .padding(pad)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .environment(\.colorScheme, colorScheme)
    }
}

// Each poem line: chars spread evenly across the full width, pinyin above each hanzi
private struct SharePoemLine: View {
    let line: String
    let pinyinMap: [String: String]
    let hanziSize: CGFloat
    let pinyinSize: CGFloat
    let ink: Color
    let indigo: Color

    private func isCJK(_ s: String) -> Bool {
        guard let v = s.unicodeScalars.first?.value else { return false }
        return (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v)
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(line.map { String($0) }.enumerated()), id: \.offset) { _, char in
                if isCJK(char) {
                    let py = pinyinMap[char] ?? " "
                    VStack(spacing: 4) {
                        Text(py.isEmpty ? " " : py)
                            .font(.system(size: pinyinSize))
                            .foregroundColor(indigo)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        Text(char)
                            .font(Font.custom("NotoSerifSC-Regular", size: hanziSize))
                            .foregroundColor(ink)
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    // Punctuation — sit at baseline, no pinyin slot
                    Text(char)
                        .font(Font.custom("NotoSerifSC-Regular", size: hanziSize))
                        .foregroundColor(ink.opacity(0.4))
                        .padding(.top, pinyinSize + 4)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Make DiZiGuiVerse Identifiable for sheet(item:)

extension TodayView.DiZiGuiVerse: Identifiable {
    var id: String { chapter + lines.joined() }
}

// MARK: - Di Zi Gui list view

struct DiZiGuiListView: View {
    let verses: [TodayView.DiZiGuiVerse]
    let speechSynthesizer: ChineseSpeechSynthesizer
    @Environment(\.dismiss) private var dismiss
    @State private var selectedVerse: TodayView.DiZiGuiVerse?

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()
                List {
                    ForEach(verses) { verse in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                Text(verse.chapter)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(CJColors.mossDynamic)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .light))
                                    .foregroundColor(CJColors.inkFaintDynamic)
                            }
                            PoemLineWithPinyin(line: verse.lines.first ?? "", fontSize: 16, compact: true, showPinyin: true)
                        }
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedVerse = verse }
                        .listRowBackground(CJColors.paperDynamic)
                        .listRowSeparatorTint(CJColors.ruleDynamic)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("弟子规 Di Zi Gui")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .sheet(item: $selectedVerse) { verse in
                DiZiGuiDetailView(verse: verse, speechSynthesizer: speechSynthesizer)
                    .presentationBackground(CJColors.paperDynamic)
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Di Zi Gui detail view

struct DiZiGuiDetailView: View {
    let verse: TodayView.DiZiGuiVerse
    let speechSynthesizer: ChineseSpeechSynthesizer
    @Environment(\.dismiss) private var dismiss
    @State private var showPinyin = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("弟子规")
                            .font(CJFont.hanLarge(36))
                            .foregroundColor(CJColors.inkDynamic)
                        Text(verse.chapter)
                            .font(Font.custom("Georgia", size: 15))
                            .foregroundColor(CJColors.mossDynamic)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 20)

                    HairlineRule()

                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(verse.lines, id: \.self) { line in
                            PoemLineWithPinyin(line: line, fontSize: 26, compact: false, showPinyin: showPinyin)
                                .padding(.horizontal, 24)
                        }
                    }
                    .padding(.vertical, 20)

                    HairlineRule()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Translation")
                            .font(.system(size: 10, weight: .semibold))
                            .kerning(1.5)
                            .foregroundColor(CJColors.inkMuteDynamic)
                        Text(verse.translation)
                            .font(Font.custom("Georgia", size: 15).italic())
                            .foregroundColor(CJColors.inkSoftDynamic)
                        Text(verse.note)
                            .font(.system(size: 12))
                            .foregroundColor(CJColors.inkFaintDynamic)
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)
                }
            }
            .background(CJColors.paperDynamic.ignoresSafeArea())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        Button {
                            withAnimation { showPinyin.toggle() }
                        } label: {
                            HStack(spacing: 3) {
                                Text("pīn")
                                    .font(.system(size: 10))
                                Text("拼")
                                    .font(CJFont.hanSmall(13))
                            }
                            .foregroundColor(showPinyin ? CJColors.mossDynamic : CJColors.inkMuteDynamic)
                        }
                        PoemSpeakerButton(text: verse.lines.joined(), synthesizer: speechSynthesizer)
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

private func systemPinyin(for char: String) -> String {
    let str = char as CFString
    let range = CFRangeMake(0, CFStringGetLength(str))
    let tokenizer = CFStringTokenizerCreate(nil, str, range, kCFStringTokenizerUnitWordBoundary, Locale(identifier: "zh") as CFLocale)
    CFStringTokenizerAdvanceToNextToken(tokenizer)
    let pinyin = CFStringTokenizerCopyCurrentTokenAttribute(tokenizer, kCFStringTokenizerAttributeLatinTranscription) as? String
    return pinyin ?? ""
}

private struct PoemLineWithPinyin: View {
    let line: String
    var fontSize: CGFloat = 22
    var compact: Bool = false      // true = natural width (list), false = fill width (card)
    var showPinyin: Bool = true    // false = hide pinyin but keep spacing
    private let db = ChineseCharacterDatabase.shared

    private func isCJK(_ s: String) -> Bool {
        guard let v = s.unicodeScalars.first?.value else { return false }
        return (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v)
    }

    private func pinyin(for char: String) -> String {
        // Try DB first (has tone marks), fall back to system tokenizer
        if let py = db.findCharacter(char)?.pinyin, !py.isEmpty { return py }
        return systemPinyin(for: char)
    }

    var body: some View {
        HStack(spacing: compact ? 2 : 0) {
            ForEach(Array(line.map { String($0) }.enumerated()), id: \.offset) { _, char in
                if isCJK(char) {
                    VStack(spacing: 2) {
                        // Always reserve pinyin space — just hide text when off
                        Text(showPinyin ? (pinyin(for: char).isEmpty ? " " : pinyin(for: char)) : " ")
                            .font(.system(size: compact ? 9 : 11))
                            .foregroundColor(CJColors.indigoDynamic)
                            .opacity(showPinyin ? 1 : 0)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text(char)
                            .font(CJFont.hanSmall(fontSize))
                            .foregroundColor(CJColors.inkDynamic)
                    }
                    .frame(maxWidth: compact ? nil : .infinity)
                } else {
                    Text(char)
                        .font(CJFont.hanSmall(fontSize))
                        .foregroundColor(CJColors.inkFaintDynamic)
                        .padding(.top, compact ? 12 : 16)
                }
            }
        }
        .frame(maxWidth: compact ? nil : .infinity, alignment: .leading)
        .animation(.easeInOut(duration: 0.15), value: showPinyin)
    }
}

private struct PoemSpeakerButton: View {
    let text: String
    let synthesizer: ChineseSpeechSynthesizer
    @State private var isSpeaking = false

    var body: some View {
        Button {
            if isSpeaking {
                synthesizer.stopSpeaking()
                isSpeaking = false
            } else {
                isSpeaking = true
                synthesizer.speak(text)
                // Reset state after estimated duration
                let duration = Double(text.count) * 0.3
                DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                    isSpeaking = false
                }
            }
        } label: {
            Image(systemName: isSpeaking ? "stop.circle" : "speaker.wave.2")
                .font(.system(size: 16, weight: .light))
                .foregroundColor(isSpeaking ? CJColors.vermillionDynamic : CJColors.inkMidDynamic)
                .frame(width: 32, height: 32)
                .background(isSpeaking ? CJColors.vermBgDynamic : Color.clear)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(
                    isSpeaking ? CJColors.vermillionDynamic.opacity(0.5) : CJColors.ruleDynamic,
                    lineWidth: 0.5))
                .animation(.easeInOut(duration: 0.15), value: isSpeaking)
        }
    }
}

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
