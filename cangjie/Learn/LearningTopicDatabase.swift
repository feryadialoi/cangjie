//
//  LearningTopicDatabase.swift
//  cangjie
//

import Foundation
import Combine

class LearningTopicDatabase: ObservableObject {
    static let shared = LearningTopicDatabase()
    @Published var topics: [LearningTopic] = []

    private init() {
        topics = allTopics()
    }

    func topic(slug: String) -> LearningTopic? {
        topics.first { $0.slug == slug }
    }

    func topics(in category: TopicCategory) -> [LearningTopic] {
        topics.filter { $0.category == category }
    }

    // MARK: - Helpers
    private func vocab(_ simplified: String, _ pinyin: String, _ meaning: String,
                       traditional: String? = nil, sfSymbol: String? = nil, emoji: String,
                       ex: String, exPinyin: String, exMeaning: String,
                       pos: VocabCard.PartOfSpeech = .noun, tags: [String] = []) -> LearningCard {
        .vocabulary(VocabCard(
            simplified: simplified, traditional: traditional, pinyin: pinyin, meaning: meaning,
            partOfSpeech: pos, sfSymbol: sfSymbol, emoji: emoji,
            exampleSentence: ex, examplePinyin: exPinyin, exampleMeaning: exMeaning, tags: tags))
    }

    private func phrase(_ chinese: String, _ pinyin: String, _ english: String,
                        scenario: ConversationScenario, emoji: String,
                        formality: PhraseCard.FormalityLevel = .polite,
                        breakdown: [WordChunk] = [], note: String? = nil) -> LearningCard {
        .phrase(PhraseCard(
            scenario: scenario, chinese: chinese, pinyin: pinyin, english: english,
            formality: formality, breakdown: breakdown, emoji: emoji, usageNote: note))
    }

    private func numCard(_ rule: NumberContextCard.NumberRule, explanation: String,
                         pairs: [NumberContrastPair] = [], examples: [NumberExample] = []) -> LearningCard {
        .numberContext(NumberContextCard(rule: rule, explanation: explanation,
                                        contrastPairs: pairs, examples: examples))
    }

    private func w(_ text: String, _ pinyin: String, _ meaning: String) -> WordChunk {
        WordChunk(text: text, pinyin: pinyin, meaning: meaning)
    }

    private func pair(correct: String, correctPinyin: String, correctNote: String,
                      wrong: String, wrongPinyin: String = "", wrongNote: String) -> NumberContrastPair {
        NumberContrastPair(correctUsage: correct, correctPinyin: correctPinyin,
                           correctNote: correctNote, wrongUsage: wrong,
                           wrongPinyin: wrongPinyin, wrongNote: wrongNote)
    }

    private func ex(_ cn: String, _ py: String, _ en: String, context: String = "") -> NumberExample {
        NumberExample(chinese: cn, pinyin: py, english: en, context: context)
    }

    // MARK: - All Topics

    private func allTopics() -> [LearningTopic] {
        [
            greetings(), homeObjects(), dailyRoutine(),
            familyMembers(), describingPeople(),
            restaurant(), foodIngredients(), tastesPreferences(),
            gettingAround(), askingDirections(), atTheHotel(),
            shopping(), colorsClothing(),
            weatherSeasons(), timeCalendar(),
            numbersCountingSystem(), datesMoney(),
            phrasesRestaurant(), phrasesShopping(), phrasesEmergency(),
            techComputing(),
            chineseSurnames(),
            hsk6Debate(), hsk6Leadership(), hsk6Ethics(), hsk6Crisis(), hsk6Idioms()
        ]
    }

    // MARK: - Daily Life

    private func greetings() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Basic Greetings", cards: [
            vocab("你好", "nǐ hǎo", "hello", sfSymbol: "hand.wave.fill", emoji: "👋",
                  ex: "你好，我叫李明。", exPinyin: "Nǐ hǎo, wǒ jiào Lǐ Míng.", exMeaning: "Hello, my name is Li Ming.", tags: ["HSK1"]),
            vocab("早上好", "zǎoshang hǎo", "good morning", sfSymbol: "sunrise.fill", emoji: "🌅",
                  ex: "早上好！你吃了吗？", exPinyin: "Zǎoshang hǎo! Nǐ chī le ma?", exMeaning: "Good morning! Have you eaten?", tags: ["HSK1"]),
            vocab("再见", "zàijiàn", "goodbye", traditional: "再見", sfSymbol: "hand.wave", emoji: "👋",
                  ex: "再见，明天见！", exPinyin: "Zàijiàn, míngtiān jiàn!", exMeaning: "Goodbye, see you tomorrow!", tags: ["HSK1"]),
            vocab("谢谢", "xièxie", "thank you", sfSymbol: "heart.fill", emoji: "🙏",
                  ex: "谢谢你的帮助。", exPinyin: "Xièxie nǐ de bāngzhù.", exMeaning: "Thank you for your help.", tags: ["HSK1"]),
            vocab("对不起", "duìbuqǐ", "sorry / excuse me", sfSymbol: "exclamationmark.bubble", emoji: "😔",
                  ex: "对不起，我来晚了。", exPinyin: "Duìbuqǐ, wǒ lái wǎn le.", exMeaning: "Sorry, I'm late.", tags: ["HSK1"]),
        ])
        let lesson2 = Lesson(order: 2, title: "Introducing Yourself", cards: [
            vocab("名字", "míngzi", "name", sfSymbol: "person.text.rectangle", emoji: "🪪",
                  ex: "你叫什么名字？", exPinyin: "Nǐ jiào shénme míngzi?", exMeaning: "What is your name?", tags: ["HSK1"]),
            vocab("我", "wǒ", "I / me", sfSymbol: "person.fill", emoji: "🙋",
                  ex: "我是学生。", exPinyin: "Wǒ shì xuésheng.", exMeaning: "I am a student.", pos: .phrase, tags: ["HSK1"]),
            vocab("认识", "rènshi", "to know / meet", traditional: "認識", sfSymbol: "person.badge.plus", emoji: "🤝",
                  ex: "很高兴认识你。", exPinyin: "Hěn gāoxìng rènshi nǐ.", exMeaning: "Nice to meet you.", pos: .verb, tags: ["HSK1"]),
            phrase("你叫什么名字？", "Nǐ jiào shénme míngzi?", "What is your name?",
                   scenario: .greetings, emoji: "🪪",
                   breakdown: [w("你","nǐ","you"), w("叫","jiào","called"), w("什么","shénme","what"), w("名字","míngzi","name")]),
            phrase("很高兴认识你。", "Hěn gāoxìng rènshi nǐ.", "Nice to meet you.",
                   scenario: .greetings, emoji: "🤝", formality: .polite,
                   breakdown: [w("很","hěn","very"), w("高兴","gāoxìng","happy"), w("认识","rènshi","know"), w("你","nǐ","you")]),
        ])
        let lesson3 = Lesson(order: 3, title: "How Are You?", cards: [
            vocab("怎么样", "zěnmeyàng", "how is it / how are you?", traditional: "怎麼樣", sfSymbol: "questionmark.bubble.fill", emoji: "🤔",
                  ex: "你最近怎么样？", exPinyin: "Nǐ zuìjìn zěnmeyàng?", exMeaning: "How have you been lately?", pos: .phrase, tags: ["HSK2"]),
            vocab("不错", "búcuò", "not bad / pretty good", traditional: "不錯", sfSymbol: "hand.thumbsup.fill", emoji: "👍",
                  ex: "最近还不错，谢谢！", exPinyin: "Zuìjìn hái búcuò, xièxie!", exMeaning: "Pretty good lately, thanks!", pos: .adjective, tags: ["HSK2"]),
            vocab("还好", "hái hǎo", "so-so / alright", sfSymbol: "minus.circle.fill", emoji: "😐",
                  ex: "还好，就是有点累。", exPinyin: "Hái hǎo, jiùshì yǒudiǎn lèi.", exMeaning: "Alright, just a bit tired.", pos: .phrase),
            vocab("累", "lèi", "tired", sfSymbol: "battery.25", emoji: "😩",
                  ex: "今天很累，想休息。", exPinyin: "Jīntiān hěn lèi, xiǎng xiūxi.", exMeaning: "Very tired today, want to rest.", pos: .adjective, tags: ["HSK2"]),
            phrase("你最近怎么样？", "Nǐ zuìjìn zěnmeyàng?", "How have you been lately?",
                   scenario: .greetings, emoji: "💬", formality: .casual,
                   breakdown: [w("你","nǐ","you"), w("最近","zuìjìn","recently"), w("怎么样","zěnmeyàng","how is it")]),
            phrase("一切都好！", "Yīqiè dōu hǎo!", "Everything is great!",
                   scenario: .greetings, emoji: "😊", formality: .casual,
                   breakdown: [w("一切","yīqiè","everything"), w("都","dōu","all"), w("好","hǎo","good")]),
        ])

        let lesson4 = Lesson(order: 4, title: "Time of Day Greetings", cards: [
            vocab("早上好", "zǎoshang hǎo", "good morning", sfSymbol: "sunrise.fill", emoji: "🌅",
                  ex: "早上好！今天天气真好。", exPinyin: "Zǎoshang hǎo! Jīntiān tiānqì zhēn hǎo.", exMeaning: "Good morning! The weather is great today."),
            vocab("下午好", "xiàwǔ hǎo", "good afternoon", sfSymbol: "sun.max.fill", emoji: "☀️",
                  ex: "下午好！你吃午饭了吗？", exPinyin: "Xiàwǔ hǎo! Nǐ chī wǔfàn le ma?", exMeaning: "Good afternoon! Have you had lunch?"),
            vocab("晚上好", "wǎnshang hǎo", "good evening", sfSymbol: "moon.stars.fill", emoji: "🌙",
                  ex: "晚上好！今晚有什么安排？", exPinyin: "Wǎnshang hǎo! Jīn wǎn yǒu shénme ānpái?", exMeaning: "Good evening! Any plans tonight?"),
            vocab("晚安", "wǎn'ān", "good night", sfSymbol: "moon.fill", emoji: "😴",
                  ex: "晚安，好梦！", exPinyin: "Wǎn'ān, hǎo mèng!", exMeaning: "Good night, sweet dreams!"),
            vocab("中午好", "zhōngwǔ hǎo", "good noon", sfSymbol: "sun.and.horizon.fill", emoji: "🌞",
                  ex: "中午好！一起去吃饭吧。", exPinyin: "Zhōngwǔ hǎo! Yīqǐ qù chīfàn ba.", exMeaning: "Good noon! Let's go eat together."),
            phrase("早上好！吃早饭了吗？", "Zǎoshang hǎo! Chī zǎofàn le ma?", "Good morning! Have you had breakfast?",
                   scenario: .greetings, emoji: "🌅", formality: .casual,
                   breakdown: [w("早上好","zǎoshang hǎo","good morning"), w("吃","chī","eat"), w("早饭","zǎofàn","breakfast"), w("了吗","le ma","already?")]),
        ])

        let lesson5 = Lesson(order: 5, title: "Farewells", cards: [
            vocab("再见", "zàijiàn", "goodbye", traditional: "再見", sfSymbol: "hand.wave", emoji: "👋",
                  ex: "再见，保重！", exPinyin: "Zàijiàn, bǎozhòng!", exMeaning: "Goodbye, take care!", tags: ["HSK1"]),
            vocab("明天见", "míngtiān jiàn", "see you tomorrow", sfSymbol: "arrow.right.circle.fill", emoji: "📅",
                  ex: "明天见，好好休息！", exPinyin: "Míngtiān jiàn, hǎohǎo xiūxi!", exMeaning: "See you tomorrow, get some rest!"),
            vocab("回头见", "huítóu jiàn", "see you later", sfSymbol: "clock.arrow.circlepath", emoji: "⏰",
                  ex: "我先走了，回头见！", exPinyin: "Wǒ xiān zǒu le, huítóu jiàn!", exMeaning: "I'll go first, see you later!"),
            vocab("保重", "bǎozhòng", "take care", sfSymbol: "heart.fill", emoji: "💗",
                  ex: "一路保重！", exPinyin: "Yīlù bǎozhòng!", exMeaning: "Take care on your journey!", pos: .phrase),
            vocab("慢走", "màn zǒu", "take care (parting)", sfSymbol: "figure.walk", emoji: "🚶",
                  ex: "慢走，欢迎下次再来！", exPinyin: "Màn zǒu, huānyíng xià cì zài lái!", exMeaning: "Take care, welcome back next time!", pos: .phrase),
            phrase("我先走了，再见！", "Wǒ xiān zǒu le, zàijiàn!", "I'll head off first, bye!",
                   scenario: .greetings, emoji: "👋", formality: .casual,
                   breakdown: [w("我","wǒ","I"), w("先","xiān","first"), w("走了","zǒu le","leaving"), w("再见","zàijiàn","goodbye")]),
        ])

        let lesson6 = Lesson(order: 6, title: "Polite Expressions", cards: [
            vocab("请", "qǐng", "please / invite", sfSymbol: "hand.raised.fill", emoji: "🙏",
                  ex: "请进！", exPinyin: "Qǐng jìn!", exMeaning: "Please come in!", pos: .particle, tags: ["HSK1"]),
            vocab("麻烦你", "máfan nǐ", "sorry to trouble you", traditional: "麻煩你", sfSymbol: "exclamationmark.bubble.fill", emoji: "😅",
                  ex: "麻烦你了，非常感谢！", exPinyin: "Máfan nǐ le, fēicháng gǎnxiè!", exMeaning: "Sorry to trouble you, thank you very much!", pos: .phrase),
            vocab("不客气", "bú kèqi", "you're welcome / don't mention it", traditional: "不客氣", sfSymbol: "hand.thumbsup.fill", emoji: "😊",
                  ex: "谢谢！——不客气！", exPinyin: "Xièxie! —— Bú kèqi!", exMeaning: "Thank you! — You're welcome!", pos: .phrase, tags: ["HSK2"]),
            vocab("没关系", "méi guānxi", "it's okay / no problem", traditional: "沒關係", sfSymbol: "checkmark.circle.fill", emoji: "✅",
                  ex: "对不起！——没关系！", exPinyin: "Duìbuqǐ! —— Méi guānxi!", exMeaning: "Sorry! — No problem!", pos: .phrase, tags: ["HSK2"]),
            vocab("劳驾", "láojià", "excuse me (formal)", sfSymbol: "person.wave.2.fill", emoji: "🙋",
                  ex: "劳驾，请问洗手间在哪里？", exPinyin: "Láojià, qǐngwèn xǐshǒujiān zài nǎlǐ?", exMeaning: "Excuse me, where is the bathroom?", pos: .phrase),
            phrase("不好意思，打扰一下。", "Bù hǎoyìsi, dǎrǎo yīxià.", "Sorry to bother you.",
                   scenario: .greetings, emoji: "😅", formality: .polite,
                   breakdown: [w("不好意思","bù hǎoyìsi","excuse me/sorry"), w("打扰","dǎrǎo","disturb"), w("一下","yīxià","a moment")],
                   note: "不好意思 is softer than 对不起 — use when mildly interrupting someone."),
            phrase("谢谢你的帮助！", "Xièxie nǐ de bāngzhù!", "Thank you for your help!",
                   scenario: .greetings, emoji: "🙏", formality: .polite,
                   breakdown: [w("谢谢","xièxie","thank you"), w("你的","nǐ de","your"), w("帮助","bāngzhù","help")]),
        ])

        return LearningTopic(slug: "greetings", title: "Greetings", subtitle: "Say hello and introduce yourself",
                             category: .dailyLife, lessons: [lesson1, lesson2, lesson3, lesson4, lesson5, lesson6],
                             estimatedMinutes: 20, sfSymbol: "hand.wave.fill", emoji: "👋", hanzi: "你",
                             freeAccess: true)
    }

    private func homeObjects() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Furniture", cards: [
            vocab("桌子", "zhuōzi", "table", sfSymbol: "table.furniture", emoji: "🪑",
                  ex: "桌子上有一本书。", exPinyin: "Zhuōzi shàng yǒu yī běn shū.", exMeaning: "There is a book on the table.", tags: ["HSK1"]),
            vocab("椅子", "yǐzi", "chair", sfSymbol: "chair", emoji: "🪑",
                  ex: "请坐椅子。", exPinyin: "Qǐng zuò yǐzi.", exMeaning: "Please sit on the chair.", tags: ["HSK1"]),
            vocab("床", "chuáng", "bed", sfSymbol: "bed.double.fill", emoji: "🛏️",
                  ex: "我的床很舒服。", exPinyin: "Wǒ de chuáng hěn shūfu.", exMeaning: "My bed is very comfortable."),
            vocab("沙发", "shāfā", "sofa", sfSymbol: "sofa.fill", emoji: "🛋️",
                  ex: "爸爸坐在沙发上。", exPinyin: "Bàba zuò zài shāfā shàng.", exMeaning: "Dad is sitting on the sofa."),
            vocab("门", "mén", "door", traditional: "門", sfSymbol: "door.left.hand.closed", emoji: "🚪",
                  ex: "请关门。", exPinyin: "Qǐng guān mén.", exMeaning: "Please close the door.", tags: ["HSK2"]),
        ])
        let lesson2 = Lesson(order: 2, title: "Appliances", cards: [
            vocab("电视", "diànshì", "television", traditional: "電視", sfSymbol: "tv.fill", emoji: "📺",
                  ex: "我喜欢看电视。", exPinyin: "Wǒ xǐhuān kàn diànshì.", exMeaning: "I like watching TV.", tags: ["HSK1"]),
            vocab("冰箱", "bīngxiāng", "refrigerator", sfSymbol: "refrigerator", emoji: "🧊",
                  ex: "冰箱里有牛奶。", exPinyin: "Bīngxiāng lǐ yǒu niúnǎi.", exMeaning: "There is milk in the fridge.", tags: ["HSK2"]),
            vocab("电脑", "diànnǎo", "computer", traditional: "電腦", sfSymbol: "desktopcomputer", emoji: "💻",
                  ex: "我用电脑工作。", exPinyin: "Wǒ yòng diànnǎo gōngzuò.", exMeaning: "I use a computer for work.", tags: ["HSK1"]),
            vocab("手机", "shǒujī", "mobile phone", traditional: "手機", sfSymbol: "iphone", emoji: "📱",
                  ex: "我的手机在哪里？", exPinyin: "Wǒ de shǒujī zài nǎlǐ?", exMeaning: "Where is my phone?", tags: ["HSK2"]),
            vocab("灯", "dēng", "lamp / light", traditional: "燈", sfSymbol: "lightbulb.fill", emoji: "💡",
                  ex: "请开灯。", exPinyin: "Qǐng kāi dēng.", exMeaning: "Please turn on the light.", tags: ["HSK3"]),
        ])
        return LearningTopic(slug: "home-objects", title: "Home & Appliances", subtitle: "Furniture, electronics and everyday objects",
                             category: .dailyLife, lessons: [lesson1, lesson2],
                             estimatedMinutes: 10, sfSymbol: "house.fill", emoji: "🏠", hanzi: "家")
    }

    private func dailyRoutine() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Morning & Night", cards: [
            vocab("起床", "qǐchuáng", "get up / wake up", sfSymbol: "alarm.fill", emoji: "⏰",
                  ex: "我每天七点起床。", exPinyin: "Wǒ měi tiān qī diǎn qǐchuáng.", exMeaning: "I get up at 7 every day.", pos: .verb, tags: ["HSK2"]),
            vocab("睡觉", "shuìjiào", "sleep", traditional: "睡覺", sfSymbol: "moon.fill", emoji: "😴",
                  ex: "我十一点睡觉。", exPinyin: "Wǒ shíyī diǎn shuìjiào.", exMeaning: "I sleep at 11.", pos: .verb, tags: ["HSK1"]),
            vocab("吃饭", "chīfàn", "eat a meal", sfSymbol: "fork.knife", emoji: "🍽️",
                  ex: "我们一起吃饭吧。", exPinyin: "Wǒmen yīqǐ chīfàn ba.", exMeaning: "Let's eat together.", pos: .verb, tags: ["HSK1"]),
            vocab("上班", "shàngbān", "go to work", sfSymbol: "briefcase.fill", emoji: "💼",
                  ex: "爸爸每天八点上班。", exPinyin: "Bàba měi tiān bā diǎn shàngbān.", exMeaning: "Dad goes to work at 8 every day.", pos: .verb, tags: ["HSK2"]),
            vocab("休息", "xiūxi", "rest", sfSymbol: "zzz", emoji: "😌",
                  ex: "你需要好好休息。", exPinyin: "Nǐ xūyào hǎohǎo xiūxi.", exMeaning: "You need to rest well.", pos: .verb, tags: ["HSK2"]),
        ])
        return LearningTopic(slug: "daily-routine", title: "Daily Routine", subtitle: "Morning to night — daily actions",
                             category: .dailyLife, lessons: [lesson1],
                             estimatedMinutes: 6, sfSymbol: "clock.fill", emoji: "⏰", hanzi: "日")
    }

    // MARK: - People & Family

    private func familyMembers() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Immediate Family", cards: [
            vocab("爸爸", "bàba", "dad / father", sfSymbol: "person.fill", emoji: "👨",
                  ex: "我爸爸是医生。", exPinyin: "Wǒ bàba shì yīshēng.", exMeaning: "My dad is a doctor.", tags: ["HSK1"]),
            vocab("妈妈", "māma", "mom / mother", traditional: "媽媽", sfSymbol: "person.fill", emoji: "👩",
                  ex: "妈妈做的饭很好吃。", exPinyin: "Māma zuò de fàn hěn hǎochī.", exMeaning: "Mom's cooking is delicious.", tags: ["HSK1"]),
            vocab("哥哥", "gēge", "older brother", sfSymbol: "person.fill", emoji: "👦",
                  ex: "我哥哥比我高。", exPinyin: "Wǒ gēge bǐ wǒ gāo.", exMeaning: "My older brother is taller than me.", tags: ["HSK2"]),
            vocab("姐姐", "jiějie", "older sister", sfSymbol: "person.fill", emoji: "👧",
                  ex: "我姐姐在北京工作。", exPinyin: "Wǒ jiějie zài Běijīng gōngzuò.", exMeaning: "My older sister works in Beijing.", tags: ["HSK2"]),
            vocab("弟弟", "dìdi", "younger brother", sfSymbol: "person.fill", emoji: "👦",
                  ex: "弟弟今年十岁。", exPinyin: "Dìdi jīnnián shí suì.", exMeaning: "My younger brother is 10 years old.", tags: ["HSK2"]),
            vocab("妹妹", "mèimei", "younger sister", sfSymbol: "person.fill", emoji: "👧",
                  ex: "妹妹喜欢唱歌。", exPinyin: "Mèimei xǐhuān chànggē.", exMeaning: "My younger sister likes to sing.", tags: ["HSK2"]),
        ])
        let lesson2 = Lesson(order: 2, title: "Extended Family", cards: [
            vocab("儿子", "érzi", "son", traditional: "兒子", sfSymbol: "person.fill", emoji: "👦",
                  ex: "他们有一个儿子。", exPinyin: "Tāmen yǒu yī gè érzi.", exMeaning: "They have one son.", tags: ["HSK1"]),
            vocab("女儿", "nǚ'ér", "daughter", traditional: "女兒", sfSymbol: "person.fill", emoji: "👧",
                  ex: "她的女儿很可爱。", exPinyin: "Tā de nǚ'ér hěn kě'ài.", exMeaning: "Her daughter is very cute."),
            vocab("丈夫", "zhàngfu", "husband", sfSymbol: "person.fill", emoji: "🤵",
                  ex: "她丈夫是老师。", exPinyin: "Tā zhàngfu shì lǎoshī.", exMeaning: "Her husband is a teacher.", tags: ["HSK2"]),
            vocab("妻子", "qīzi", "wife", sfSymbol: "person.fill", emoji: "👰",
                  ex: "他妻子很漂亮。", exPinyin: "Tā qīzi hěn piàoliang.", exMeaning: "His wife is very beautiful.", tags: ["HSK2"]),
            phrase("你有兄弟姐妹吗？", "Nǐ yǒu xiōngdì jiěmèi ma?", "Do you have siblings?",
                   scenario: .greetings, emoji: "👨‍👩‍👧‍👦",
                   breakdown: [w("你","nǐ","you"), w("有","yǒu","have"), w("兄弟姐妹","xiōngdì jiěmèi","siblings"), w("吗","ma","?")]),
        ])
        return LearningTopic(slug: "family", title: "Family Members", subtitle: "Parents, siblings and relatives",
                             category: .people, lessons: [lesson1, lesson2],
                             estimatedMinutes: 10, sfSymbol: "person.3.fill", emoji: "👨‍👩‍👧‍👦", hanzi: "家")
    }

    private func describingPeople() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Appearance & Character", cards: [
            vocab("高", "gāo", "tall / high", sfSymbol: "arrow.up", emoji: "📏",
                  ex: "他很高。", exPinyin: "Tā hěn gāo.", exMeaning: "He is very tall.", pos: .adjective, tags: ["HSK2"]),
            vocab("漂亮", "piàoliang", "beautiful / pretty", sfSymbol: "sparkles", emoji: "✨",
                  ex: "你今天很漂亮。", exPinyin: "Nǐ jīntiān hěn piàoliang.", exMeaning: "You look beautiful today.", pos: .adjective, tags: ["HSK1"]),
            vocab("聪明", "cōngming", "clever / smart", traditional: "聰明", sfSymbol: "brain.head.profile", emoji: "🧠",
                  ex: "这个孩子很聪明。", exPinyin: "Zhège háizi hěn cōngming.", exMeaning: "This child is very smart.", pos: .adjective, tags: ["HSK3"]),
            vocab("年轻", "niánqīng", "young", traditional: "年輕", sfSymbol: "figure.run", emoji: "🧑",
                  ex: "她看起来很年轻。", exPinyin: "Tā kàn qǐlái hěn niánqīng.", exMeaning: "She looks very young.", pos: .adjective),
            vocab("岁", "suì", "years old", traditional: "歲", sfSymbol: "number.circle", emoji: "🎂",
                  ex: "你多大了？我二十岁。", exPinyin: "Nǐ duō dà le? Wǒ èrshí suì.", exMeaning: "How old are you? I'm 20.", pos: .measure, tags: ["HSK1"]),
        ])
        return LearningTopic(slug: "describing-people", title: "Describing People", subtitle: "Appearance, age and personality",
                             category: .people, lessons: [lesson1],
                             estimatedMinutes: 6, sfSymbol: "person.crop.circle.badge.checkmark", emoji: "🪞", hanzi: "人")
    }

    // MARK: - Food & Drink

    private func restaurant() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "At the Restaurant", cards: [
            vocab("菜单", "càidān", "menu", traditional: "菜單", sfSymbol: "menucard.fill", emoji: "📋",
                  ex: "服务员，给我菜单。", exPinyin: "Fúwùyuán, gěi wǒ càidān.", exMeaning: "Waiter, give me the menu.", tags: ["HSK3"]),
            vocab("服务员", "fúwùyuán", "waiter / waitress", traditional: "服務員", sfSymbol: "person.crop.rectangle", emoji: "🧑‍🍳",
                  ex: "服务员来了。", exPinyin: "Fúwùyuán lái le.", exMeaning: "The waiter has come.", tags: ["HSK2"]),
            vocab("好吃", "hǎochī", "delicious", sfSymbol: "hand.thumbsup.fill", emoji: "😋",
                  ex: "这个菜很好吃！", exPinyin: "Zhège cài hěn hǎochī!", exMeaning: "This dish is delicious!", pos: .adjective, tags: ["HSK2"]),
            phrase("我要点菜。", "Wǒ yào diǎn cài.", "I'd like to order.",
                   scenario: .restaurant, emoji: "🍽️",
                   breakdown: [w("我","wǒ","I"), w("要","yào","want"), w("点","diǎn","order"), w("菜","cài","dishes")]),
            phrase("买单！", "Mǎi dān!", "Check, please!",
                   scenario: .restaurant, emoji: "🧾", formality: .casual,
                   breakdown: [w("买单","mǎi dān","pay the bill")],
                   note: "Also heard as 结账 (jiézhàng) in northern China."),
        ])
        let lesson2 = Lesson(order: 2, title: "Ordering & Preferences", cards: [
            phrase("有没有素食？", "Yǒu méiyǒu sùshí?", "Do you have vegetarian options?",
                   scenario: .restaurant, emoji: "🥗",
                   breakdown: [w("有没有","yǒu méiyǒu","do you have"), w("素食","sùshí","vegetarian food")]),
            phrase("能给我筷子吗？", "Néng gěi wǒ kuàizi ma?", "Can you give me chopsticks?",
                   scenario: .restaurant, emoji: "🥢",
                   breakdown: [w("能","néng","can"), w("给","gěi","give"), w("我","wǒ","me"), w("筷子","kuàizi","chopsticks"), w("吗","ma","?")]),
            phrase("这个怎么做的？", "Zhège zěnme zuò de?", "How is this made?",
                   scenario: .restaurant, emoji: "👨‍🍳",
                   breakdown: [w("这个","zhège","this"), w("怎么","zěnme","how"), w("做的","zuò de","made")]),
            vocab("辣", "là", "spicy", sfSymbol: "flame.fill", emoji: "🌶️",
                  ex: "我不能吃辣。", exPinyin: "Wǒ bù néng chī là.", exMeaning: "I can't eat spicy food.", pos: .adjective),
            vocab("饮料", "yǐnliào", "drink / beverage", sfSymbol: "cup.and.saucer.fill", emoji: "🥤",
                  ex: "你要什么饮料？", exPinyin: "Nǐ yào shénme yǐnliào?", exMeaning: "What would you like to drink?"),
        ])
        return LearningTopic(slug: "restaurant", title: "Restaurant", subtitle: "Order food, ask for the bill",
                             category: .food, lessons: [lesson1, lesson2],
                             estimatedMinutes: 10, sfSymbol: "fork.knife.circle.fill", emoji: "🍜", hanzi: "食")
    }

    private func foodIngredients() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Staples & Proteins", cards: [
            vocab("米饭", "mǐfàn", "cooked rice", sfSymbol: "takeoutbag.and.cup.and.straw.fill", emoji: "🍚",
                  ex: "我想要一碗米饭。", exPinyin: "Wǒ xiǎng yào yī wǎn mǐfàn.", exMeaning: "I'd like a bowl of rice.", tags: ["HSK1"]),
            vocab("面条", "miàntiáo", "noodles", traditional: "麵條", sfSymbol: "fork.knife", emoji: "🍜",
                  ex: "面条很好吃。", exPinyin: "Miàntiáo hěn hǎochī.", exMeaning: "The noodles are delicious.", tags: ["HSK2"]),
            vocab("鸡蛋", "jīdàn", "egg", traditional: "雞蛋", sfSymbol: "oval.fill", emoji: "🥚",
                  ex: "早饭我吃了两个鸡蛋。", exPinyin: "Zǎofàn wǒ chī le liǎng gè jīdàn.", exMeaning: "I ate two eggs for breakfast.", tags: ["HSK2"]),
            vocab("鱼", "yú", "fish", traditional: "魚", sfSymbol: "fish.fill", emoji: "🐟",
                  ex: "我不喜欢吃鱼。", exPinyin: "Wǒ bù xǐhuān chī yú.", exMeaning: "I don't like eating fish.", tags: ["HSK2"]),
            vocab("蔬菜", "shūcài", "vegetables", sfSymbol: "leaf.fill", emoji: "🥦",
                  ex: "多吃蔬菜对身体好。", exPinyin: "Duō chī shūcài duì shēntǐ hǎo.", exMeaning: "Eating more vegetables is good for health."),
        ])
        let lesson2 = Lesson(order: 2, title: "Fruits & Drinks", cards: [
            vocab("苹果", "píngguǒ", "apple", traditional: "蘋果", sfSymbol: "apple.logo", emoji: "🍎",
                  ex: "我每天吃一个苹果。", exPinyin: "Wǒ měi tiān chī yī gè píngguǒ.", exMeaning: "I eat one apple every day.", tags: ["HSK1"]),
            vocab("香蕉", "xiāngjiāo", "banana", sfSymbol: "camera.macro", emoji: "🍌",
                  ex: "猴子喜欢吃香蕉。", exPinyin: "Hóuzi xǐhuān chī xiāngjiāo.", exMeaning: "Monkeys like to eat bananas."),
            vocab("茶", "chá", "tea", sfSymbol: "cup.and.saucer.fill", emoji: "🍵",
                  ex: "我喜欢喝绿茶。", exPinyin: "Wǒ xǐhuān hē lǜchá.", exMeaning: "I like drinking green tea.", tags: ["HSK1"]),
            vocab("牛奶", "niúnǎi", "milk", sfSymbol: "drop.fill", emoji: "🥛",
                  ex: "孩子每天喝牛奶。", exPinyin: "Háizi měi tiān hē niúnǎi.", exMeaning: "Children drink milk every day.", tags: ["HSK2"]),
            vocab("水", "shuǐ", "water", sfSymbol: "drop.fill", emoji: "💧",
                  ex: "多喝水对身体好。", exPinyin: "Duō hē shuǐ duì shēntǐ hǎo.", exMeaning: "Drinking more water is good for health.", tags: ["HSK1"]),
        ])
        return LearningTopic(slug: "food-ingredients", title: "Food & Ingredients", subtitle: "Common foods, drinks and ingredients",
                             category: .food, lessons: [lesson1, lesson2],
                             estimatedMinutes: 10, sfSymbol: "cart.fill", emoji: "🥘", hanzi: "吃")
    }

    private func tastesPreferences() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Tastes & Opinions", cards: [
            vocab("甜", "tián", "sweet", sfSymbol: "sparkles", emoji: "🍬",
                  ex: "这个蛋糕很甜。", exPinyin: "Zhège dàngāo hěn tián.", exMeaning: "This cake is very sweet.", pos: .adjective),
            vocab("咸", "xián", "salty", sfSymbol: "drop.halffull", emoji: "🧂",
                  ex: "这个汤太咸了。", exPinyin: "Zhège tāng tài xián le.", exMeaning: "This soup is too salty.", pos: .adjective),
            vocab("酸", "suān", "sour", sfSymbol: "circle.slash", emoji: "🍋",
                  ex: "柠檬很酸。", exPinyin: "Níngméng hěn suān.", exMeaning: "Lemons are very sour.", pos: .adjective),
            phrase("我不喜欢吃辣的。", "Wǒ bù xǐhuān chī là de.", "I don't like spicy food.",
                   scenario: .restaurant, emoji: "🌶️",
                   breakdown: [w("我","wǒ","I"), w("不喜欢","bù xǐhuān","don't like"), w("吃","chī","eat"), w("辣的","là de","spicy (things)")]),
            phrase("这个很好吃！", "Zhège hěn hǎochī!", "This is delicious!",
                   scenario: .restaurant, emoji: "😋", formality: .casual,
                   breakdown: [w("这个","zhège","this"), w("很","hěn","very"), w("好吃","hǎochī","delicious")]),
        ])
        return LearningTopic(slug: "tastes", title: "Tastes & Preferences", subtitle: "Express what you like and dislike",
                             category: .food, lessons: [lesson1],
                             estimatedMinutes: 6, sfSymbol: "hand.thumbsup.fill", emoji: "👅", hanzi: "味")
    }

    // MARK: - Travel & Places

    private func gettingAround() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Transport", cards: [
            vocab("出租车", "chūzūchē", "taxi", traditional: "出租車", sfSymbol: "car.fill", emoji: "🚕",
                  ex: "我要坐出租车去机场。", exPinyin: "Wǒ yào zuò chūzūchē qù jīchǎng.", exMeaning: "I want to take a taxi to the airport.", tags: ["HSK1"]),
            vocab("地铁", "dìtiě", "subway / metro", traditional: "地鐵", sfSymbol: "tram.fill", emoji: "🚇",
                  ex: "地铁比出租车快。", exPinyin: "Dìtiě bǐ chūzūchē kuài.", exMeaning: "The subway is faster than a taxi."),
            vocab("飞机", "fēijī", "airplane", traditional: "飛機", sfSymbol: "airplane", emoji: "✈️",
                  ex: "我坐飞机去北京。", exPinyin: "Wǒ zuò fēijī qù Běijīng.", exMeaning: "I'm flying to Beijing.", tags: ["HSK2"]),
            vocab("机场", "jīchǎng", "airport", traditional: "機場", sfSymbol: "airplane.arrival", emoji: "🛫",
                  ex: "机场在哪里？", exPinyin: "Jīchǎng zài nǎlǐ?", exMeaning: "Where is the airport?", tags: ["HSK2"]),
            phrase("请送我去机场。", "Qǐng sòng wǒ qù jīchǎng.", "Please take me to the airport.",
                   scenario: .transport, emoji: "🚕",
                   breakdown: [w("请","qǐng","please"), w("送","sòng","take/send"), w("我","wǒ","me"), w("去","qù","to"), w("机场","jīchǎng","airport")]),
        ])
        return LearningTopic(slug: "getting-around", title: "Getting Around", subtitle: "Taxis, subway, and airports",
                             category: .travel, lessons: [lesson1],
                             estimatedMinutes: 8, sfSymbol: "airplane", emoji: "✈️", hanzi: "路")
    }

    private func askingDirections() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Directions", cards: [
            vocab("左边", "zuǒbiān", "left side", traditional: "左邊", sfSymbol: "arrow.left", emoji: "⬅️",
                  ex: "医院在左边。", exPinyin: "Yīyuàn zài zuǒbiān.", exMeaning: "The hospital is on the left.", tags: ["HSK2"]),
            vocab("右边", "yòubiān", "right side", traditional: "右邊", sfSymbol: "arrow.right", emoji: "➡️",
                  ex: "学校在右边。", exPinyin: "Xuéxiào zài yòubiān.", exMeaning: "The school is on the right.", tags: ["HSK2"]),
            vocab("前面", "qiánmiàn", "in front / ahead", sfSymbol: "arrow.up", emoji: "⬆️",
                  ex: "银行在前面。", exPinyin: "Yínháng zài qiánmiàn.", exMeaning: "The bank is ahead."),
            vocab("附近", "fùjìn", "nearby / close", sfSymbol: "mappin.circle.fill", emoji: "📍",
                  ex: "附近有超市吗？", exPinyin: "Fùjìn yǒu chāoshì ma?", exMeaning: "Is there a supermarket nearby?", tags: ["HSK3"]),
            phrase("请问，地铁站在哪里？", "Qǐngwèn, dìtiě zhàn zài nǎlǐ?", "Excuse me, where is the subway station?",
                   scenario: .directions, emoji: "🗺️",
                   breakdown: [w("请问","qǐngwèn","excuse me"), w("地铁站","dìtiě zhàn","subway station"), w("在","zài","is at"), w("哪里","nǎlǐ","where")]),
        ])
        return LearningTopic(slug: "directions", title: "Asking Directions", subtitle: "Left, right, nearby — find your way",
                             category: .travel, lessons: [lesson1],
                             estimatedMinutes: 7, sfSymbol: "map.fill", emoji: "🗺️", hanzi: "方")
    }

    private func atTheHotel() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Hotel Essentials", cards: [
            vocab("宾馆", "bīnguǎn", "hotel", traditional: "賓館", sfSymbol: "building.2.fill", emoji: "🏨",
                  ex: "这个宾馆很好。", exPinyin: "Zhège bīnguǎn hěn hǎo.", exMeaning: "This hotel is very good.", tags: ["HSK2"]),
            vocab("房间", "fángjiān", "room", traditional: "房間", sfSymbol: "door.left.hand.open", emoji: "🛏️",
                  ex: "我的房间号是305。", exPinyin: "Wǒ de fángjiān hào shì sānlíngwǔ.", exMeaning: "My room number is 305.", tags: ["HSK2"]),
            vocab("护照", "hùzhào", "passport", traditional: "護照", sfSymbol: "doc.fill", emoji: "🛂",
                  ex: "请出示您的护照。", exPinyin: "Qǐng chūshì nín de hùzhào.", exMeaning: "Please show your passport.", tags: ["HSK3"]),
            phrase("我要办理入住。", "Wǒ yào bànlǐ rùzhù.", "I'd like to check in.",
                   scenario: .hotel, emoji: "🏨",
                   breakdown: [w("我","wǒ","I"), w("要","yào","want"), w("办理","bànlǐ","handle/process"), w("入住","rùzhù","check in")]),
            phrase("几点退房？", "Jǐ diǎn tuì fáng?", "What time is check-out?",
                   scenario: .hotel, emoji: "🕐",
                   breakdown: [w("几点","jǐ diǎn","what time"), w("退房","tuì fáng","check out")]),
        ])
        return LearningTopic(slug: "hotel", title: "At the Hotel", subtitle: "Check in, rooms and hotel services",
                             category: .travel, lessons: [lesson1],
                             estimatedMinutes: 7, sfSymbol: "building.2.fill", emoji: "🏨", hanzi: "住")
    }

    // MARK: - Shopping

    private func shopping() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Shopping Basics", cards: [
            vocab("贵", "guì", "expensive", traditional: "貴", sfSymbol: "dollarsign.circle.fill", emoji: "💸",
                  ex: "这个太贵了！", exPinyin: "Zhège tài guì le!", exMeaning: "This is too expensive!", pos: .adjective, tags: ["HSK2"]),
            vocab("便宜", "piányí", "cheap / affordable", sfSymbol: "tag.fill", emoji: "🏷️",
                  ex: "这件衣服很便宜。", exPinyin: "Zhè jiàn yīfu hěn piányí.", exMeaning: "This piece of clothing is cheap.", pos: .adjective, tags: ["HSK2"]),
            vocab("打折", "dǎzhé", "discount / on sale", sfSymbol: "percent", emoji: "🔖",
                  ex: "这个商店打八折。", exPinyin: "Zhège shāngdiàn dǎ bā zhé.", exMeaning: "This store has a 20% discount.", pos: .verb),
            phrase("这个多少钱？", "Zhège duōshǎo qián?", "How much is this?",
                   scenario: .shopping, emoji: "💰",
                   breakdown: [w("这个","zhège","this"), w("多少","duōshǎo","how much"), w("钱","qián","money")]),
            phrase("能便宜一点吗？", "Néng piányí yīdiǎn ma?", "Can you make it a bit cheaper?",
                   scenario: .shopping, emoji: "🙏",
                   breakdown: [w("能","néng","can"), w("便宜","piányí","cheap"), w("一点","yīdiǎn","a bit"), w("吗","ma","?")]),
        ])
        let lesson2 = Lesson(order: 2, title: "Paying & Sizes", cards: [
            vocab("现金", "xiànjīn", "cash", sfSymbol: "banknote.fill", emoji: "💵",
                  ex: "你用现金还是刷卡？", exPinyin: "Nǐ yòng xiànjīn háishi shuā kǎ?", exMeaning: "Cash or card?"),
            vocab("元", "yuán", "yuan (currency)", sfSymbol: "chineseyuansign.circle.fill", emoji: "💴",
                  ex: "这个五十元。", exPinyin: "Zhège wǔshí yuán.", exMeaning: "This costs 50 yuan.", pos: .measure, tags: ["HSK2"]),
            phrase("我能试穿吗？", "Wǒ néng shì chuān ma?", "Can I try it on?",
                   scenario: .shopping, emoji: "👗",
                   breakdown: [w("我","wǒ","I"), w("能","néng","can"), w("试穿","shì chuān","try on"), w("吗","ma","?")]),
            phrase("有没有大一点的？", "Yǒu méiyǒu dà yīdiǎn de?", "Do you have a bigger size?",
                   scenario: .shopping, emoji: "📏",
                   breakdown: [w("有没有","yǒu méiyǒu","do you have"), w("大一点","dà yīdiǎn","bigger"), w("的","de","one")]),
        ])
        return LearningTopic(slug: "shopping", title: "Shopping", subtitle: "Prices, bargaining and payment",
                             category: .commerce, lessons: [lesson1, lesson2],
                             estimatedMinutes: 10, sfSymbol: "cart.fill", emoji: "🛍️", hanzi: "买")
    }

    private func colorsClothing() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Colors", cards: [
            vocab("红", "hóng", "red", traditional: "紅", sfSymbol: "circle.fill", emoji: "🔴",
                  ex: "我喜欢红色。", exPinyin: "Wǒ xǐhuān hóngsè.", exMeaning: "I like the color red.", pos: .adjective, tags: ["HSK2"]),
            vocab("黄", "huáng", "yellow", traditional: "黃", sfSymbol: "circle.fill", emoji: "🟡",
                  ex: "香蕉是黄色的。", exPinyin: "Xiāngjiāo shì huángsè de.", exMeaning: "Bananas are yellow.", pos: .adjective, tags: ["HSK2"]),
            vocab("绿", "lǜ", "green", traditional: "綠", sfSymbol: "circle.fill", emoji: "🟢",
                  ex: "这棵树是绿色的。", exPinyin: "Zhè kē shù shì lǜsè de.", exMeaning: "This tree is green.", pos: .adjective, tags: ["HSK3"]),
            vocab("黑", "hēi", "black", sfSymbol: "circle.fill", emoji: "⚫",
                  ex: "我喜欢穿黑色衣服。", exPinyin: "Wǒ xǐhuān chuān hēisè yīfu.", exMeaning: "I like wearing black clothes.", pos: .adjective, tags: ["HSK2"]),
            vocab("白", "bái", "white", sfSymbol: "circle", emoji: "⚪",
                  ex: "她穿了一件白色的裙子。", exPinyin: "Tā chuān le yī jiàn báisè de qúnzi.", exMeaning: "She wore a white dress.", pos: .adjective, tags: ["HSK2"]),
        ])
        let lesson2 = Lesson(order: 2, title: "Clothing", cards: [
            vocab("衣服", "yīfu", "clothes", sfSymbol: "tshirt.fill", emoji: "👕",
                  ex: "这件衣服多少钱？", exPinyin: "Zhè jiàn yīfu duōshǎo qián?", exMeaning: "How much is this piece of clothing?", tags: ["HSK2"]),
            vocab("鞋", "xié", "shoes", sfSymbol: "shoeprints.fill", emoji: "👟",
                  ex: "我要买一双鞋。", exPinyin: "Wǒ yào mǎi yī shuāng xié.", exMeaning: "I want to buy a pair of shoes."),
            vocab("穿", "chuān", "to wear", sfSymbol: "tshirt", emoji: "👔",
                  ex: "今天冷，多穿衣服。", exPinyin: "Jīntiān lěng, duō chuān yīfu.", exMeaning: "It's cold today, wear more clothes.", pos: .verb, tags: ["HSK2"]),
        ])
        return LearningTopic(slug: "colors-clothing", title: "Colors & Clothing", subtitle: "Colors and fashion vocabulary",
                             category: .commerce, lessons: [lesson1, lesson2],
                             estimatedMinutes: 8, sfSymbol: "tshirt.fill", emoji: "👗", hanzi: "衣")
    }

    // MARK: - Nature & Time

    private func weatherSeasons() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Weather", cards: [
            vocab("天气", "tiānqì", "weather", traditional: "天氣", sfSymbol: "cloud.sun.fill", emoji: "🌤️",
                  ex: "今天天气怎么样？", exPinyin: "Jīntiān tiānqì zěnmeyàng?", exMeaning: "What's the weather like today?", tags: ["HSK1"]),
            vocab("热", "rè", "hot", traditional: "熱", sfSymbol: "thermometer.sun.fill", emoji: "🌡️",
                  ex: "夏天很热。", exPinyin: "Xiàtiān hěn rè.", exMeaning: "Summer is very hot.", pos: .adjective, tags: ["HSK1"]),
            vocab("冷", "lěng", "cold", sfSymbol: "thermometer.snowflake", emoji: "🥶",
                  ex: "冬天很冷。", exPinyin: "Dōngtiān hěn lěng.", exMeaning: "Winter is very cold.", pos: .adjective, tags: ["HSK1"]),
            vocab("下雨", "xià yǔ", "to rain", sfSymbol: "cloud.rain.fill", emoji: "🌧️",
                  ex: "今天下雨，带伞。", exPinyin: "Jīntiān xià yǔ, dài sǎn.", exMeaning: "It's raining today, bring an umbrella.", pos: .verb),
            vocab("下雪", "xià xuě", "to snow", sfSymbol: "cloud.snow.fill", emoji: "❄️",
                  ex: "北方冬天会下雪。", exPinyin: "Běifāng dōngtiān huì xià xuě.", exMeaning: "It snows in the north in winter.", pos: .verb, tags: ["HSK2"]),
        ])
        let lesson2 = Lesson(order: 2, title: "Seasons", cards: [
            vocab("春天", "chūntiān", "spring", sfSymbol: "leaf", emoji: "🌸",
                  ex: "春天花都开了。", exPinyin: "Chūntiān huā dōu kāi le.", exMeaning: "All the flowers bloom in spring."),
            vocab("夏天", "xiàtiān", "summer", sfSymbol: "sun.max.fill", emoji: "☀️",
                  ex: "夏天我喜欢游泳。", exPinyin: "Xiàtiān wǒ xǐhuān yóuyǒng.", exMeaning: "I like swimming in summer."),
            vocab("秋天", "qiūtiān", "autumn / fall", sfSymbol: "leaf.fill", emoji: "🍂",
                  ex: "秋天天气很好。", exPinyin: "Qiūtiān tiānqì hěn hǎo.", exMeaning: "The weather is great in autumn."),
            vocab("冬天", "dōngtiān", "winter", sfSymbol: "snowflake", emoji: "☃️",
                  ex: "冬天我喜欢喝热茶。", exPinyin: "Dōngtiān wǒ xǐhuān hē rè chá.", exMeaning: "I like drinking hot tea in winter."),
        ])
        return LearningTopic(slug: "weather-seasons", title: "Weather & Seasons", subtitle: "Hot, cold, rain and the four seasons",
                             category: .nature, lessons: [lesson1, lesson2],
                             estimatedMinutes: 9, sfSymbol: "cloud.sun.fill", emoji: "🌤️", hanzi: "天")
    }

    private func timeCalendar() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Time & Days", cards: [
            vocab("今天", "jīntiān", "today", sfSymbol: "calendar.circle.fill", emoji: "📅",
                  ex: "今天几号？", exPinyin: "Jīntiān jǐ hào?", exMeaning: "What date is it today?", tags: ["HSK1"]),
            vocab("明天", "míngtiān", "tomorrow", sfSymbol: "arrow.right.circle.fill", emoji: "📆",
                  ex: "明天见！", exPinyin: "Míngtiān jiàn!", exMeaning: "See you tomorrow!", tags: ["HSK1"]),
            vocab("昨天", "zuótiān", "yesterday", sfSymbol: "arrow.left.circle.fill", emoji: "⏮️",
                  ex: "昨天我去了商店。", exPinyin: "Zuótiān wǒ qù le shāngdiàn.", exMeaning: "Yesterday I went to the store.", tags: ["HSK1"]),
            vocab("星期", "xīngqī", "week / weekday", sfSymbol: "calendar", emoji: "🗓️",
                  ex: "这个星期我很忙。", exPinyin: "Zhège xīngqī wǒ hěn máng.", exMeaning: "I'm very busy this week.", tags: ["HSK1"]),
            vocab("几点", "jǐ diǎn", "what time", sfSymbol: "clock.fill", emoji: "🕐",
                  ex: "现在几点了？", exPinyin: "Xiànzài jǐ diǎn le?", exMeaning: "What time is it now?", pos: .phrase, tags: ["HSK1"]),
        ])
        return LearningTopic(slug: "time-calendar", title: "Time & Calendar", subtitle: "Days, weeks and telling the time",
                             category: .nature, lessons: [lesson1],
                             estimatedMinutes: 6, sfSymbol: "calendar", emoji: "📅", hanzi: "时")
    }

    // MARK: - Numbers

    private func numbersCountingSystem() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Basic Numbers", cards: [
            vocab("一", "yī", "one", sfSymbol: "1.circle.fill", emoji: "1️⃣",
                  ex: "我有一个苹果。", exPinyin: "Wǒ yǒu yī gè píngguǒ.", exMeaning: "I have one apple.", pos: .measure, tags: ["HSK1"]),
            vocab("两", "liǎng", "two (before measure words)", sfSymbol: "2.circle.fill", emoji: "2️⃣",
                  ex: "我有两个弟弟。", exPinyin: "Wǒ yǒu liǎng gè dìdi.", exMeaning: "I have two younger brothers.", pos: .measure, tags: ["HSK2"]),
            vocab("百", "bǎi", "hundred", sfSymbol: "100.circle", emoji: "💯",
                  ex: "这本书一百元。", exPinyin: "Zhè běn shū yī bǎi yuán.", exMeaning: "This book costs 100 yuan.", pos: .measure, tags: ["HSK2"]),
            vocab("万", "wàn", "ten thousand", sfSymbol: "infinity.circle", emoji: "🔢",
                  ex: "北京有两千万人。", exPinyin: "Běijīng yǒu liǎng qiān wàn rén.", exMeaning: "Beijing has 20 million people.", pos: .measure),
        ])
        let lesson2 = Lesson(order: 2, title: "二 vs 两", cards: [
            numCard(.erVsLiang,
                    explanation: "Both 二 (èr) and 两 (liǎng) mean 'two', but they are used in very different situations. Getting this wrong is one of the most common mistakes for learners.",
                    pairs: [
                        pair(correct: "两个苹果", correctPinyin: "liǎng gè píngguǒ",
                             correctNote: "✓ Use 两 before measure words (个, 本, 张...)",
                             wrong: "二个苹果", wrongPinyin: "èr gè píngguǒ", wrongNote: "✗ Never use 二 before measure words"),
                        pair(correct: "第二名", correctPinyin: "dì èr míng",
                             correctNote: "✓ Use 二 in ordinals (第二, 第三...)",
                             wrong: "第两名", wrongPinyin: "dì liǎng míng", wrongNote: "✗ Never use 两 in ordinal numbers"),
                        pair(correct: "二月", correctPinyin: "èr yuè",
                             correctNote: "✓ Use 二 for February (months use 二)",
                             wrong: "两月", wrongPinyin: "liǎng yuè", wrongNote: "✗ Months always use 二, not 两"),
                        pair(correct: "两点", correctPinyin: "liǎng diǎn",
                             correctNote: "✓ Use 两 for 2 o'clock",
                             wrong: "二点", wrongPinyin: "èr diǎn", wrongNote: "✗ For time, use 两, not 二"),
                    ],
                    examples: [
                        ex("一二三四五", "yī èr sān sì wǔ", "1 2 3 4 5", context: "Counting sequence — use 二"),
                        ex("两个人", "liǎng gè rén", "two people", context: "Before measure word 个 — use 两"),
                        ex("二楼", "èr lóu", "2nd floor", context: "Floor numbers — use 二"),
                        ex("两碗饭", "liǎng wǎn fàn", "two bowls of rice", context: "Before measure word 碗 — use 两"),
                    ]),
        ])
        let lesson3 = Lesson(order: 3, title: "Measure Words", cards: [
            numCard(.measureWords,
                    explanation: "Chinese requires a measure word (量词, liàngcí) between a number and a noun. Different nouns use different measure words — there's no direct English equivalent.",
                    examples: [
                        ex("一个苹果", "yī gè píngguǒ", "one apple", context: "个 — general measure word for most objects/people"),
                        ex("一本书", "yī běn shū", "one book", context: "本 — for books, magazines"),
                        ex("一张桌子", "yī zhāng zhuōzi", "one table", context: "张 — for flat surfaces: table, paper, bed"),
                        ex("一件衣服", "yī jiàn yīfu", "one piece of clothing", context: "件 — for clothing items"),
                        ex("一杯水", "yī bēi shuǐ", "one cup of water", context: "杯 — for cups/glasses of liquid"),
                        ex("一碗饭", "yī wǎn fàn", "one bowl of rice", context: "碗 — for bowls of food"),
                    ]),
            vocab("个", "gè", "general measure word", traditional: "個", sfSymbol: "circle.grid.cross.fill", emoji: "🔵",
                  ex: "我要三个苹果。", exPinyin: "Wǒ yào sān gè píngguǒ.", exMeaning: "I want three apples.", pos: .measure, tags: ["HSK1"]),
        ])
        let lesson4 = Lesson(order: 4, title: "Numbers 1–99", cards: [
            vocab("三", "sān", "three", sfSymbol: "3.circle.fill", emoji: "3️⃣",
                  ex: "我有三个苹果。", exPinyin: "Wǒ yǒu sān gè píngguǒ.", exMeaning: "I have three apples.", pos: .measure, tags: ["HSK1"]),
            vocab("四", "sì", "four", sfSymbol: "4.circle.fill", emoji: "4️⃣",
                  ex: "四月是春天。", exPinyin: "Sì yuè shì chūntiān.", exMeaning: "April is spring.", pos: .measure, tags: ["HSK1"]),
            vocab("五", "wǔ", "five", sfSymbol: "5.circle.fill", emoji: "5️⃣",
                  ex: "我们班有五个人。", exPinyin: "Wǒmen bān yǒu wǔ gè rén.", exMeaning: "Our class has five people.", pos: .measure, tags: ["HSK1"]),
            vocab("六", "liù", "six", sfSymbol: "6.circle.fill", emoji: "6️⃣",
                  ex: "他六岁了。", exPinyin: "Tā liù suì le.", exMeaning: "He is six years old.", pos: .measure, tags: ["HSK1"]),
            vocab("七", "qī", "seven", sfSymbol: "7.circle.fill", emoji: "7️⃣",
                  ex: "一周有七天。", exPinyin: "Yī zhōu yǒu qī tiān.", exMeaning: "A week has seven days.", pos: .measure, tags: ["HSK1"]),
            vocab("八", "bā", "eight", sfSymbol: "8.circle.fill", emoji: "8️⃣",
                  ex: "八月很热。", exPinyin: "Bā yuè hěn rè.", exMeaning: "August is very hot.", pos: .measure, tags: ["HSK1"]),
            vocab("九", "jiǔ", "nine", sfSymbol: "9.circle.fill", emoji: "9️⃣",
                  ex: "九月开学了。", exPinyin: "Jiǔ yuè kāixué le.", exMeaning: "School starts in September.", pos: .measure, tags: ["HSK1"]),
            vocab("十", "shí", "ten", sfSymbol: "10.circle.fill", emoji: "🔟",
                  ex: "十分钟以后见。", exPinyin: "Shí fēnzhōng yǐhòu jiàn.", exMeaning: "See you in ten minutes.", pos: .measure, tags: ["HSK1"]),
            numCard(.largeNumbers,
                    explanation: "Teens: 十 + digit. Tens: digit + 十. Combined: digit + 十 + digit.\n\n• 11 = 十一 (shíyī)\n• 20 = 二十 (èrshí)\n• 35 = 三十五 (sānshíwǔ)\n• 99 = 九十九 (jiǔshíjiǔ)\n\nNote: 21–29 use 二十, never 两十.",
                    examples: [
                        ex("十一", "shíyī", "eleven", context: "10 + 1"),
                        ex("二十", "èrshí", "twenty", context: "2 × 10"),
                        ex("三十五", "sānshíwǔ", "thirty-five", context: "3 × 10 + 5"),
                        ex("九十九", "jiǔshíjiǔ", "ninety-nine", context: "9 × 10 + 9"),
                    ]),
        ])

        let lesson5 = Lesson(order: 5, title: "Ordinal Numbers", cards: [
            vocab("第", "dì", "ordinal prefix", sfSymbol: "list.number", emoji: "🥇",
                  ex: "他是第一名。", exPinyin: "Tā shì dì yī míng.", exMeaning: "He is first place.", pos: .particle, tags: ["HSK2"]),
            numCard(.ordinals,
                    explanation: "Add 第 (dì) before any number to make it ordinal. Always use 一二三四五... (not 两) after 第.",
                    pairs: [
                        pair(correct: "第一", correctPinyin: "dì yī",
                             correctNote: "✓ First — 第 + 一",
                             wrong: "第两", wrongPinyin: "dì liǎng", wrongNote: "✗ Never use 两 after 第"),
                        pair(correct: "第三层", correctPinyin: "dì sān céng",
                             correctNote: "✓ 3rd floor — 第 + 三 + 层",
                             wrong: "三第层", wrongPinyin: "sān dì céng", wrongNote: "✗ 第 always comes first"),
                    ],
                    examples: [
                        ex("第一名", "dì yī míng", "1st place", context: "Rankings, competitions"),
                        ex("第二层", "dì èr céng", "2nd floor", context: "Building floors"),
                        ex("第三次", "dì sān cì", "3rd time", context: "Occurrences"),
                        ex("第七天", "dì qī tiān", "7th day", context: "Days in sequence"),
                        ex("第一百", "dì yī bǎi", "100th", context: "Large ordinals work the same"),
                    ]),
            phrase("这是第几站？", "Zhè shì dì jǐ zhàn?", "What stop number is this?",
                   scenario: .transport, emoji: "🚇",
                   breakdown: [w("这","zhè","this"), w("是","shì","is"), w("第几","dì jǐ","which number"), w("站","zhàn","stop/station")]),
        ])

        let lesson6 = Lesson(order: 6, title: "Large Numbers", cards: [
            vocab("千", "qiān", "thousand", sfSymbol: "chart.bar.fill", emoji: "💰",
                  ex: "这件衣服三千元。", exPinyin: "Zhè jiàn yīfu sān qiān yuán.", exMeaning: "This clothing costs 3,000 yuan.", pos: .measure, tags: ["HSK2"]),
            vocab("万", "wàn", "ten thousand", sfSymbol: "chart.bar.xaxis", emoji: "💎",
                  ex: "他的工资一万元。", exPinyin: "Tā de gōngzī yī wàn yuán.", exMeaning: "His salary is 10,000 yuan.", pos: .measure),
            vocab("亿", "yì", "hundred million", sfSymbol: "infinity", emoji: "🌏",
                  ex: "中国有十四亿人。", exPinyin: "Zhōngguó yǒu shísì yì rén.", exMeaning: "China has 1.4 billion people.", pos: .measure),
            numCard(.largeNumbers,
                    explanation: "Chinese groups numbers by 万 (10,000), not by thousands like English. This is the most common source of confusion for English speakers.\n\n• 100 = 一百 (yī bǎi)\n• 1,000 = 一千 (yī qiān)\n• 10,000 = 一万 (yī wàn)\n• 100,000 = 十万 (shí wàn)\n• 1,000,000 = 一百万 (yī bǎi wàn)\n• 100,000,000 = 一亿 (yī yì)",
                    pairs: [
                        pair(correct: "一万", correctPinyin: "yī wàn",
                             correctNote: "✓ 10,000 = 一万 in Chinese",
                             wrong: "十千", wrongPinyin: "shí qiān", wrongNote: "✗ Chinese doesn't say 'ten thousand' this way"),
                        pair(correct: "十万", correctPinyin: "shí wàn",
                             correctNote: "✓ 100,000 = 十万 (10 × 万)",
                             wrong: "一百千", wrongPinyin: "yī bǎi qiān", wrongNote: "✗ Not used in Chinese"),
                    ],
                    examples: [
                        ex("三百", "sān bǎi", "300", context: "3 × 百"),
                        ex("五千", "wǔ qiān", "5,000", context: "5 × 千"),
                        ex("两万", "liǎng wàn", "20,000", context: "2 × 万 — note: 两, not 二"),
                        ex("三百万", "sān bǎi wàn", "3,000,000", context: "300 × 万"),
                        ex("十四亿", "shísì yì", "1,400,000,000", context: "China's population"),
                    ]),
        ])

        let lesson7 = Lesson(order: 7, title: "Time & Clock", cards: [
            vocab("点", "diǎn", "o'clock", traditional: "點", sfSymbol: "clock.fill", emoji: "🕐",
                  ex: "现在三点了。", exPinyin: "Xiànzài sān diǎn le.", exMeaning: "It's 3 o'clock now.", pos: .measure, tags: ["HSK1"]),
            vocab("分", "fēn", "minute", sfSymbol: "timer", emoji: "⏱️",
                  ex: "八点十五分。", exPinyin: "Bā diǎn shíwǔ fēn.", exMeaning: "8:15.", pos: .measure, tags: ["HSK1"]),
            vocab("半", "bàn", "half (past)", sfSymbol: "circle.lefthalf.filled", emoji: "🕕",
                  ex: "两点半见。", exPinyin: "Liǎng diǎn bàn jiàn.", exMeaning: "See you at 2:30.", pos: .measure, tags: ["HSK3"]),
            vocab("刻", "kè", "quarter hour", sfSymbol: "clock.badge.questionmark", emoji: "🕧",
                  ex: "三点一刻是三点十五分。", exPinyin: "Sān diǎn yī kè shì sān diǎn shíwǔ fēn.", exMeaning: "A quarter past three is 3:15.", pos: .measure),
            numCard(.dates,
                    explanation: "Telling the time in Chinese:\n\n• Hour + 点 (diǎn) for the hour\n• + 分 (fēn) for minutes\n• 半 (bàn) = 30 minutes\n• 一刻 (yī kè) = 15 minutes\n• 差 (chà) = 'to/before the hour'\n\nNote: 2 o'clock = 两点 (liǎng diǎn), NOT 二点",
                    pairs: [
                        pair(correct: "两点", correctPinyin: "liǎng diǎn",
                             correctNote: "✓ 2 o'clock — use 两 for time hours",
                             wrong: "二点", wrongPinyin: "èr diǎn", wrongNote: "✗ Don't use 二 for o'clock"),
                        pair(correct: "差五分八点", correctPinyin: "chà wǔ fēn bā diǎn",
                             correctNote: "✓ 7:55 — 差 means 'lacking/before'",
                             wrong: "七点五十五分", wrongPinyin: "qī diǎn wǔshíwǔ fēn", wrongNote: "Both OK, but 差 is more natural in speech"),
                    ],
                    examples: [
                        ex("八点", "bā diǎn", "8:00", context: "Hour + 点"),
                        ex("两点半", "liǎng diǎn bàn", "2:30", context: "Half past — use 两, not 二"),
                        ex("九点一刻", "jiǔ diǎn yī kè", "9:15", context: "Quarter past"),
                        ex("差十分六点", "chà shí fēn liù diǎn", "5:50", context: "Ten to six"),
                        ex("上午十点", "shàngwǔ shí diǎn", "10 AM", context: "上午 = AM, 下午 = PM"),
                    ]),
        ])

        let lesson8 = Lesson(order: 8, title: "Money & Prices", cards: [
            vocab("元", "yuán", "yuan (formal)", sfSymbol: "chineseyuansign.circle.fill", emoji: "💴",
                  ex: "这件衣服二百元。", exPinyin: "Zhè jiàn yīfu èr bǎi yuán.", exMeaning: "This clothing costs 200 yuan.", pos: .measure, tags: ["HSK2"]),
            vocab("块", "kuài", "kuai (spoken)", sfSymbol: "chineseyuansign.square.fill", emoji: "💵",
                  ex: "给我五块钱。", exPinyin: "Gěi wǒ wǔ kuài qián.", exMeaning: "Give me 5 kuai.", pos: .measure, tags: ["HSK1"]),
            vocab("角", "jiǎo", "jiao (10 cents)", sfSymbol: "circle.lefthalf.filled", emoji: "🪙",
                  ex: "五角等于五毛。", exPinyin: "Wǔ jiǎo děngyú wǔ máo.", exMeaning: "5 jiao equals 5 mao.", pos: .measure),
            vocab("毛", "máo", "mao (spoken, 10 cents)", sfSymbol: "circle", emoji: "🪙",
                  ex: "苹果两块五毛。", exPinyin: "Píngguǒ liǎng kuài wǔ máo.", exMeaning: "The apple costs 2.50 yuan.", pos: .measure),
            vocab("分", "fēn", "fen (1 cent)", sfSymbol: "circle.dotted", emoji: "💰",
                  ex: "现在很少用分了。", exPinyin: "Xiànzài hěn shǎo yòng fēn le.", exMeaning: "Fen is rarely used nowadays.", pos: .measure),
            numCard(.money,
                    explanation: "RMB (人民币 Rénmínbì) has three denominations:\n• 元/块 = yuan (1.00)\n• 角/毛 = jiao (0.10)\n• 分 = fen (0.01)\n\nFormal (written): 元 角 分\nSpoken (casual): 块 毛 分\n\nPrices are read left to right without 'point'.\n¥3.50 = 三块五 (sān kuài wǔ) — drop 毛 at the end",
                    pairs: [
                        pair(correct: "三块五", correctPinyin: "sān kuài wǔ",
                             correctNote: "✓ ¥3.50 spoken — drop 毛 at end",
                             wrong: "三块五毛", wrongPinyin: "sān kuài wǔ máo", wrongNote: "Also correct but less natural"),
                        pair(correct: "两块", correctPinyin: "liǎng kuài",
                             correctNote: "✓ ¥2.00 — use 两, not 二",
                             wrong: "二块", wrongPinyin: "èr kuài", wrongNote: "✗ Use 两 before 块, not 二"),
                    ],
                    examples: [
                        ex("五十元", "wǔshí yuán", "¥50 (formal)", context: "Written on receipts"),
                        ex("五十块", "wǔshí kuài", "¥50 (spoken)", context: "In conversation"),
                        ex("两块五", "liǎng kuài wǔ", "¥2.50", context: "Spoken — 两 not 二"),
                        ex("九块九毛九", "jiǔ kuài jiǔ máo jiǔ", "¥9.99", context: "Full form"),
                        ex("一百二十元", "yī bǎi èrshí yuán", "¥120", context: "Formal price"),
                    ]),
        ])

        return LearningTopic(slug: "numbers", title: "Numbers & Counting", subtitle: "Count, 二 vs 两, and measure words",
                             category: .numbers, lessons: [lesson1, lesson2, lesson3, lesson4, lesson5, lesson6, lesson7, lesson8],
                             estimatedMinutes: 40, sfSymbol: "number.circle.fill", emoji: "🔢", hanzi: "数",
                             freeAccess: true)
    }

    private func datesMoney() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Money & Prices", cards: [
            numCard(.money,
                    explanation: "Chinese currency (人民币, Rénmínbì / RMB) uses 元 (yuán) formally and 块 (kuài) in speech. Prices are read differently from English.",
                    examples: [
                        ex("五十元", "wǔshí yuán", "50 yuan", context: "Formal written"),
                        ex("五十块", "wǔshí kuài", "50 kuai", context: "Spoken / casual"),
                        ex("五块五毛", "wǔ kuài wǔ máo", "5.50 yuan", context: "5 yuan 50 jiao"),
                        ex("九块九毛九", "jiǔ kuài jiǔ máo jiǔ", "9.99 yuan", context: "9 yuan 99 fen"),
                    ]),
            numCard(.dates,
                    explanation: "Chinese dates go from largest to smallest: Year → Month → Day. Months use 月 (yuè) and days use 号 (hào) or 日 (rì).",
                    examples: [
                        ex("2024年5月17日", "èr líng èr sì nián wǔ yuè shíqī rì", "May 17, 2024", context: "Full formal date"),
                        ex("五月十七号", "wǔ yuè shíqī hào", "May 17th", context: "Spoken date"),
                        ex("星期一", "xīngqīyī", "Monday", context: "Days of the week: 星期 + 1-7"),
                        ex("星期天/日", "xīngqītiān/rì", "Sunday", context: "Sunday uses 天 or 日, not 7"),
                    ]),
        ])
        let lesson2 = Lesson(order: 2, title: "Phone Numbers", cards: [
            numCard(.phoneNumbers,
                    explanation: "Phone numbers in Chinese are read digit by digit. The number 1 is read as 幺 (yāo) instead of 一 (yī) to avoid confusion with 七 (qī).",
                    pairs: [
                        pair(correct: "幺三幺", correctPinyin: "yāo sān yāo",
                             correctNote: "✓ Use 幺 (yāo) for digit 1 in phone numbers",
                             wrong: "一三一", wrongPinyin: "yī sān yī", wrongNote: "✗ 一 (yī) can be confused with 七 (qī) on the phone"),
                    ],
                    examples: [
                        ex("我的电话是幺三八...", "Wǒ de diànhuà shì yāo sān bā...", "My phone number is 138...", context: "Reading a mobile number"),
                    ]),
        ])
        return LearningTopic(slug: "dates-money", title: "Dates & Money", subtitle: "Prices, dates and phone numbers",
                             category: .numbers, lessons: [lesson1, lesson2],
                             estimatedMinutes: 10, sfSymbol: "calendar.badge.clock", emoji: "📅", hanzi: "钱")
    }

    // MARK: - Conversation Phrases

    private func phrasesRestaurant() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Restaurant Conversation", cards: [
            phrase("服务员，点菜！", "Fúwùyuán, diǎn cài!", "Waiter, I'd like to order!",
                   scenario: .restaurant, emoji: "🙋", formality: .casual,
                   breakdown: [w("服务员","fúwùyuán","waiter"), w("点菜","diǎn cài","order food")]),
            phrase("能给我菜单吗？", "Néng gěi wǒ càidān ma?", "Can you give me the menu?",
                   scenario: .restaurant, emoji: "📋",
                   breakdown: [w("能","néng","can"), w("给","gěi","give"), w("我","wǒ","me"), w("菜单","càidān","menu"), w("吗","ma","?")]),
            phrase("这个怎么做的？", "Zhège zěnme zuò de?", "How is this made / cooked?",
                   scenario: .restaurant, emoji: "👨‍🍳",
                   breakdown: [w("这个","zhège","this"), w("怎么","zěnme","how"), w("做的","zuò de","made")]),
            phrase("不要放辣椒。", "Bú yào fàng làjiāo.", "Please don't add chili.",
                   scenario: .restaurant, emoji: "🌶️", formality: .casual,
                   breakdown: [w("不要","bú yào","don't"), w("放","fàng","put/add"), w("辣椒","làjiāo","chili")]),
            phrase("打包可以吗？", "Dǎbāo kěyǐ ma?", "Can I get this to go / doggy bag?",
                   scenario: .restaurant, emoji: "📦",
                   breakdown: [w("打包","dǎbāo","pack up/takeout"), w("可以","kěyǐ","can/ok"), w("吗","ma","?")],
                   note: "打包 literally means 'pack it up' — used for takeaway in restaurants."),
        ])
        return LearningTopic(slug: "phrases-restaurant", title: "Restaurant Phrases", subtitle: "Order, ask questions, pay the bill",
                             category: .phrases, lessons: [lesson1],
                             estimatedMinutes: 7, sfSymbol: "bubble.left.and.bubble.right.fill", emoji: "🍜", hanzi: "问")
    }

    private func phrasesShopping() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Shopping Conversation", cards: [
            phrase("这个多少钱？", "Zhège duōshǎo qián?", "How much does this cost?",
                   scenario: .shopping, emoji: "💰",
                   breakdown: [w("这个","zhège","this"), w("多少","duōshǎo","how much"), w("钱","qián","money")]),
            phrase("有没有其他颜色？", "Yǒu méiyǒu qítā yánsè?", "Do you have other colors?",
                   scenario: .shopping, emoji: "🎨",
                   breakdown: [w("有没有","yǒu méiyǒu","do you have"), w("其他","qítā","other"), w("颜色","yánsè","color")]),
            phrase("我只是看看。", "Wǒ zhǐshì kàn kàn.", "I'm just browsing.",
                   scenario: .shopping, emoji: "👀", formality: .casual,
                   breakdown: [w("我","wǒ","I"), w("只是","zhǐshì","just"), w("看看","kàn kàn","have a look")],
                   note: "Say this when shopkeepers approach you and you don't want to commit."),
            phrase("可以刷卡吗？", "Kěyǐ shuā kǎ ma?", "Can I pay by card?",
                   scenario: .shopping, emoji: "💳",
                   breakdown: [w("可以","kěyǐ","can"), w("刷卡","shuā kǎ","swipe card"), w("吗","ma","?")]),
            phrase("能便宜一点吗？", "Néng piányí yīdiǎn ma?", "Can you make it cheaper?",
                   scenario: .shopping, emoji: "🙏",
                   breakdown: [w("能","néng","can"), w("便宜","piányí","cheap"), w("一点","yīdiǎn","a bit"), w("吗","ma","?")],
                   note: "Bargaining is common in markets but not in chain stores."),
        ])
        return LearningTopic(slug: "phrases-shopping", title: "Shopping Phrases", subtitle: "Ask prices, bargain and pay",
                             category: .phrases, lessons: [lesson1],
                             estimatedMinutes: 7, sfSymbol: "bubble.left.and.bubble.right.fill", emoji: "🛍️", hanzi: "价")
    }

    private func phrasesEmergency() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Emergency Phrases", cards: [
            phrase("我不舒服。", "Wǒ bù shūfu.", "I don't feel well.",
                   scenario: .emergency, emoji: "🤒",
                   breakdown: [w("我","wǒ","I"), w("不","bù","not"), w("舒服","shūfu","comfortable/well")]),
            phrase("请叫救护车！", "Qǐng jiào jiùhùchē!", "Please call an ambulance!",
                   scenario: .emergency, emoji: "🚑",
                   breakdown: [w("请","qǐng","please"), w("叫","jiào","call"), w("救护车","jiùhùchē","ambulance")]),
            phrase("厕所在哪里？", "Cèsuǒ zài nǎlǐ?", "Where is the bathroom?",
                   scenario: .emergency, emoji: "🚻",
                   breakdown: [w("厕所","cèsuǒ","bathroom/toilet"), w("在","zài","is at"), w("哪里","nǎlǐ","where")]),
            phrase("我迷路了。", "Wǒ mílù le.", "I'm lost.",
                   scenario: .emergency, emoji: "😰",
                   breakdown: [w("我","wǒ","I"), w("迷路","mílù","lost/get lost"), w("了","le","(change of state)")]),
            phrase("请帮我！", "Qǐng bāng wǒ!", "Please help me!",
                   scenario: .emergency, emoji: "🆘",
                   breakdown: [w("请","qǐng","please"), w("帮","bāng","help"), w("我","wǒ","me")]),
        ])
        return LearningTopic(slug: "phrases-emergency", title: "Emergency Phrases", subtitle: "Lost, sick and urgent situations",
                             category: .phrases, lessons: [lesson1],
                             estimatedMinutes: 6, sfSymbol: "cross.circle.fill", emoji: "🆘", hanzi: "急")
    }

    // MARK: - Tech & Computing

    private func techComputing() -> LearningTopic {

        let lesson1 = Lesson(order: 1, title: "Computer Hardware", cards: [
            vocab("电脑", "diànnǎo", "computer", traditional: "電腦", sfSymbol: "desktopcomputer", emoji: "💻",
                  ex: "我用电脑工作。", exPinyin: "Wǒ yòng diànnǎo gōngzuò.", exMeaning: "I use a computer for work."),
            vocab("硬件", "yìngjiàn", "hardware", sfSymbol: "cpu", emoji: "🖥️",
                  ex: "硬件出问题了。", exPinyin: "Yìngjiàn chū wèntí le.", exMeaning: "There's a hardware problem."),
            vocab("软件", "ruǎnjiàn", "software", traditional: "軟件", sfSymbol: "puzzlepiece.fill", emoji: "📦",
                  ex: "请安装最新软件。", exPinyin: "Qǐng ānzhuāng zuìxīn ruǎnjiàn.", exMeaning: "Please install the latest software."),
            vocab("屏幕", "píngmù", "screen / display", traditional: "屏幕", sfSymbol: "display", emoji: "🖥️",
                  ex: "屏幕坏了。", exPinyin: "Píngmù huài le.", exMeaning: "The screen is broken."),
            vocab("键盘", "jiànpán", "keyboard", traditional: "鍵盤", sfSymbol: "keyboard.fill", emoji: "⌨️",
                  ex: "键盘上有一个键坏了。", exPinyin: "Jiànpán shàng yǒu yī gè jiàn huài le.", exMeaning: "One key on the keyboard is broken."),
            vocab("鼠标", "shǔbiāo", "mouse", traditional: "鼠標", sfSymbol: "computermouse.fill", emoji: "🖱️",
                  ex: "鼠标没有反应。", exPinyin: "Shǔbiāo méiyǒu fǎnyìng.", exMeaning: "The mouse is not responding."),
            vocab("内存", "nèicún", "memory / RAM", traditional: "內存", sfSymbol: "memorychip", emoji: "🧠",
                  ex: "内存不够了。", exPinyin: "Nèicún bùgòu le.", exMeaning: "Not enough memory."),
            vocab("硬盘", "yìngpán", "hard disk", traditional: "硬盤", sfSymbol: "externaldrive.fill", emoji: "💾",
                  ex: "硬盘快满了。", exPinyin: "Yìngpán kuài mǎn le.", exMeaning: "The hard disk is almost full."),
        ])

        let lesson2 = Lesson(order: 2, title: "Internet & Connectivity", cards: [
            vocab("网络", "wǎngluò", "network / internet", traditional: "網絡", sfSymbol: "network", emoji: "🌐",
                  ex: "网络速度很慢。", exPinyin: "Wǎngluò sùdù hěn màn.", exMeaning: "The network speed is very slow."),
            vocab("网站", "wǎngzhàn", "website", traditional: "網站", sfSymbol: "globe", emoji: "🌍",
                  ex: "这个网站打不开。", exPinyin: "Zhège wǎngzhàn dǎ bù kāi.", exMeaning: "This website can't be opened."),
            vocab("下载", "xiàzài", "download", traditional: "下載", sfSymbol: "arrow.down.circle.fill", emoji: "⬇️",
                  ex: "正在下载文件。", exPinyin: "Zhèngzài xiàzài wénjiàn.", exMeaning: "Currently downloading the file.", pos: .verb),
            vocab("上传", "shàngchuán", "upload", traditional: "上傳", sfSymbol: "arrow.up.circle.fill", emoji: "⬆️",
                  ex: "上传速度太慢了。", exPinyin: "Shàngchuán sùdù tài màn le.", exMeaning: "The upload speed is too slow.", pos: .verb),
            vocab("密码", "mìmǎ", "password", traditional: "密碼", sfSymbol: "lock.fill", emoji: "🔐",
                  ex: "密码错误，请重试。", exPinyin: "Mìmǎ cuòwù, qǐng chóngshì.", exMeaning: "Wrong password, please try again."),
            vocab("登录", "dēnglù", "login", traditional: "登錄", sfSymbol: "person.crop.circle.fill.badge.checkmark", emoji: "🔑",
                  ex: "请先登录账号。", exPinyin: "Qǐng xiān dēnglù zhànghào.", exMeaning: "Please log in to your account first.", pos: .verb),
            vocab("搜索", "sōusuǒ", "search", traditional: "搜索", sfSymbol: "magnifyingglass", emoji: "🔍",
                  ex: "在网上搜索这个问题。", exPinyin: "Zài wǎng shàng sōusuǒ zhège wèntí.", exMeaning: "Search for this problem online.", pos: .verb),
            vocab("连接", "liánjiē", "connection / connect", traditional: "連接", sfSymbol: "link", emoji: "🔗",
                  ex: "网络连接中断了。", exPinyin: "Wǎngluò liánjiē zhōngduàn le.", exMeaning: "The network connection was interrupted.", pos: .verb),
        ])

        let lesson3 = Lesson(order: 3, title: "Software & Apps", cards: [
            vocab("应用程序", "yìngyòng chéngxù", "application / app", traditional: "應用程序", sfSymbol: "app.fill", emoji: "📱",
                  ex: "这个应用程序崩溃了。", exPinyin: "Zhège yìngyòng chéngxù bēngkuì le.", exMeaning: "This application crashed."),
            vocab("安装", "ānzhuāng", "install", traditional: "安裝", sfSymbol: "arrow.down.app.fill", emoji: "📥",
                  ex: "安装完成，请重启。", exPinyin: "Ānzhuāng wánchéng, qǐng chóngqǐ.", exMeaning: "Installation complete, please restart.", pos: .verb),
            vocab("更新", "gēngxīn", "update", traditional: "更新", sfSymbol: "arrow.clockwise.circle.fill", emoji: "🔄",
                  ex: "请更新到最新版本。", exPinyin: "Qǐng gēngxīn dào zuìxīn bǎnběn.", exMeaning: "Please update to the latest version.", pos: .verb),
            vocab("删除", "shānchú", "delete", traditional: "刪除", sfSymbol: "trash.fill", emoji: "🗑️",
                  ex: "这个文件已被删除。", exPinyin: "Zhège wénjiàn yǐ bèi shānchú.", exMeaning: "This file has been deleted.", pos: .verb),
            vocab("设置", "shèzhì", "settings / configure", traditional: "設置", sfSymbol: "gearshape.fill", emoji: "⚙️",
                  ex: "在设置里修改权限。", exPinyin: "Zài shèzhì lǐ xiūgǎi quánxiàn.", exMeaning: "Modify permissions in settings.", pos: .verb),
            vocab("界面", "jièmiàn", "interface / UI", traditional: "界面", sfSymbol: "rectangle.on.rectangle", emoji: "🖼️",
                  ex: "这个界面设计得很好。", exPinyin: "Zhège jièmiàn shèjì de hěn hǎo.", exMeaning: "This interface is well designed."),
            vocab("版本", "bǎnběn", "version", traditional: "版本", sfSymbol: "tag.fill", emoji: "🏷️",
                  ex: "你用的是哪个版本？", exPinyin: "Nǐ yòng de shì nǎge bǎnběn?", exMeaning: "Which version are you using?"),
        ])

        let lesson4 = Lesson(order: 4, title: "Programming Concepts", cards: [
            vocab("代码", "dàimǎ", "code", traditional: "代碼", sfSymbol: "curlybraces", emoji: "{ }",
                  ex: "代码里有一个错误。", exPinyin: "Dàimǎ lǐ yǒu yī gè cuòwù.", exMeaning: "There is an error in the code."),
            vocab("编程", "biānchéng", "programming", traditional: "編程", sfSymbol: "chevron.left.forwardslash.chevron.right", emoji: "👨‍💻",
                  ex: "他在学习编程。", exPinyin: "Tā zài xuéxí biānchéng.", exMeaning: "He is learning programming.", pos: .verb),
            vocab("算法", "suànfǎ", "algorithm", traditional: "算法", sfSymbol: "function", emoji: "🧮",
                  ex: "这个算法的时间复杂度是O(n)。", exPinyin: "Zhège suànfǎ de shíjiān fùzádù shì O(n).", exMeaning: "This algorithm's time complexity is O(n)."),
            vocab("数据", "shùjù", "data", traditional: "數據", sfSymbol: "cylinder.split.1x2.fill", emoji: "📊",
                  ex: "数据已经备份。", exPinyin: "Shùjù yǐjīng bèifèn.", exMeaning: "The data has been backed up."),
            vocab("函数", "hánshù", "function", traditional: "函數", sfSymbol: "f.cursive.circle.fill", emoji: "ƒ",
                  ex: "这个函数返回布尔值。", exPinyin: "Zhège hánshù fǎnhuí bùěr zhí.", exMeaning: "This function returns a boolean value."),
            vocab("变量", "biànliàng", "variable", traditional: "變量", sfSymbol: "x.squareroot", emoji: "x",
                  ex: "声明一个变量。", exPinyin: "Shēngmíng yī gè biànliàng.", exMeaning: "Declare a variable."),
            vocab("调试", "tiáoshì", "debug", traditional: "調試", sfSymbol: "ant.fill", emoji: "🐛",
                  ex: "正在调试这个问题。", exPinyin: "Zhèngzài tiáoshì zhège wèntí.", exMeaning: "Currently debugging this issue.", pos: .verb),
            vocab("错误", "cuòwù", "error / bug", traditional: "錯誤", sfSymbol: "xmark.octagon.fill", emoji: "❌",
                  ex: "出现了一个运行时错误。", exPinyin: "Chūxiàn le yī gè yùnxíng shí cuòwù.", exMeaning: "A runtime error occurred."),
        ])

        let lesson5 = Lesson(order: 5, title: "Development & Engineering", cards: [
            vocab("开发", "kāifā", "develop / development", traditional: "開發", sfSymbol: "hammer.fill", emoji: "🔨",
                  ex: "这个功能正在开发中。", exPinyin: "Zhège gōngnéng zhèngzài kāifā zhōng.", exMeaning: "This feature is currently under development.", pos: .verb),
            vocab("工程师", "gōngchéngshī", "engineer", traditional: "工程師", sfSymbol: "person.fill.checkmark", emoji: "👷",
                  ex: "他是一名软件工程师。", exPinyin: "Tā shì yī míng ruǎnjiàn gōngchéngshī.", exMeaning: "He is a software engineer."),
            vocab("测试", "cèshì", "test / testing", traditional: "測試", sfSymbol: "checkmark.shield.fill", emoji: "🧪",
                  ex: "单元测试全部通过。", exPinyin: "Dānyuán cèshì quánbù tōngguò.", exMeaning: "All unit tests passed.", pos: .verb),
            vocab("部署", "bùshǔ", "deploy / deployment", traditional: "部署", sfSymbol: "arrow.up.forward.app.fill", emoji: "🚀",
                  ex: "新版本已经部署到生产环境。", exPinyin: "Xīn bǎnběn yǐjīng bùshǔ dào shēngchǎn huánjìng.", exMeaning: "The new version has been deployed to production.", pos: .verb),
            vocab("框架", "kuàngjià", "framework", traditional: "框架", sfSymbol: "square.stack.3d.up.fill", emoji: "🏗️",
                  ex: "我们用的是哪个框架？", exPinyin: "Wǒmen yòng de shì nǎge kuàngjià?", exMeaning: "Which framework are we using?"),
            vocab("数据库", "shùjùkù", "database", traditional: "數據庫", sfSymbol: "cylinder.fill", emoji: "🗄️",
                  ex: "数据库连接超时。", exPinyin: "Shùjùkù liánjiē chāoshí.", exMeaning: "Database connection timed out."),
            vocab("接口", "jiēkǒu", "interface / API", traditional: "接口", sfSymbol: "point.topleft.down.to.point.bottomright.curvepath.fill", emoji: "🔌",
                  ex: "请查看API接口文档。", exPinyin: "Qǐng chákàn API jiēkǒu wéndàng.", exMeaning: "Please check the API interface documentation."),
            vocab("代码审查", "dàimǎ shěnchá", "code review", traditional: "代碼審查", sfSymbol: "doc.text.magnifyingglass", emoji: "🔍",
                  ex: "代码审查发现了几个问题。", exPinyin: "Dàimǎ shěnchá fāxiàn le jǐ gè wèntí.", exMeaning: "Code review found several issues."),
        ])

        let lesson6 = Lesson(order: 6, title: "Common Tech Phrases", cards: [
            phrase("系统崩溃了。", "Xìtǒng bēngkuì le.", "The system crashed.",
                   scenario: .socialCasual, emoji: "💥", formality: .casual,
                   breakdown: [w("系统","xìtǒng","system"), w("崩溃","bēngkuì","crash"), w("了","le","(completed)")]),
            phrase("网络断了。", "Wǎngluò duàn le.", "The internet is down.",
                   scenario: .socialCasual, emoji: "📵", formality: .casual,
                   breakdown: [w("网络","wǎngluò","internet"), w("断","duàn","cut off"), w("了","le","(completed)")]),
            phrase("我需要重启服务器。", "Wǒ xūyào chóngqǐ fúwùqì.", "I need to restart the server.",
                   scenario: .socialCasual, emoji: "🔄",
                   breakdown: [w("我","wǒ","I"), w("需要","xūyào","need"), w("重启","chóngqǐ","restart"), w("服务器","fúwùqì","server")]),
            phrase("这个功能有bug。", "Zhège gōngnéng yǒu bug.", "This feature has a bug.",
                   scenario: .socialCasual, emoji: "🐛", formality: .casual,
                   breakdown: [w("这个","zhège","this"), w("功能","gōngnéng","feature"), w("有","yǒu","has"), w("bug","bug","bug")]),
            phrase("代码已经合并了。", "Dàimǎ yǐjīng hébìng le.", "The code has been merged.",
                   scenario: .socialCasual, emoji: "🔀",
                   breakdown: [w("代码","dàimǎ","code"), w("已经","yǐjīng","already"), w("合并","hébìng","merge"), w("了","le","(completed)")]),
            phrase("我在排查问题。", "Wǒ zài páichá wèntí.", "I'm troubleshooting the issue.",
                   scenario: .socialCasual, emoji: "🔧",
                   breakdown: [w("我","wǒ","I"), w("在","zài","currently"), w("排查","páichá","troubleshoot"), w("问题","wèntí","problem")]),
        ])

        let lesson7 = Lesson(order: 7, title: "Servers & Infrastructure", cards: [
            vocab("服务器", "fúwùqì", "server", traditional: "服務器", sfSymbol: "server.rack", emoji: "🖥️",
                  ex: "服务器响应时间太长。", exPinyin: "Fúwùqì xiǎngyìng shíjiān tài cháng.", exMeaning: "The server response time is too long."),
            vocab("实例", "shílì", "instance", traditional: "實例", sfSymbol: "square.stack.fill", emoji: "📦",
                  ex: "启动一个新的实例。", exPinyin: "Qǐdòng yī gè xīn de shílì.", exMeaning: "Start a new instance."),
            vocab("集群", "jíqún", "cluster", traditional: "集群", sfSymbol: "externaldrive.connected.to.line.below.fill", emoji: "🗄️",
                  ex: "这个集群有三个节点。", exPinyin: "Zhège jíqún yǒu sān gè jiédiǎn.", exMeaning: "This cluster has three nodes."),
            vocab("节点", "jiédiǎn", "node", traditional: "節點", sfSymbol: "circle.hexagongrid.fill", emoji: "🔵",
                  ex: "一个节点下线了。", exPinyin: "Yī gè jiédiǎn xiàxiàn le.", exMeaning: "One node went offline."),
            vocab("容器", "róngqì", "container", traditional: "容器", sfSymbol: "shippingbox.fill", emoji: "📦",
                  ex: "用容器部署应用。", exPinyin: "Yòng róngqì bùshǔ yìngyòng.", exMeaning: "Deploy the application using containers."),
            vocab("虚拟机", "xūnǐ jī", "virtual machine", traditional: "虛擬機", sfSymbol: "display.2", emoji: "🖥️",
                  ex: "在虚拟机上运行测试。", exPinyin: "Zài xūnǐ jī shàng yùnxíng cèshì.", exMeaning: "Run tests on the virtual machine."),
            vocab("云计算", "yún jìsuàn", "cloud computing", traditional: "雲計算", sfSymbol: "cloud.fill", emoji: "☁️",
                  ex: "迁移到云计算平台。", exPinyin: "Qiānyí dào yún jìsuàn píngtái.", exMeaning: "Migrate to the cloud computing platform."),
            vocab("负载均衡", "fùzài jūnhéng", "load balancing", traditional: "負載均衡", sfSymbol: "scale.3d", emoji: "⚖️",
                  ex: "负载均衡分发请求。", exPinyin: "Fùzài jūnhéng fēnfā qǐngqiú.", exMeaning: "Load balancing distributes requests."),
        ])

        let lesson8 = Lesson(order: 8, title: "Distributed Systems", cards: [
            vocab("分布式", "fēnbùshì", "distributed", traditional: "分佈式", sfSymbol: "network.badge.shield.half.filled", emoji: "🌐",
                  ex: "分布式系统更复杂。", exPinyin: "Fēnbùshì xìtǒng gèng fùzá.", exMeaning: "Distributed systems are more complex."),
            vocab("副本", "fùběn", "replica / replication", traditional: "副本", sfSymbol: "doc.on.doc.fill", emoji: "📋",
                  ex: "数据有三个副本。", exPinyin: "Shùjù yǒu sān gè fùběn.", exMeaning: "The data has three replicas."),
            vocab("分片", "fēnpiàn", "sharding / shard", traditional: "分片", sfSymbol: "mosaic.fill", emoji: "🧩",
                  ex: "数据库按用户ID分片。", exPinyin: "Shùjùkù àn yònghù ID fēnpiàn.", exMeaning: "The database is sharded by user ID."),
            vocab("同步", "tóngbù", "sync / synchronous", traditional: "同步", sfSymbol: "arrow.triangle.2.circlepath", emoji: "🔄",
                  ex: "数据需要同步到所有节点。", exPinyin: "Shùjù xūyào tóngbù dào suǒyǒu jiédiǎn.", exMeaning: "Data needs to sync to all nodes.", pos: .verb),
            vocab("异步", "yìbù", "async / asynchronous", traditional: "異步", sfSymbol: "arrow.clockwise.circle", emoji: "⏩",
                  ex: "用异步处理提高性能。", exPinyin: "Yòng yìbù chǔlǐ tígāo xìngnéng.", exMeaning: "Use async processing to improve performance."),
            vocab("一致性", "yīzhìxìng", "consistency", traditional: "一致性", sfSymbol: "checkmark.seal.fill", emoji: "✅",
                  ex: "保证数据一致性很重要。", exPinyin: "Bǎozhèng shùjù yīzhìxìng hěn zhòngyào.", exMeaning: "Ensuring data consistency is very important."),
            vocab("延迟", "yánchí", "latency", traditional: "延遲", sfSymbol: "clock.arrow.circlepath", emoji: "⏱️",
                  ex: "网络延迟增加了。", exPinyin: "Wǎngluò yánchí zēngjiā le.", exMeaning: "Network latency has increased."),
            vocab("吞吐量", "tūntǔliàng", "throughput", traditional: "吞吐量", sfSymbol: "chart.bar.xaxis.ascending.badge.clock", emoji: "📈",
                  ex: "提高系统吞吐量。", exPinyin: "Tígāo xìtǒng tūntǔliàng.", exMeaning: "Improve system throughput."),
        ])

        let lesson9 = Lesson(order: 9, title: "Monitoring & Observability", cards: [
            vocab("监控", "jiānkòng", "monitoring", traditional: "監控", sfSymbol: "eye.fill", emoji: "👁️",
                  ex: "监控系统发现了异常。", exPinyin: "Jiānkòng xìtǒng fāxiàn le yìcháng.", exMeaning: "The monitoring system detected an anomaly.", pos: .verb),
            vocab("日志", "rìzhì", "logs", traditional: "日誌", sfSymbol: "doc.text.fill", emoji: "📜",
                  ex: "查看日志找出问题原因。", exPinyin: "Chákàn rìzhì zhǎochū wèntí yuányīn.", exMeaning: "Check the logs to find the cause of the issue."),
            vocab("指标", "zhǐbiāo", "metrics", traditional: "指標", sfSymbol: "chart.xyaxis.line", emoji: "📊",
                  ex: "关键指标超过阈值了。", exPinyin: "Guānjiàn zhǐbiāo chāoguò yùzhí le.", exMeaning: "Key metrics exceeded the threshold."),
            vocab("告警", "gàojǐng", "alert / alerting", traditional: "告警", sfSymbol: "bell.badge.fill", emoji: "🚨",
                  ex: "收到一条告警通知。", exPinyin: "Shōudào yī tiáo gàojǐng tōngzhī.", exMeaning: "Received an alert notification."),
            vocab("仪表盘", "yíbiǎopán", "dashboard", traditional: "儀表盤", sfSymbol: "gauge.with.dots.needle.67percent.and.arrowtriangle", emoji: "📉",
                  ex: "在仪表盘上看到错误率上升。", exPinyin: "Zài yíbiǎopán shàng kàndào cuòwùlǜ shàngshēng.", exMeaning: "Saw error rate rising on the dashboard."),
            vocab("追踪", "zhuīzōng", "tracing", traditional: "追蹤", sfSymbol: "point.3.connected.trianglepath.dotted", emoji: "🔍",
                  ex: "分布式追踪帮助定位问题。", exPinyin: "Fēnbùshì zhuīzōng bāngzhù dìngwèi wèntí.", exMeaning: "Distributed tracing helps locate issues.", pos: .verb),
            vocab("性能", "xìngnéng", "performance", traditional: "性能", sfSymbol: "speedometer", emoji: "⚡",
                  ex: "系统性能下降了。", exPinyin: "Xìtǒng xìngnéng xiàjiàng le.", exMeaning: "System performance has degraded."),
            vocab("响应时间", "xiǎngyìng shíjiān", "response time", traditional: "響應時間", sfSymbol: "timer", emoji: "⏱️",
                  ex: "平均响应时间超过500ms。", exPinyin: "Píngjūn xiǎngyìng shíjiān chāoguò 500ms.", exMeaning: "Average response time exceeded 500ms."),
        ])

        let lesson10 = Lesson(order: 10, title: "Incidents & On-call", cards: [
            vocab("故障", "gùzhàng", "incident / outage / fault", traditional: "故障", sfSymbol: "exclamationmark.triangle.fill", emoji: "🚨",
                  ex: "发生了一次严重故障。", exPinyin: "Fāshēng le yī cì yánzhòng gùzhàng.", exMeaning: "A serious incident occurred."),
            vocab("降级", "jiàngjí", "degradation / degrade", traditional: "降級", sfSymbol: "arrow.down.circle.fill", emoji: "📉",
                  ex: "服务降级处理请求。", exPinyin: "Fúwù jiàngjí chǔlǐ qǐngqiú.", exMeaning: "Service is degraded in handling requests.", pos: .verb),
            vocab("排查", "páichá", "troubleshoot / investigate", traditional: "排查", sfSymbol: "magnifyingglass.circle.fill", emoji: "🔎",
                  ex: "正在排查故障原因。", exPinyin: "Zhèngzài páichá gùzhàng yuányīn.", exMeaning: "Currently troubleshooting the incident cause.", pos: .verb),
            vocab("回滚", "huígǔn", "rollback", traditional: "回滾", sfSymbol: "arrow.uturn.backward.circle.fill", emoji: "⏪",
                  ex: "立即回滚到上一个版本。", exPinyin: "Lìjí huígǔn dào shàng yī gè bǎnběn.", exMeaning: "Immediately roll back to the previous version.", pos: .verb),
            vocab("根因分析", "gēnyīn fēnxī", "root cause analysis (RCA)", traditional: "根因分析", sfSymbol: "tree.fill", emoji: "🌳",
                  ex: "故障后需要做根因分析。", exPinyin: "Gùzhàng hòu xūyào zuò gēnyīn fēnxī.", exMeaning: "After an incident, root cause analysis is needed."),
            vocab("值班", "zhíbān", "on-call / duty shift", traditional: "值班", sfSymbol: "bell.and.waves.left.and.right.fill", emoji: "📟",
                  ex: "今晚我值班。", exPinyin: "Jīn wǎn wǒ zhíbān.", exMeaning: "I'm on-call tonight.", pos: .verb),
            vocab("修复", "xiūfù", "fix / patch", traditional: "修復", sfSymbol: "wrench.and.screwdriver.fill", emoji: "🔧",
                  ex: "已经修复了这个漏洞。", exPinyin: "Yǐjīng xiūfù le zhège lòudòng.", exMeaning: "The vulnerability has been fixed.", pos: .verb),
            vocab("恢复", "huīfù", "recovery / restore", traditional: "恢復", sfSymbol: "arrow.counterclockwise.circle.fill", emoji: "✅",
                  ex: "服务已经恢复正常。", exPinyin: "Fúwù yǐjīng huīfù zhèngcháng.", exMeaning: "The service has recovered to normal.", pos: .verb),
        ])

        return LearningTopic(
            slug: "tech-computing",
            title: "Tech & Computing",
            subtitle: "Software, servers, systems and engineering",
            category: .tech,
            lessons: [lesson1, lesson2, lesson3, lesson4, lesson5, lesson6, lesson7, lesson8, lesson9, lesson10],
            estimatedMinutes: 50,
            sfSymbol: "cpu.fill",
            emoji: "💻", hanzi: "码",
            freeAccess: true)
    }

    // MARK: - Culture & Names

    private func chineseSurnames() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Top 10 Surnames", cards: [
            vocab("王", "Wáng", "Wang (most common surname)", sfSymbol: "person.fill", emoji: "👤",
                  ex: "王先生是我的老师。", exPinyin: "Wáng xiānsheng shì wǒ de lǎoshī.", exMeaning: "Mr. Wang is my teacher."),
            vocab("李", "Lǐ", "Li (2nd most common)", sfSymbol: "person.fill", emoji: "👤",
                  ex: "李医生来了。", exPinyin: "Lǐ yīshēng lái le.", exMeaning: "Dr. Li has arrived."),
            vocab("张", "Zhāng", "Zhang (3rd most common)", traditional: "張", sfSymbol: "person.fill", emoji: "👤",
                  ex: "张老师教数学。", exPinyin: "Zhāng lǎoshī jiāo shùxué.", exMeaning: "Teacher Zhang teaches math."),
            vocab("刘", "Liú", "Liu (4th most common)", traditional: "劉", sfSymbol: "person.fill", emoji: "👤",
                  ex: "刘先生在哪里？", exPinyin: "Liú xiānsheng zài nǎlǐ?", exMeaning: "Where is Mr. Liu?"),
            vocab("陈", "Chén", "Chen (5th most common)", traditional: "陳", sfSymbol: "person.fill", emoji: "👤",
                  ex: "陈女士是律师。", exPinyin: "Chén nǚshì shì lǜshī.", exMeaning: "Ms. Chen is a lawyer."),
            vocab("杨", "Yáng", "Yang (6th most common)", traditional: "楊", sfSymbol: "person.fill", emoji: "👤",
                  ex: "杨经理很忙。", exPinyin: "Yáng jīnglǐ hěn máng.", exMeaning: "Manager Yang is very busy."),
            vocab("黄", "Huáng", "Huang (7th most common)", traditional: "黃", sfSymbol: "person.fill", emoji: "👤",
                  ex: "黄同学学习很好。", exPinyin: "Huáng tóngxué xuéxí hěn hǎo.", exMeaning: "Student Huang studies very well."),
            vocab("赵", "Zhào", "Zhao (8th most common)", traditional: "趙", sfSymbol: "person.fill", emoji: "👤",
                  ex: "赵先生是工程师。", exPinyin: "Zhào xiānsheng shì gōngchéngshī.", exMeaning: "Mr. Zhao is an engineer."),
            vocab("吴", "Wú", "Wu (9th most common)", traditional: "吳", sfSymbol: "person.fill", emoji: "👤",
                  ex: "吴老师很受欢迎。", exPinyin: "Wú lǎoshī hěn shòu huānyíng.", exMeaning: "Teacher Wu is very popular."),
            vocab("周", "Zhōu", "Zhou (10th most common)", sfSymbol: "person.fill", emoji: "👤",
                  ex: "周女士是我的朋友。", exPinyin: "Zhōu nǚshì shì wǒ de péngyou.", exMeaning: "Ms. Zhou is my friend."),
        ])

        let lesson2 = Lesson(order: 2, title: "Next 10 Surnames", cards: [
            vocab("徐", "Xú", "Xu", sfSymbol: "person.fill", emoji: "👤",
                  ex: "徐教授发表了论文。", exPinyin: "Xú jiàoshòu fābiǎo le lùnwén.", exMeaning: "Professor Xu published a paper."),
            vocab("孙", "Sūn", "Sun", traditional: "孫", sfSymbol: "person.fill", emoji: "👤",
                  ex: "孙先生来自上海。", exPinyin: "Sūn xiānsheng láizì Shànghǎi.", exMeaning: "Mr. Sun is from Shanghai."),
            vocab("马", "Mǎ", "Ma", traditional: "馬", sfSymbol: "person.fill", emoji: "👤",
                  ex: "马总经理很有经验。", exPinyin: "Mǎ zǒngjīnglǐ hěn yǒu jīngyàn.", exMeaning: "General Manager Ma is very experienced."),
            vocab("朱", "Zhū", "Zhu", sfSymbol: "person.fill", emoji: "👤",
                  ex: "朱同事帮了我很多。", exPinyin: "Zhū tóngshì bāng le wǒ hěn duō.", exMeaning: "Colleague Zhu helped me a lot."),
            vocab("胡", "Hú", "Hu", sfSymbol: "person.fill", emoji: "👤",
                  ex: "胡医生很有名。", exPinyin: "Hú yīshēng hěn yǒumíng.", exMeaning: "Dr. Hu is very well-known."),
            vocab("郭", "Guō", "Guo", sfSymbol: "person.fill", emoji: "👤",
                  ex: "郭先生是我的上司。", exPinyin: "Guō xiānsheng shì wǒ de shàngsī.", exMeaning: "Mr. Guo is my supervisor."),
            vocab("何", "Hé", "He", sfSymbol: "person.fill", emoji: "👤",
                  ex: "何老师教英语。", exPinyin: "Hé lǎoshī jiāo Yīngyǔ.", exMeaning: "Teacher He teaches English."),
            vocab("高", "Gāo", "Gao", sfSymbol: "person.fill", emoji: "👤",
                  ex: "高工程师设计了这个系统。", exPinyin: "Gāo gōngchéngshī shèjì le zhège xìtǒng.", exMeaning: "Engineer Gao designed this system."),
            vocab("林", "Lín", "Lin", sfSymbol: "person.fill", emoji: "👤",
                  ex: "林女士是律师。", exPinyin: "Lín nǚshì shì lǜshī.", exMeaning: "Ms. Lin is a lawyer."),
            vocab("罗", "Luó", "Luo", traditional: "羅", sfSymbol: "person.fill", emoji: "👤",
                  ex: "罗先生从广东来。", exPinyin: "Luó xiānsheng cóng Guǎngdōng lái.", exMeaning: "Mr. Luo is from Guangdong."),
        ])

        let lesson3 = Lesson(order: 3, title: "Addressing People by Surname", cards: [
            phrase("您贵姓？", "Nín guì xìng?", "May I ask your surname? (polite)",
                   scenario: .greetings, emoji: "🙋", formality: .formal,
                   breakdown: [w("您","nín","you (polite)"), w("贵","guì","honorable"), w("姓","xìng","surname")],
                   note: "贵姓 literally means 'honorable surname' — very polite way to ask."),
            phrase("免贵姓王。", "Miǎn guì xìng Wáng.", "My humble surname is Wang.",
                   scenario: .greetings, emoji: "🪪", formality: .formal,
                   breakdown: [w("免贵","miǎn guì","don't mention honor"), w("姓","xìng","surname"), w("王","Wáng","Wang")]),
            phrase("王先生，请多关照。", "Wáng xiānsheng, qǐng duō guānzhào.", "Mr. Wang, please take care of me.",
                   scenario: .greetings, emoji: "🤝", formality: .polite,
                   breakdown: [w("先生","xiānsheng","Mr."), w("请","qǐng","please"), w("多关照","duō guānzhào","look after")],
                   note: "请多关照 is said when meeting someone new — asking for their continued support."),
            vocab("姓", "xìng", "surname/family name", sfSymbol: "person.text.rectangle", emoji: "🪪",
                  ex: "你姓什么？", exPinyin: "Nǐ xìng shénme?", exMeaning: "What is your surname?", pos: .verb),
            vocab("名", "míng", "given name/first name", sfSymbol: "person.text.rectangle", emoji: "📝",
                  ex: "他的名字叫什么？", exPinyin: "Tā de míngzi jiào shénme?", exMeaning: "What is his name?"),
            phrase("我叫王小明。", "Wǒ jiào Wáng Xiǎomíng.", "My name is Wang Xiaoming.",
                   scenario: .greetings, emoji: "👋", formality: .casual,
                   breakdown: [w("我","wǒ","I"), w("叫","jiào","am called"), w("王","Wáng","surname Wang"), w("小明","Xiǎomíng","given name")],
                   note: "In Chinese, surname always comes first, then given name."),
        ])

        let lesson4 = Lesson(order: 4, title: "Compound Surnames", cards: [
            vocab("欧阳", "Ōuyáng", "Ouyang (two-character surname)", traditional: "歐陽", sfSymbol: "person.2.fill", emoji: "👥",
                  ex: "欧阳先生是著名学者。", exPinyin: "Ōuyáng xiānsheng shì zhùmíng xuézhě.", exMeaning: "Mr. Ouyang is a famous scholar."),
            vocab("司马", "Sīmǎ", "Sima (two-character surname)", traditional: "司馬", sfSymbol: "person.2.fill", emoji: "👥",
                  ex: "司马迁是历史学家。", exPinyin: "Sīmǎ Qiān shì lìshǐ xuéjiā.", exMeaning: "Sima Qian was a historian."),
            vocab("诸葛", "Zhūgě", "Zhuge (two-character surname)", traditional: "諸葛", sfSymbol: "person.2.fill", emoji: "👥",
                  ex: "诸葛亮很聪明。", exPinyin: "Zhūgě Liàng hěn cōngming.", exMeaning: "Zhuge Liang was very clever."),
            vocab("上官", "Shàngguān", "Shangguan (two-character surname)", sfSymbol: "person.2.fill", emoji: "👥",
                  ex: "上官女士很优秀。", exPinyin: "Shàngguān nǚshì hěn yōuxiù.", exMeaning: "Ms. Shangguan is excellent."),
            phrase("中国人姓在名前。", "Zhōngguórén xìng zài míng qián.", "Chinese people put surname before given name.",
                   scenario: .greetings, emoji: "🇨🇳", formality: .casual,
                   breakdown: [w("中国人","Zhōngguórén","Chinese people"), w("姓","xìng","surname"), w("在...前","zài...qián","before")]),
        ])

        return LearningTopic(slug: "chinese-surnames", title: "Chinese Surnames", subtitle: "Family names, marga, and how to address people",
                             category: .culture, lessons: [lesson1, lesson2, lesson3, lesson4],
                             estimatedMinutes: 20, sfSymbol: "building.columns.fill", emoji: "🏮", hanzi: "姓",
                             freeAccess: true)
    }

    // MARK: - Advanced HSK6

    private func hsk6Debate() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Expressing Opposing Views", cards: [
            vocab("辩解", "biànjiě", "justify/explain oneself", sfSymbol: "bubble.left.and.bubble.right", emoji: "💬",
                  ex: "他试图辩解自己的行为。", exPinyin: "Tā shìtú biànjiě zìjǐ de xíngwéi.", exMeaning: "He tried to justify his behavior.", pos: .verb),
            vocab("反驳", "fǎnbó", "refute/rebut", traditional: "反駁", sfSymbol: "arrow.uturn.left", emoji: "↩️",
                  ex: "她有力地反驳了对方的观点。", exPinyin: "Tā yǒulì de fǎnbó le duìfāng de guāndiǎn.", exMeaning: "She powerfully refuted the other party's view.", pos: .verb),
            vocab("阐明", "chǎnmíng", "clarify/expound", traditional: "闡明", sfSymbol: "light.beacon.max", emoji: "💡",
                  ex: "请阐明你的立场。", exPinyin: "Qǐng chǎnmíng nǐ de lìchǎng.", exMeaning: "Please clarify your position.", pos: .verb),
            vocab("异议", "yìyì", "objection/dissent", traditional: "異議", sfSymbol: "hand.raised", emoji: "✋",
                  ex: "对此我提出异议。", exPinyin: "Duì cǐ wǒ tíchū yìyì.", exMeaning: "I raise an objection to this."),
            vocab("直言", "zhíyán", "speak frankly/bluntly", sfSymbol: "megaphone.fill", emoji: "📢",
                  ex: "他直言不讳地说出了问题。", exPinyin: "Tā zhíyán bùhuì de shuōchū le wèntí.", exMeaning: "He spoke frankly about the problem.", pos: .verb),
            phrase("我不得不指出这个问题。", "Wǒ bùdébù zhǐchū zhège wèntí.", "I must point out this problem.",
                   scenario: .socialCasual, emoji: "👆", formality: .formal,
                   breakdown: [w("不得不","bùdébù","must/have no choice"), w("指出","zhǐchū","point out"), w("问题","wèntí","problem")]),
        ])
        return LearningTopic(slug: "hsk6-debate", title: "Formal Debate & Argument", subtitle: "Express opposition, refute and clarify formally",
                             category: .advanced, lessons: [lesson1],
                             estimatedMinutes: 8, sfSymbol: "bubble.left.and.bubble.right.fill", emoji: "⚖️", hanzi: "论",
                             freeAccess: true)
    }

    private func hsk6Leadership() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Governance & Decision Making", cards: [
            vocab("颁布", "bānbù", "promulgate/issue (law/decree)", traditional: "頒布", sfSymbol: "doc.plaintext.fill", emoji: "📜",
                  ex: "政府颁布了新法规。", exPinyin: "Zhèngfǔ bānbù le xīn fǎguī.", exMeaning: "The government promulgated new regulations.", pos: .verb),
            vocab("当局", "dāngjú", "authorities/the government", traditional: "當局", sfSymbol: "building.columns", emoji: "🏛️",
                  ex: "当局正在调查此事。", exPinyin: "Dāngjú zhèngzài diàochá cǐ shì.", exMeaning: "The authorities are investigating this matter."),
            vocab("处置", "chǔzhì", "handle/dispose of/deal with", traditional: "處置", sfSymbol: "hammer.fill", emoji: "🔨",
                  ex: "妥善处置了这个问题。", exPinyin: "Tuǒshàn chǔzhì le zhège wèntí.", exMeaning: "The matter was handled properly.", pos: .verb),
            vocab("调解", "tiáojiě", "mediate/reconcile", traditional: "調解", sfSymbol: "arrow.left.and.right", emoji: "🤝",
                  ex: "双方通过调解达成协议。", exPinyin: "Shuāngfāng tōngguò tiáojiě dáchéng xiéyì.", exMeaning: "Both sides reached an agreement through mediation.", pos: .verb),
            vocab("主权", "zhǔquán", "sovereignty", traditional: "主權", sfSymbol: "flag.fill", emoji: "🏴",
                  ex: "维护国家主权是首要任务。", exPinyin: "Wéihù guójiā zhǔquán shì shǒuyào rènwù.", exMeaning: "Safeguarding national sovereignty is the primary task."),
            vocab("卓越", "zhuóyuè", "outstanding/excellent", sfSymbol: "star.fill", emoji: "⭐",
                  ex: "他做出了卓越的贡献。", exPinyin: "Tā zuòchū le zhuóyuè de gòngxiàn.", exMeaning: "He made outstanding contributions.", pos: .adjective),
        ])
        return LearningTopic(slug: "hsk6-leadership", title: "Leadership & Governance", subtitle: "Formal vocabulary for authority and decision-making",
                             category: .advanced, lessons: [lesson1],
                             estimatedMinutes: 8, sfSymbol: "building.columns.fill", emoji: "🏛️", hanzi: "政",
                             freeAccess: true)
    }

    private func hsk6Ethics() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Character & Personal Values", cards: [
            vocab("廉洁", "liánjié", "incorruptible/honest/clean", traditional: "廉潔", sfSymbol: "checkmark.seal.fill", emoji: "✨",
                  ex: "廉洁自律是做官的基本要求。", exPinyin: "Liánjié zìlǜ shì zuōguān de jīběn yāoqiú.", exMeaning: "Integrity and self-discipline are basic requirements for officials.", pos: .adjective),
            vocab("品格", "pǐngé", "character/moral quality", sfSymbol: "heart.fill", emoji: "💎",
                  ex: "他的品格深受人们尊重。", exPinyin: "Tā de pǐngé shēn shòu rénmen zūnzhòng.", exMeaning: "His character is deeply respected by people."),
            vocab("道义", "dàoyì", "morality and justice", traditional: "道義", sfSymbol: "scale.3d", emoji: "⚖️",
                  ex: "这是道义上的责任。", exPinyin: "Zhè shì dàoyì shàng de zérèn.", exMeaning: "This is a moral obligation."),
            vocab("修养", "xiūyǎng", "self-cultivation/personal refinement", sfSymbol: "leaf.fill", emoji: "🌿",
                  ex: "提高个人修养很重要。", exPinyin: "Tígāo gèrén xiūyǎng hěn zhòngyào.", exMeaning: "Improving personal cultivation is important."),
            vocab("尊严", "zūnyán", "dignity/self-respect", traditional: "尊嚴", sfSymbol: "crown.fill", emoji: "👑",
                  ex: "每个人都有维护尊严的权利。", exPinyin: "Měi gè rén dōu yǒu wéihù zūnyán de quánlì.", exMeaning: "Everyone has the right to maintain their dignity."),
            vocab("诚信", "chéngxìn", "integrity/good faith", traditional: "誠信", sfSymbol: "hand.raised.fill", emoji: "🤝",
                  ex: "诚信是做人的根本。", exPinyin: "Chéngxìn shì zuòrén de gēnběn.", exMeaning: "Integrity is the foundation of being a person."),
        ])
        return LearningTopic(slug: "hsk6-ethics", title: "Character & Ethics", subtitle: "Personal values, integrity and moral vocabulary",
                             category: .advanced, lessons: [lesson1],
                             estimatedMinutes: 8, sfSymbol: "heart.fill", emoji: "💎", hanzi: "德",
                             freeAccess: true)
    }

    private func hsk6Crisis() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Crisis & Difficult Situations", cards: [
            vocab("挫折", "cuòzhé", "setback/frustration", sfSymbol: "arrow.down.circle", emoji: "📉",
                  ex: "面对挫折不能放弃。", exPinyin: "Miànduì cuòzhé bù néng fàngqì.", exMeaning: "You cannot give up when facing setbacks."),
            vocab("遭遇", "zāoyù", "encounter/suffer (bad event)", sfSymbol: "exclamationmark.triangle.fill", emoji: "⚠️",
                  ex: "他遭遇了严重的困难。", exPinyin: "Tā zāoyù le yánzhòng de kùnnán.", exMeaning: "He encountered serious difficulties.", pos: .verb),
            vocab("困境", "kùnjìng", "difficult situation/predicament", sfSymbol: "lock.fill", emoji: "🔒",
                  ex: "如何走出困境是关键。", exPinyin: "Rúhé zǒuchū kùnjìng shì guānjiàn.", exMeaning: "How to get out of the predicament is key."),
            vocab("阻碍", "zǔ'ài", "obstruct/hinder/obstacle", traditional: "阻礙", sfSymbol: "xmark.circle.fill", emoji: "🚧",
                  ex: "这些因素阻碍了发展。", exPinyin: "Zhèxiē yīnsù zǔ'ài le fāzhǎn.", exMeaning: "These factors hindered development.", pos: .verb),
            vocab("化解", "huàjiě", "dissolve/resolve/defuse", sfSymbol: "checkmark.circle.fill", emoji: "✅",
                  ex: "成功化解了这次危机。", exPinyin: "Chénggōng huàjiě le zhè cì wēijī.", exMeaning: "Successfully defused this crisis.", pos: .verb),
            vocab("振奋", "zhènfèn", "inspire/invigorate/exciting", traditional: "振奮", sfSymbol: "bolt.fill", emoji: "⚡",
                  ex: "这个消息令人振奋。", exPinyin: "Zhège xiāoxi lìng rén zhènfèn.", exMeaning: "This news is very inspiring.", pos: .verb),
        ])
        return LearningTopic(slug: "hsk6-crisis", title: "Crisis & Conflict", subtitle: "Describing difficult situations and overcoming them",
                             category: .advanced, lessons: [lesson1],
                             estimatedMinutes: 8, sfSymbol: "exclamationmark.triangle.fill", emoji: "🌊", hanzi: "危",
                             freeAccess: true)
    }

    private func hsk6Idioms() -> LearningTopic {
        let lesson1 = Lesson(order: 1, title: "Essential 成语 (Chéngyǔ)", cards: [
            vocab("根深蒂固", "gēnshēn dìgù", "deep-rooted/firmly established", sfSymbol: "tree.fill", emoji: "🌳",
                  ex: "这种观念根深蒂固。", exPinyin: "Zhè zhǒng guānniàn gēnshēn dìgù.", exMeaning: "This concept is deeply rooted.", pos: .phrase),
            vocab("精益求精", "jīngyì qiújīng", "constantly improve/strive for perfection", sfSymbol: "star.fill", emoji: "⭐",
                  ex: "工匠精神就是精益求精。", exPinyin: "Gōngjiàng jīngshén jiùshì jīngyì qiújīng.", exMeaning: "The craftsman spirit is to constantly strive for perfection.", pos: .phrase),
            vocab("举足轻重", "jǔzú qīngzhòng", "play a decisive role/of great importance", sfSymbol: "scale.3d", emoji: "⚖️",
                  ex: "他在公司中举足轻重。", exPinyin: "Tā zài gōngsī zhōng jǔzú qīngzhòng.", exMeaning: "He plays a decisive role in the company.", pos: .phrase),
            vocab("深思熟虑", "shēnsī shúlǜ", "think deeply and carefully/deliberate", traditional: "深思熟慮", sfSymbol: "brain.head.profile", emoji: "🧠",
                  ex: "做决定前要深思熟虑。", exPinyin: "Zuò juédìng qián yào shēnsī shúlǜ.", exMeaning: "Before making a decision, think deeply and carefully.", pos: .phrase),
            vocab("脱颖而出", "tuōyǐng ér chū", "stand out from the crowd", traditional: "脫穎而出", sfSymbol: "sparkles", emoji: "✨",
                  ex: "他在比赛中脱颖而出。", exPinyin: "Tā zài bǐsài zhōng tuōyǐng ér chū.", exMeaning: "He stood out in the competition.", pos: .phrase),
            vocab("一鸣惊人", "yīmíng jīngrén", "amaze the world with one feat", traditional: "一鳴驚人", sfSymbol: "bolt.fill", emoji: "🦅",
                  ex: "他的作品一鸣惊人。", exPinyin: "Tā de zuòpǐn yīmíng jīngrén.", exMeaning: "His work amazed everyone.", pos: .phrase),
        ])
        return LearningTopic(slug: "hsk6-idioms", title: "Advanced Idioms (成语)", subtitle: "Essential 4-character expressions for HSK6",
                             category: .advanced, lessons: [lesson1],
                             estimatedMinutes: 10, sfSymbol: "text.quote", emoji: "📚",
                             freeAccess: true)
    }
}
