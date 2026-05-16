//
//  ChineseCharacterDatabase.swift
//  cangjie
//

import Foundation
import SwiftUI
import Combine

// MARK: - Entry model used only for database definition
private struct Entry {
    let simplified: String
    let traditional: String?
    let pinyin: String
    let meaning: String
    let examples: [(String, String)]  // (phrase, english meaning)

    init(_ simplified: String, _ pinyin: String, _ meaning: String,
         traditional: String? = nil, examples: [(String, String)] = []) {
        self.simplified = simplified
        self.traditional = traditional
        self.pinyin = pinyin
        self.meaning = meaning
        self.examples = examples
    }
}

// MARK: - Database
class ChineseCharacterDatabase: ObservableObject {
    static let shared = ChineseCharacterDatabase()

    @Published var characters: [ChineseCharacter] = []
    @Published var isLoading = true
    private var characterLookup: [String: ChineseCharacter] = [:]

    private static let strokeTypes: [StrokeData.StrokeType] = [.horizontal, .vertical, .leftFalling, .rightFalling, .turning]
    private static let prebuiltStrokes: [[StrokeData]] = (1...12).map { count in
        (1...count).map { i in
            StrokeData(order: i, path: "M\(i*5),\(i*5) L\(i*5+20),\(i*5+20)", type: strokeTypes[i % strokeTypes.count])
        }
    }

    private init() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            let built = self.buildCharacters()
            let lookup = Dictionary(built.map { ($0.character, $0) }, uniquingKeysWith: { first, _ in first })
            DispatchQueue.main.async {
                self.characters = built
                self.characterLookup = lookup
                self.isLoading = false
            }
        }
    }

    func findCharacter(_ char: String) -> ChineseCharacter? { characterLookup[char] }

    func searchCharacters(by query: String) -> [ChineseCharacter] {
        let q = query.lowercased()
        return characters.filter {
            $0.character.contains(query) ||
            ($0.traditional ?? "").contains(query) ||
            $0.pinyin.lowercased().contains(q) ||
            $0.meaning.lowercased().contains(q)
        }
    }

    func getCharactersByDifficulty(_ level: ChineseCharacter.DifficultyLevel) -> [ChineseCharacter] {
        characters.filter { $0.difficulty == level }
    }

    private func strokes(_ count: Int) -> [StrokeData] {
        Self.prebuiltStrokes[min(count, 12) - 1]
    }

    private func make(_ entry: Entry, difficulty: ChineseCharacter.DifficultyLevel, strokeCount: Int) -> ChineseCharacter {
        ChineseCharacter(
            character: entry.simplified,
            traditional: entry.traditional,
            pinyin: entry.pinyin,
            meaning: entry.meaning,
            strokes: strokes(strokeCount),
            radicals: [],
            examples: entry.examples.map { Example(phrase: $0.0, meaning: $0.1) },
            difficulty: difficulty
        )
    }

    private func buildCharacters() -> [ChineseCharacter] {
        let hsk1 = beginner().map { make($0, difficulty: .beginner, strokeCount: 5) }
        let hsk2 = intermediate().map { make($0, difficulty: .intermediate, strokeCount: 7) }
        let hsk3 = advanced().map { make($0, difficulty: .advanced, strokeCount: 9) }
        return hsk1 + hsk2 + hsk3
    }

    // MARK: - HSK 1 Beginner
    private func beginner() -> [Entry] { [
        Entry("爱", "ài", "love", traditional: "愛", examples: [("爱人", "lover/spouse"), ("可爱", "cute/adorable"), ("爱好", "hobby/interest")]),
        Entry("八", "bā", "eight", examples: [("八月", "August"), ("八十", "eighty"), ("第八", "eighth")]),
        Entry("爸", "bà", "dad", examples: [("爸爸", "dad/father"), ("老爸", "old man/dad"), ("爸妈", "mom and dad")]),
        Entry("杯", "bēi", "cup", examples: [("杯子", "cup/glass"), ("茶杯", "teacup"), ("一杯", "one cup")]),
        Entry("北", "běi", "north", examples: [("北京", "Beijing"), ("北方", "the north"), ("北边", "northern side")]),
        Entry("本", "běn", "volume/book", examples: [("本子", "notebook"), ("课本", "textbook"), ("一本", "one volume")]),
        Entry("不", "bù", "not", examples: [("不是", "is not"), ("不好", "not good"), ("不对", "incorrect")]),
        Entry("菜", "cài", "dish/vegetable", examples: [("菜单", "menu"), ("蔬菜", "vegetables"), ("中国菜", "Chinese cuisine")]),
        Entry("茶", "chá", "tea", examples: [("茶水", "tea/hot water"), ("绿茶", "green tea"), ("红茶", "black tea")]),
        Entry("吃", "chī", "eat", examples: [("吃饭", "eat a meal"), ("吃东西", "eat something"), ("好吃", "delicious")]),
        Entry("打", "dǎ", "hit/play", examples: [("打电话", "make a phone call"), ("打球", "play ball"), ("打人", "hit someone")]),
        Entry("大", "dà", "big", examples: [("大学", "university"), ("大人", "adult"), ("大家", "everyone")]),
        Entry("的", "de", "particle", examples: [("我的", "mine/my"), ("你的", "yours/your"), ("他的", "his")]),
        Entry("点", "diǎn", "o'clock/point", traditional: "點", examples: [("几点", "what time"), ("一点", "a little/one o'clock"), ("点心", "dim sum/snack")]),
        Entry("电", "diàn", "electricity", traditional: "電", examples: [("电话", "telephone"), ("电视", "television"), ("电脑", "computer")]),
        Entry("东", "dōng", "east", traditional: "東", examples: [("东方", "the East"), ("东西", "things/stuff"), ("东京", "Tokyo")]),
        Entry("都", "dōu", "all/both", examples: [("都是", "all are"), ("都好", "all good"), ("我都", "I all/I both")]),
        Entry("对", "duì", "correct", traditional: "對", examples: [("对不起", "sorry/excuse me"), ("不对", "wrong/incorrect"), ("对了", "that's right")]),
        Entry("多", "duō", "many", examples: [("多少", "how many/how much"), ("很多", "a lot"), ("多大", "how big/how old")]),
        Entry("儿", "ér", "son/child", traditional: "兒", examples: [("儿子", "son"), ("儿女", "children"), ("孩儿", "child/kid")]),
        Entry("二", "èr", "two", examples: [("二月", "February"), ("第二", "second"), ("二十", "twenty")]),
        Entry("饭", "fàn", "meal/rice", traditional: "飯", examples: [("吃饭", "eat a meal"), ("饭店", "restaurant/hotel"), ("米饭", "cooked rice")]),
        Entry("分", "fēn", "minute/cent", examples: [("几分", "how many minutes"), ("十分", "ten minutes/very"), ("分钟", "minute")]),
        Entry("高兴", "gāoxìng", "happy", traditional: "高興", examples: [("很高兴", "very happy"), ("高兴了", "became happy"), ("不高兴", "unhappy")]),
        Entry("个", "gè", "measure word", traditional: "個", examples: [("一个", "one (thing)"), ("两个", "two (things)"), ("几个", "how many")]),
        Entry("工作", "gōngzuò", "work", examples: [("工作了", "started working"), ("找工作", "look for a job"), ("工作人", "worker/staff")]),
        Entry("狗", "gǒu", "dog", examples: [("小狗", "puppy/small dog"), ("狗狗", "doggy"), ("大狗", "big dog")]),
        Entry("汉语", "hànyǔ", "Chinese", traditional: "漢語", examples: [("学汉语", "study Chinese"), ("说汉语", "speak Chinese"), ("汉语书", "Chinese textbook")]),
        Entry("好", "hǎo", "good", examples: [("你好", "hello"), ("很好", "very good"), ("好人", "good person")]),
        Entry("号", "hào", "number/date", traditional: "號", examples: [("几号", "what date/number"), ("号码", "number/code"), ("一号", "first/number one")]),
        Entry("喝", "hē", "drink", examples: [("喝水", "drink water"), ("喝茶", "drink tea"), ("喝酒", "drink alcohol")]),
        Entry("和", "hé", "and", examples: [("你和我", "you and me"), ("和平", "peace"), ("和好", "reconcile/make up")]),
        Entry("很", "hěn", "very", examples: [("很好", "very good"), ("很多", "very many"), ("很大", "very big")]),
        Entry("后", "hòu", "after/behind", traditional: "後", examples: [("后天", "day after tomorrow"), ("后面", "behind/in the back"), ("以后", "afterwards/in future")]),
        Entry("回", "huí", "return", examples: [("回家", "go home"), ("回来", "come back"), ("回去", "go back")]),
        Entry("会", "huì", "can/will", traditional: "會", examples: [("会说", "can speak"), ("不会", "cannot/will not"), ("学会", "learn to/master")]),
        Entry("几", "jǐ", "how many", traditional: "幾", examples: [("几个", "how many"), ("几点", "what time"), ("几月", "which month")]),
        Entry("家", "jiā", "home/family", examples: [("回家", "go home"), ("家人", "family members"), ("我家", "my home")]),
        Entry("叫", "jiào", "call/named", examples: [("叫什么", "called what/what's the name"), ("我叫", "my name is"), ("叫人", "call someone")]),
        Entry("今天", "jīntiān", "today", examples: [("今天好", "today is good"), ("今天几号", "what date today"), ("今天天气", "today's weather")]),
        Entry("九", "jiǔ", "nine", examples: [("九月", "September"), ("九十", "ninety"), ("第九", "ninth")]),
        Entry("开", "kāi", "open/drive", traditional: "開", examples: [("开门", "open the door"), ("开车", "drive a car"), ("开始", "begin/start")]),
        Entry("看", "kàn", "look/read", examples: [("看书", "read a book"), ("看见", "see/catch sight of"), ("看电视", "watch TV")]),
        Entry("块", "kuài", "yuan/piece", traditional: "塊", examples: [("一块", "one yuan/one piece"), ("两块钱", "two yuan"), ("块头", "build/size of body")]),
        Entry("来", "lái", "come", traditional: "來", examples: [("来了", "has come/arrived"), ("过来", "come over"), ("回来", "come back")]),
        Entry("老师", "lǎoshī", "teacher", traditional: "老師", examples: [("老师好", "hello teacher"), ("我的老师", "my teacher"), ("汉语老师", "Chinese teacher")]),
        Entry("了", "le", "particle", examples: [("来了", "has come"), ("好了", "done/okay now"), ("去了", "has gone")]),
        Entry("冷", "lěng", "cold", examples: [("很冷", "very cold"), ("天冷", "the weather is cold"), ("冷水", "cold water")]),
        Entry("里", "lǐ", "inside", traditional: "裡", examples: [("里面", "inside"), ("家里", "inside the house"), ("心里", "in one's heart")]),
        Entry("六", "liù", "six", examples: [("六月", "June"), ("六十", "sixty"), ("第六", "sixth")]),
        Entry("妈", "mā", "mom", traditional: "媽", examples: [("妈妈", "mom/mother"), ("老妈", "old lady/mom"), ("妈妈好", "hello mom")]),
        Entry("吗", "ma", "question particle", traditional: "嗎", examples: [("是吗", "is that so?"), ("好吗", "is that okay?"), ("来吗", "are you coming?")]),
        Entry("买", "mǎi", "buy", traditional: "買", examples: [("买东西", "go shopping"), ("买书", "buy books"), ("买菜", "buy groceries")]),
        Entry("猫", "māo", "cat", traditional: "貓", examples: [("小猫", "kitten/small cat"), ("猫咪", "kitty"), ("大猫", "big cat")]),
        Entry("没", "méi", "not have", examples: [("没有", "do not have"), ("没来", "did not come"), ("没好", "not yet recovered")]),
        Entry("米", "mǐ", "rice/meter", examples: [("米饭", "cooked rice"), ("白米", "white rice"), ("一米", "one meter")]),
        Entry("名字", "míngzi", "name", examples: [("你的名字", "your name"), ("我的名字", "my name"), ("叫什么名字", "what is the name")]),
        Entry("明天", "míngtiān", "tomorrow", examples: [("明天见", "see you tomorrow"), ("明天好", "tomorrow will be good"), ("明天来", "come tomorrow")]),
        Entry("哪", "nǎ", "which", examples: [("哪个", "which one"), ("哪里", "where"), ("哪天", "which day")]),
        Entry("那", "nà", "that", examples: [("那个", "that one"), ("那里", "over there"), ("那天", "that day")]),
        Entry("呢", "ne", "particle", examples: [("你呢", "what about you?"), ("他呢", "what about him?"), ("好呢", "alright then")]),
        Entry("能", "néng", "can/able", examples: [("能来", "can come"), ("不能", "cannot"), ("能说", "can speak")]),
        Entry("你", "nǐ", "you", examples: [("你好", "hello"), ("你们", "you all/you guys"), ("你的", "yours/your")]),
        Entry("年", "nián", "year", examples: [("今年", "this year"), ("明年", "next year"), ("去年", "last year")]),
        Entry("女", "nǚ", "female", examples: [("女人", "woman"), ("女孩", "girl"), ("女生", "female student")]),
        Entry("朋友", "péngyou", "friend", examples: [("好朋友", "good friend"), ("我的朋友", "my friend"), ("老朋友", "old friend")]),
        Entry("漂亮", "piàoliang", "beautiful", examples: [("很漂亮", "very beautiful"), ("真漂亮", "truly beautiful"), ("漂亮的", "beautiful (adj)")]),
        Entry("苹果", "píngguǒ", "apple", traditional: "蘋果", examples: [("吃苹果", "eat an apple"), ("苹果汁", "apple juice"), ("红苹果", "red apple")]),
        Entry("七", "qī", "seven", examples: [("七月", "July"), ("七十", "seventy"), ("第七", "seventh")]),
        Entry("钱", "qián", "money", traditional: "錢", examples: [("多少钱", "how much money"), ("有钱", "wealthy/have money"), ("花钱", "spend money")]),
        Entry("前", "qián", "front/before", examples: [("前面", "in front"), ("以前", "before/in the past"), ("前天", "day before yesterday")]),
        Entry("去", "qù", "go", examples: [("去哪", "where are you going"), ("去了", "has gone"), ("去吧", "let's go/go ahead")]),
        Entry("热", "rè", "hot", traditional: "熱", examples: [("很热", "very hot"), ("天热", "the weather is hot"), ("热水", "hot water")]),
        Entry("人", "rén", "person", examples: [("大人", "adult"), ("好人", "good person"), ("中国人", "Chinese person")]),
        Entry("认识", "rènshi", "know/recognize", traditional: "認識", examples: [("认识你", "nice to meet you"), ("不认识", "do not know/recognize"), ("认识了", "got acquainted")]),
        Entry("日", "rì", "day/sun", examples: [("日本", "Japan"), ("星期日", "Sunday"), ("日子", "days/life")]),
        Entry("三", "sān", "three", examples: [("三月", "March"), ("三十", "thirty"), ("第三", "third")]),
        Entry("商店", "shāngdiàn", "shop", traditional: "商店", examples: [("去商店", "go to the shop"), ("商店里", "inside the shop"), ("大商店", "big shop")]),
        Entry("上", "shàng", "up/on", examples: [("上面", "on top/above"), ("上去", "go up"), ("上课", "attend class")]),
        Entry("少", "shǎo", "few/less", examples: [("多少", "how much/how many"), ("很少", "very few"), ("少人", "few people")]),
        Entry("谁", "shuí", "who", traditional: "誰", examples: [("是谁", "who is it"), ("谁来", "who is coming"), ("谁的", "whose")]),
        Entry("什么", "shénme", "what", traditional: "什麼", examples: [("什么事", "what matter"), ("什么时候", "when/what time"), ("叫什么", "called what")]),
        Entry("时候", "shíhou", "time/when", traditional: "時候", examples: [("什么时候", "when/what time"), ("那时候", "at that time"), ("到时候", "when the time comes")]),
        Entry("是", "shì", "to be", examples: [("我是", "I am"), ("这是", "this is"), ("不是", "is not")]),
        Entry("书", "shū", "book", traditional: "書", examples: [("看书", "read a book"), ("买书", "buy books"), ("书本", "books")]),
        Entry("水", "shuǐ", "water", examples: [("喝水", "drink water"), ("水果", "fruit"), ("河水", "river water")]),
        Entry("睡觉", "shuìjiào", "sleep", traditional: "睡覺", examples: [("去睡觉", "go to sleep"), ("睡觉了", "gone to sleep"), ("没睡觉", "did not sleep")]),
        Entry("说", "shuō", "speak", traditional: "說", examples: [("说话", "speak/talk"), ("说汉语", "speak Chinese"), ("说什么", "say what")]),
        Entry("四", "sì", "four", examples: [("四月", "April"), ("四十", "forty"), ("第四", "fourth")]),
        Entry("岁", "suì", "year old", traditional: "歲", examples: [("几岁", "how old"), ("十岁", "ten years old"), ("岁数", "age/years")]),
        Entry("他", "tā", "he", examples: [("他是", "he is"), ("他的", "his"), ("他们", "they/them")]),
        Entry("她", "tā", "she", examples: [("她是", "she is"), ("她的", "hers/her"), ("她们", "they (female)")]),
        Entry("太", "tài", "too/very", examples: [("太好了", "great/too good"), ("太多", "too many"), ("太大", "too big")]),
        Entry("天气", "tiānqì", "weather", traditional: "天氣", examples: [("天气好", "nice weather"), ("天气冷", "cold weather"), ("今天天气", "today's weather")]),
        Entry("听", "tīng", "listen", traditional: "聽", examples: [("听说", "heard that/reportedly"), ("听音乐", "listen to music"), ("好听", "pleasant to hear")]),
        Entry("同学", "tóngxué", "classmate", traditional: "同學", examples: [("我的同学", "my classmate"), ("好同学", "good classmate"), ("同学们", "classmates (plural)")]),
        Entry("我", "wǒ", "I/me", examples: [("我是", "I am"), ("我的", "mine/my"), ("我们", "we/us")]),
        Entry("我们", "wǒmen", "we/us", traditional: "我們", examples: [("我们好", "we are good"), ("我们去", "we go"), ("我们的", "our/ours")]),
        Entry("五", "wǔ", "five", examples: [("五月", "May"), ("五十", "fifty"), ("第五", "fifth")]),
        Entry("喜欢", "xǐhuan", "like", traditional: "喜歡", examples: [("很喜欢", "really like"), ("喜欢你", "like you"), ("不喜欢", "don't like")]),
        Entry("下", "xià", "down/next", examples: [("下面", "below/underneath"), ("下去", "go down"), ("下课", "class dismissed")]),
        Entry("先生", "xiānsheng", "Mr/husband", examples: [("先生好", "hello sir"), ("我先生", "my husband"), ("王先生", "Mr. Wang")]),
        Entry("现在", "xiànzài", "now", traditional: "現在", examples: [("现在好", "good now"), ("现在去", "go now"), ("现在几点", "what time is it now")]),
        Entry("想", "xiǎng", "think/want", examples: [("我想", "I want/I think"), ("想要", "want to"), ("想起", "recall/think of")]),
        Entry("小", "xiǎo", "small", examples: [("小学", "primary school"), ("小人", "small person/villain"), ("大小", "size")]),
        Entry("小姐", "xiǎojie", "Miss/young lady", examples: [("小姐好", "hello miss"), ("王小姐", "Miss Wang"), ("服务小姐", "service lady")]),
        Entry("些", "xiē", "some", examples: [("一些", "some/a few"), ("这些", "these"), ("那些", "those")]),
        Entry("学生", "xuésheng", "student", traditional: "學生", examples: [("大学生", "university student"), ("学生们", "students"), ("好学生", "good student")]),
        Entry("学习", "xuéxí", "study", traditional: "學習", examples: [("学习汉语", "study Chinese"), ("好好学习", "study hard"), ("学习了", "studied/has studied")]),
        Entry("学校", "xuéxiào", "school", traditional: "學校", examples: [("去学校", "go to school"), ("我的学校", "my school"), ("学校里", "inside the school")]),
        Entry("一", "yī", "one", examples: [("一月", "January"), ("第一", "first"), ("一个", "one (thing)")]),
        Entry("医生", "yīshēng", "doctor", traditional: "醫生", examples: [("看医生", "see a doctor"), ("好医生", "good doctor"), ("医生来了", "the doctor came")]),
        Entry("医院", "yīyuàn", "hospital", traditional: "醫院", examples: [("去医院", "go to the hospital"), ("在医院", "at the hospital"), ("医院里", "inside the hospital")]),
        Entry("椅子", "yǐzi", "chair", examples: [("坐椅子", "sit on a chair"), ("椅子上", "on the chair"), ("一把椅子", "one chair")]),
        Entry("有", "yǒu", "have", examples: [("有没有", "have or not"), ("我有", "I have"), ("没有", "don't have")]),
        Entry("月", "yuè", "month/moon", examples: [("几月", "which month"), ("月亮", "the moon"), ("上个月", "last month")]),
        Entry("再见", "zàijiàn", "goodbye", traditional: "再見", examples: [("再见了", "goodbye"), ("说再见", "say goodbye"), ("再见朋友", "goodbye friend")]),
        Entry("怎么", "zěnme", "how", traditional: "怎麼", examples: [("怎么样", "how is it/what's it like"), ("怎么了", "what happened"), ("怎么去", "how to get there")]),
        Entry("这", "zhè", "this", traditional: "這", examples: [("这个", "this one"), ("这里", "here"), ("这是", "this is")]),
        Entry("中国", "zhōngguó", "China", traditional: "中國", examples: [("去中国", "go to China"), ("中国人", "Chinese person"), ("在中国", "in China")]),
        Entry("中午", "zhōngwǔ", "noon", examples: [("中午了", "it's noon"), ("中午吃", "eat at noon"), ("中午好", "good afternoon")]),
        Entry("住", "zhù", "live/reside", examples: [("住在", "live at"), ("住哪", "live where"), ("住了", "has lived/stayed")]),
        Entry("桌子", "zhuōzi", "table", examples: [("桌子上", "on the table"), ("一张桌子", "one table"), ("饭桌", "dining table")]),
        Entry("字", "zì", "character/word", examples: [("汉字", "Chinese character"), ("写字", "write characters"), ("字典", "dictionary")]),
        Entry("昨天", "zuótiān", "yesterday", examples: [("昨天了", "it was yesterday"), ("昨天来", "came yesterday"), ("昨天好", "yesterday was good")]),
        Entry("坐", "zuò", "sit/take", examples: [("坐下", "sit down"), ("坐车", "take a vehicle"), ("坐飞机", "take a plane")]),
        Entry("做", "zuò", "do/make", examples: [("做什么", "do what"), ("做饭", "cook a meal"), ("做好", "do well/finish")]),
    ]}

    // MARK: - HSK 2 Intermediate
    private func intermediate() -> [Entry] { [
        Entry("吧", "ba", "suggestion particle", examples: [("好吧", "alright then"), ("走吧", "let's go"), ("是吧", "right?/isn't it?")]),
        Entry("白", "bái", "white", examples: [("白色", "white color"), ("白天", "daytime"), ("白米", "white rice")]),
        Entry("百", "bǎi", "hundred", examples: [("一百", "one hundred"), ("百分", "percent"), ("几百", "several hundred")]),
        Entry("帮助", "bāngzhù", "help", traditional: "幫助", examples: [("帮助我", "help me"), ("需要帮助", "need help"), ("互相帮助", "help each other")]),
        Entry("报纸", "bàozhǐ", "newspaper", traditional: "報紙", examples: [("看报纸", "read the newspaper"), ("买报纸", "buy a newspaper"), ("一张报纸", "one newspaper")]),
        Entry("比", "bǐ", "compare", examples: [("比较", "comparatively/compare"), ("比你好", "better than you"), ("比赛", "competition/match")]),
        Entry("别", "bié", "don't/other", examples: [("别走", "don't leave"), ("别人", "other people"), ("别的", "other/else")]),
        Entry("宾馆", "bīnguǎn", "hotel", traditional: "賓館", examples: [("住宾馆", "stay at a hotel"), ("大宾馆", "big hotel"), ("五星宾馆", "five-star hotel")]),
        Entry("长", "cháng", "long", traditional: "長", examples: [("很长", "very long"), ("长城", "Great Wall"), ("长大", "grow up")]),
        Entry("唱歌", "chànggē", "sing", examples: [("唱歌了", "sang a song"), ("喜欢唱歌", "like to sing"), ("唱什么歌", "sing what song")]),
        Entry("出", "chū", "exit/out", examples: [("出来", "come out"), ("出去", "go out"), ("出门", "go out the door")]),
        Entry("穿", "chuān", "wear", examples: [("穿衣服", "wear clothes"), ("穿鞋", "wear shoes"), ("穿上", "put on")]),
        Entry("次", "cì", "time/occurrence", examples: [("一次", "once/one time"), ("几次", "how many times"), ("第一次", "the first time")]),
        Entry("从", "cóng", "from", traditional: "從", examples: [("从北京", "from Beijing"), ("从这里", "from here"), ("从小", "since childhood")]),
        Entry("错", "cuò", "wrong", traditional: "錯", examples: [("不错", "not bad/pretty good"), ("对不对", "right or wrong"), ("错了", "made a mistake")]),
        Entry("但是", "dànshì", "but", examples: [("但是好", "but it's good"), ("但是来", "but came"), ("虽然但是", "although...but")]),
        Entry("地方", "dìfang", "place", examples: [("这个地方", "this place"), ("什么地方", "what place"), ("好地方", "good place")]),
        Entry("弟弟", "dìdi", "younger brother", examples: [("我弟弟", "my younger brother"), ("弟弟来了", "younger brother arrived"), ("小弟弟", "little brother")]),
        Entry("第一", "dìyī", "first", examples: [("第一名", "first place"), ("第一次", "the first time"), ("第一个", "the first one")]),
        Entry("懂", "dǒng", "understand", examples: [("听懂", "understand by listening"), ("看懂", "understand by reading"), ("不懂", "don't understand")]),
        Entry("房间", "fángjiān", "room", traditional: "房間", examples: [("我的房间", "my room"), ("进房间", "enter the room"), ("大房间", "big room")]),
        Entry("非常", "fēicháng", "very/extremely", examples: [("非常好", "extremely good"), ("非常多", "extremely many"), ("非常喜欢", "like very much")]),
        Entry("服务员", "fúwùyuán", "waiter", traditional: "服務員", examples: [("服务员来了", "waiter is here"), ("叫服务员", "call the waiter"), ("谢谢服务员", "thank you waiter")]),
        Entry("高", "gāo", "tall/high", examples: [("很高", "very tall"), ("高兴", "happy/pleased"), ("高楼", "tall building")]),
        Entry("告诉", "gàosu", "tell", traditional: "告訴", examples: [("告诉我", "tell me"), ("告诉你", "tell you"), ("不告诉", "won't tell")]),
        Entry("哥哥", "gēge", "older brother", examples: [("我哥哥", "my older brother"), ("大哥哥", "big brother"), ("哥哥来了", "older brother arrived")]),
        Entry("给", "gěi", "give/for", traditional: "給", examples: [("给你", "give to you"), ("给我", "give to me"), ("送给", "give as a gift")]),
        Entry("公共汽车", "gōnggòngqìchē", "bus", traditional: "公共汽車", examples: [("坐公共汽车", "take the bus"), ("等公共汽车", "wait for the bus"), ("公共汽车站", "bus stop")]),
        Entry("公司", "gōngsī", "company", examples: [("在公司", "at the company"), ("我的公司", "my company"), ("大公司", "big company")]),
        Entry("贵", "guì", "expensive", traditional: "貴", examples: [("太贵", "too expensive"), ("很贵", "very expensive"), ("贵了", "got expensive")]),
        Entry("过", "guò", "pass/experience", traditional: "過", examples: [("过来", "come over"), ("过去", "pass by/the past"), ("经过", "pass through")]),
        Entry("归还", "guīhuán", "return (something)", traditional: "歸還", examples: [("归还书", "return a book"), ("归还了", "has been returned"), ("归还物品", "return items")]),
        Entry("还是", "háishi", "or/still", examples: [("你还是他", "you or him"), ("还是好", "still good"), ("还是来", "still came")]),
        Entry("孩子", "háizi", "child", examples: [("我的孩子", "my child"), ("小孩子", "small child"), ("孩子们", "children")]),
        Entry("好吃", "hǎochī", "delicious", examples: [("很好吃", "very delicious"), ("真好吃", "truly delicious"), ("好吃的", "something delicious")]),
        Entry("黑", "hēi", "black", examples: [("黑色", "black color"), ("黑白", "black and white"), ("黑夜", "dark night")]),
        Entry("红", "hóng", "red", traditional: "紅", examples: [("红色", "red color"), ("红旗", "red flag"), ("红灯", "red light")]),
        Entry("花", "huā", "flower/spend", examples: [("鲜花", "fresh flowers"), ("花钱", "spend money"), ("花时间", "spend time")]),
        Entry("欢迎", "huānyíng", "welcome", traditional: "歡迎", examples: [("欢迎来", "welcome to come"), ("热烈欢迎", "warm welcome"), ("欢迎你", "welcome you")]),
        Entry("还", "hái", "still/also", examples: [("还好", "still okay"), ("还来", "still coming"), ("还有", "there is also")]),
        Entry("黄", "huáng", "yellow", traditional: "黃", examples: [("黄色", "yellow color"), ("黄金", "gold"), ("黄河", "Yellow River")]),
        Entry("机场", "jīchǎng", "airport", traditional: "機場", examples: [("去机场", "go to the airport"), ("在机场", "at the airport"), ("机场里", "inside the airport")]),
        Entry("鸡蛋", "jīdàn", "egg", traditional: "雞蛋", examples: [("鸡蛋好吃", "eggs are delicious"), ("一个鸡蛋", "one egg"), ("炒鸡蛋", "scrambled eggs")]),
        Entry("件", "jiàn", "measure word (clothes)", examples: [("一件", "one piece/garment"), ("几件", "how many pieces"), ("件衣服", "a piece of clothing")]),
        Entry("教室", "jiàoshì", "classroom", examples: [("在教室", "in the classroom"), ("进教室", "enter the classroom"), ("我的教室", "my classroom")]),
        Entry("姐姐", "jiějie", "older sister", examples: [("我姐姐", "my older sister"), ("大姐姐", "big sister"), ("姐姐来了", "older sister arrived")]),
        Entry("介绍", "jièshào", "introduce", traditional: "介紹", examples: [("介绍一下", "let me introduce"), ("自我介绍", "self-introduction"), ("介绍朋友", "introduce a friend")]),
        Entry("进", "jìn", "enter", traditional: "進", examples: [("进来", "come in"), ("进去", "go in"), ("进门", "enter the door")]),
        Entry("近", "jìn", "near/close", examples: [("很近", "very close"), ("附近", "nearby"), ("近了", "closer now")]),
        Entry("就", "jiù", "then/only", examples: [("就来", "will come right away"), ("就是", "exactly/that's right"), ("就好", "then it's fine")]),
        Entry("觉得", "juéde", "feel/think", traditional: "覺得", examples: [("我觉得", "I think/I feel"), ("觉得好", "feel good"), ("觉得对", "think it's right")]),
        Entry("可以", "kěyǐ", "may/can", examples: [("可以来", "may come"), ("不可以", "may not/cannot"), ("可以吗", "may I?/is it okay?")]),
        Entry("课", "kè", "class/lesson", traditional: "課", examples: [("上课", "attend class"), ("下课", "class dismissed"), ("课本", "textbook")]),
        Entry("快", "kuài", "fast", examples: [("很快", "very fast"), ("快来", "come quickly"), ("快乐", "happy/joyful")]),
        Entry("快乐", "kuàilè", "happy/joyful", traditional: "快樂", examples: [("快乐了", "became happy"), ("很快乐", "very happy"), ("生日快乐", "happy birthday")]),
        Entry("离", "lí", "away from", traditional: "離", examples: [("离开", "leave/depart"), ("离这里", "away from here"), ("离家", "away from home")]),
        Entry("两", "liǎng", "two", traditional: "兩", examples: [("两个", "two (things)"), ("两天", "two days"), ("两次", "twice/two times")]),
        Entry("路", "lù", "road/way", examples: [("这条路", "this road"), ("走路", "walk on foot"), ("路上", "on the way")]),
        Entry("旅游", "lǚyóu", "travel/tourism", traditional: "旅遊", examples: [("去旅游", "go traveling"), ("旅游了", "went traveling"), ("喜欢旅游", "like to travel")]),
        Entry("满意", "mǎnyì", "satisfied", traditional: "滿意", examples: [("很满意", "very satisfied"), ("不满意", "dissatisfied"), ("满意了", "became satisfied")]),
        Entry("慢", "màn", "slow", examples: [("很慢", "very slow"), ("慢点", "slower/take it slow"), ("慢走", "walk slowly/take care")]),
        Entry("忙", "máng", "busy", examples: [("很忙", "very busy"), ("工作忙", "busy with work"), ("忙什么", "busy doing what")]),
        Entry("每", "měi", "every/each", examples: [("每天", "every day"), ("每个", "every one"), ("每次", "every time")]),
        Entry("妹妹", "mèimei", "younger sister", examples: [("我妹妹", "my younger sister"), ("小妹妹", "little sister"), ("妹妹来了", "younger sister arrived")]),
        Entry("门", "mén", "door/gate", traditional: "門", examples: [("开门", "open the door"), ("关门", "close the door"), ("门口", "doorway/entrance")]),
        Entry("面条", "miàntiáo", "noodles", traditional: "麵條", examples: [("吃面条", "eat noodles"), ("面条好吃", "noodles are delicious"), ("一碗面条", "a bowl of noodles")]),
        Entry("男", "nán", "male", examples: [("男人", "man"), ("男孩", "boy"), ("男生", "male student")]),
        Entry("您", "nín", "you (polite)", examples: [("您好", "hello (polite)"), ("谢谢您", "thank you (polite)"), ("请问您", "may I ask you (polite)")]),
        Entry("牛奶", "niúnǎi", "milk", examples: [("喝牛奶", "drink milk"), ("一杯牛奶", "a glass of milk"), ("牛奶好", "milk is good")]),
        Entry("旁边", "pángbiān", "beside/next to", traditional: "旁邊", examples: [("旁边是", "next to it is"), ("在旁边", "beside/next to"), ("我旁边", "next to me")]),
        Entry("跑步", "pǎobù", "run", examples: [("去跑步", "go running"), ("喜欢跑步", "like to run"), ("跑步了", "went running")]),
        Entry("便宜", "piányí", "cheap", examples: [("很便宜", "very cheap"), ("便宜点", "a bit cheaper"), ("不便宜", "not cheap")]),
        Entry("票", "piào", "ticket", examples: [("买票", "buy a ticket"), ("一张票", "one ticket"), ("车票", "train/bus ticket")]),
        Entry("妻子", "qīzi", "wife", examples: [("我妻子", "my wife"), ("好妻子", "good wife"), ("妻子来了", "wife arrived")]),
        Entry("起床", "qǐchuáng", "get up", examples: [("起床了", "got up"), ("几点起床", "what time to get up"), ("快起床", "get up quickly")]),
        Entry("晴", "qíng", "sunny", examples: [("天晴了", "sky cleared up"), ("晴天", "sunny day"), ("晴朗", "clear and sunny")]),
        Entry("去年", "qùnián", "last year", examples: [("去年好", "last year was good"), ("去年来", "came last year"), ("去年的", "last year's")]),
        Entry("让", "ràng", "let/allow", traditional: "讓", examples: [("让我", "let me"), ("让他", "let him"), ("不让", "won't allow")]),
        Entry("认为", "rènwéi", "think/believe", traditional: "認為", examples: [("我认为", "I think/believe"), ("认为对", "think it's right"), ("不认为", "don't think so")]),
        Entry("如果", "rúguǒ", "if", examples: [("如果好", "if good"), ("如果来", "if coming"), ("如果对", "if correct")]),
        Entry("上班", "shàngbān", "go to work", examples: [("上班了", "gone to work"), ("上班去", "going to work"), ("几点上班", "what time to start work")]),
        Entry("身体", "shēntǐ", "body/health", traditional: "身體", examples: [("身体好", "in good health"), ("注意身体", "take care of health"), ("我的身体", "my body/health")]),
        Entry("生病", "shēngbìng", "get sick", examples: [("生病了", "got sick"), ("不要生病", "don't get sick"), ("我生病", "I am sick")]),
        Entry("生日", "shēngrì", "birthday", examples: [("生日快乐", "happy birthday"), ("今天生日", "birthday is today"), ("我的生日", "my birthday")]),
        Entry("时间", "shíjiān", "time", traditional: "時間", examples: [("有时间", "have time"), ("没时间", "no time"), ("什么时间", "what time")]),
        Entry("事情", "shìqing", "matter/thing", examples: [("什么事情", "what matter"), ("有事情", "have something to do"), ("事情大", "big matter")]),
        Entry("手机", "shǒujī", "cell phone", traditional: "手機", examples: [("我的手机", "my cell phone"), ("打手机", "call a cell phone"), ("手机号", "cell phone number")]),
        Entry("送", "sòng", "send/give", examples: [("送你", "give to you"), ("送给", "give as a gift"), ("送礼", "give a gift")]),
        Entry("虽然", "suīrán", "although", traditional: "雖然", examples: [("虽然好", "although good"), ("虽然来", "although came"), ("虽然但是", "although...but")]),
        Entry("它", "tā", "it", examples: [("它是", "it is"), ("它的", "its"), ("喜欢它", "like it")]),
        Entry("踢足球", "tīzúqiú", "play football", examples: [("踢足球了", "played football"), ("喜欢踢足球", "like to play football"), ("去踢足球", "go play football")]),
        Entry("跳舞", "tiàowǔ", "dance", examples: [("去跳舞", "go dancing"), ("喜欢跳舞", "like to dance"), ("跳舞了", "danced")]),
        Entry("完", "wán", "finish", examples: [("做完", "finished doing"), ("看完", "finished watching/reading"), ("吃完", "finished eating")]),
        Entry("玩", "wán", "play", examples: [("玩什么", "play what"), ("好玩", "fun/interesting"), ("出去玩", "go out and play")]),
        Entry("晚上", "wǎnshang", "evening", examples: [("晚上好", "good evening"), ("今晚", "tonight"), ("晚上来", "come in the evening")]),
        Entry("位", "wèi", "measure word (person)", examples: [("一位", "one person (polite)"), ("几位", "how many people"), ("哪位", "which person")]),
        Entry("问", "wèn", "ask", traditional: "問", examples: [("问你", "ask you"), ("请问", "excuse me/may I ask"), ("问题", "question/problem")]),
        Entry("问题", "wèntí", "question/problem", traditional: "問題", examples: [("什么问题", "what problem"), ("有问题", "have a problem"), ("解决问题", "solve a problem")]),
        Entry("西", "xī", "west", examples: [("西方", "the West"), ("西边", "western side"), ("西餐", "Western cuisine")]),
        Entry("希望", "xīwàng", "hope/wish", traditional: "希望", examples: [("希望你", "hope that you"), ("我希望", "I hope"), ("有希望", "there is hope")]),
        Entry("新", "xīn", "new", examples: [("新的", "new one"), ("新年", "new year"), ("新来", "newly arrived")]),
        Entry("新闻", "xīnwén", "news", traditional: "新聞", examples: [("看新闻", "watch the news"), ("听新闻", "listen to the news"), ("新闻了", "it's in the news")]),
        Entry("姓", "xìng", "surname", examples: [("你姓什么", "what is your surname"), ("我姓王", "my surname is Wang"), ("姓名", "surname and given name")]),
        Entry("休息", "xiūxi", "rest", examples: [("去休息", "go rest"), ("休息了", "rested"), ("好好休息", "rest well")]),
        Entry("雪", "xuě", "snow", examples: [("下雪", "it is snowing"), ("雪白", "snow white"), ("雪山", "snow mountain")]),
        Entry("颜色", "yánsè", "color", traditional: "顏色", examples: [("什么颜色", "what color"), ("好看的颜色", "nice color"), ("喜欢什么颜色", "what color do you like")]),
        Entry("眼睛", "yǎnjing", "eyes", examples: [("大眼睛", "big eyes"), ("眼睛好", "good eyesight"), ("闭眼睛", "close one's eyes")]),
        Entry("要", "yào", "want/need", examples: [("我要", "I want"), ("要来", "need to come"), ("不要", "don't want/don't")]),
        Entry("也", "yě", "also/too", examples: [("我也", "I also"), ("也好", "also good"), ("也来", "also coming")]),
        Entry("已经", "yǐjīng", "already", traditional: "已經", examples: [("已经好", "already good"), ("已经来", "already came"), ("已经了", "already done")]),
        Entry("意思", "yìsi", "meaning/idea", examples: [("什么意思", "what does it mean"), ("没意思", "boring/no meaning"), ("好意思", "feel embarrassed to")]),
        Entry("因为", "yīnwèi", "because", traditional: "因為", examples: [("因为好", "because it's good"), ("因为来", "because of coming"), ("因为所以", "because...therefore")]),
        Entry("用", "yòng", "use", examples: [("用什么", "use what"), ("使用", "use/utilize"), ("好用", "easy to use")]),
        Entry("游泳", "yóuyǒng", "swim", examples: [("去游泳", "go swimming"), ("喜欢游泳", "like to swim"), ("游泳了", "went swimming")]),
        Entry("右边", "yòubiān", "right side", traditional: "右邊", examples: [("右边是", "on the right is"), ("在右边", "on the right side"), ("向右边", "toward the right")]),
        Entry("鱼", "yú", "fish", traditional: "魚", examples: [("吃鱼", "eat fish"), ("小鱼", "small fish"), ("金鱼", "goldfish")]),
        Entry("元", "yuán", "yuan (currency)", examples: [("一元", "one yuan"), ("几元", "how many yuan"), ("多少元", "how many yuan")]),
        Entry("远", "yuǎn", "far", traditional: "遠", examples: [("很远", "very far"), ("太远", "too far"), ("远了", "became farther")]),
        Entry("运动", "yùndòng", "exercise/sport", traditional: "運動", examples: [("做运动", "do exercise"), ("喜欢运动", "like sports"), ("运动了", "exercised")]),
        Entry("再", "zài", "again/then", examples: [("再见", "goodbye"), ("再来", "come again"), ("再说", "say again/talk later")]),
        Entry("在", "zài", "at/in", examples: [("在家", "at home"), ("在哪", "where are you"), ("在这里", "here/right here")]),
        Entry("早上", "zǎoshang", "morning", examples: [("早上好", "good morning"), ("早上来", "come in the morning"), ("今天早上", "this morning")]),
        Entry("丈夫", "zhàngfu", "husband", examples: [("我丈夫", "my husband"), ("好丈夫", "good husband"), ("丈夫来了", "husband arrived")]),
        Entry("找", "zhǎo", "look for", examples: [("找你", "look for you"), ("找到", "found/found it"), ("找什么", "looking for what")]),
        Entry("着", "zhe", "aspect particle", examples: [("看着", "watching/looking at"), ("走着", "walking along"), ("说着", "while saying")]),
        Entry("真", "zhēn", "really/true", examples: [("真好", "really good"), ("真的", "really/truly"), ("真来", "really coming")]),
        Entry("正在", "zhèngzài", "currently doing", examples: [("正在做", "currently doing"), ("正在来", "currently coming"), ("正在学", "currently studying")]),
        Entry("知道", "zhīdào", "know", traditional: "知道", examples: [("我知道", "I know"), ("不知道", "don't know"), ("知道了", "got it/understood")]),
        Entry("只", "zhǐ", "only/just", examples: [("只有", "only have"), ("只来", "only coming"), ("只是", "it's just/only")]),
        Entry("中文", "zhōngwén", "Chinese (written)", examples: [("学中文", "study Chinese"), ("说中文", "speak Chinese"), ("中文书", "Chinese book")]),
        Entry("准备", "zhǔnbèi", "prepare", traditional: "準備", examples: [("准备好", "ready/prepared"), ("做准备", "make preparations"), ("准备来", "prepare to come")]),
        Entry("自己", "zìjǐ", "oneself", examples: [("我自己", "myself"), ("你自己", "yourself"), ("自己来", "come by oneself")]),
        Entry("走", "zǒu", "walk/go", examples: [("走路", "walk on foot"), ("走了", "left/gone"), ("快走", "walk fast/hurry up")]),
        Entry("最", "zuì", "most", examples: [("最好", "the best"), ("最大", "the biggest"), ("最多", "the most")]),
        Entry("左边", "zuǒbiān", "left side", traditional: "左邊", examples: [("左边是", "on the left is"), ("在左边", "on the left side"), ("向左边", "toward the left")]),
    ]}

    // MARK: - HSK 3 Advanced
    private func advanced() -> [Entry] { [
        Entry("安静", "ānjìng", "quiet", traditional: "安靜", examples: [("很安静", "very quiet"), ("请安静", "please be quiet"), ("安静下来", "calm down/become quiet")]),
        Entry("把", "bǎ", "particle/handle", examples: [("把书", "take the book"), ("把它", "take it"), ("一把", "one handle/a handful")]),
        Entry("班", "bān", "class/shift", examples: [("上班", "go to work"), ("同班", "same class"), ("一班", "class one/first shift")]),
        Entry("搬", "bān", "move", examples: [("搬家", "move house"), ("搬来", "move here"), ("搬走", "move away")]),
        Entry("办法", "bànfǎ", "method/way", traditional: "辦法", examples: [("有办法", "have a way/solution"), ("什么办法", "what method"), ("好办法", "good solution")]),
        Entry("半", "bàn", "half", examples: [("一半", "one half"), ("半天", "half a day"), ("两点半", "two thirty")]),
        Entry("帮", "bāng", "help", traditional: "幫", examples: [("帮你", "help you"), ("帮忙", "lend a hand/help"), ("帮助", "assistance/help")]),
        Entry("变化", "biànhuà", "change", traditional: "變化", examples: [("有变化", "there is a change"), ("变化大", "big change"), ("产生变化", "undergo change")]),
        Entry("表示", "biǎoshì", "express/show", examples: [("表示感谢", "express gratitude"), ("表示同意", "indicate agreement"), ("表示什么", "express what")]),
        Entry("冰箱", "bīngxiāng", "refrigerator", examples: [("打开冰箱", "open the fridge"), ("冰箱里", "inside the fridge"), ("大冰箱", "big refrigerator")]),
        Entry("不但", "búdàn", "not only", examples: [("不但好", "not only good"), ("不但来", "not only came"), ("不但而且", "not only...but also")]),
        Entry("菜单", "càidān", "menu", traditional: "菜單", examples: [("看菜单", "look at the menu"), ("点菜单", "order from the menu"), ("服务员菜单", "waiter's menu")]),
        Entry("参加", "cānjiā", "participate", traditional: "參加", examples: [("参加活动", "participate in an activity"), ("参加比赛", "join a competition"), ("去参加", "go participate")]),
        Entry("成功", "chénggōng", "success", examples: [("成功了", "succeeded"), ("很成功", "very successful"), ("获得成功", "achieve success")]),
        Entry("除了", "chúle", "except/besides", examples: [("除了你", "except you"), ("除了来", "besides coming"), ("除了以外", "apart from/except")]),
        Entry("船", "chuán", "boat/ship", examples: [("坐船", "take a boat"), ("大船", "big ship"), ("小船", "small boat")]),
        Entry("聪明", "cōngming", "clever/smart", traditional: "聰明", examples: [("很聪明", "very smart"), ("真聪明", "truly clever"), ("聪明的孩子", "clever child")]),
        Entry("打算", "dǎsuàn", "plan/intend", examples: [("打算来", "plan to come"), ("有打算", "have a plan"), ("什么打算", "what are your plans")]),
        Entry("担心", "dānxīn", "worry", traditional: "擔心", examples: [("不担心", "not worried"), ("很担心", "very worried"), ("担心你", "worried about you")]),
        Entry("当然", "dāngrán", "of course", traditional: "當然", examples: [("当然好", "of course good"), ("当然来", "of course coming"), ("当然了", "of course!")]),
        Entry("地", "de", "adverb particle", examples: [("高兴地", "happily"), ("慢慢地", "slowly"), ("认真地", "seriously/earnestly")]),
        Entry("得", "de", "complement particle", examples: [("做得好", "done well"), ("说得对", "said correctly"), ("来得快", "came quickly")]),
        Entry("灯", "dēng", "lamp/light", traditional: "燈", examples: [("开灯", "turn on the light"), ("关灯", "turn off the light"), ("红绿灯", "traffic light")]),
        Entry("地图", "dìtú", "map", traditional: "地圖", examples: [("看地图", "read a map"), ("地图上", "on the map"), ("一张地图", "one map")]),
        Entry("电梯", "diàntī", "elevator", traditional: "電梯", examples: [("坐电梯", "take the elevator"), ("电梯里", "inside the elevator"), ("大楼电梯", "building elevator")]),
        Entry("东西", "dōngxi", "thing", traditional: "東西", examples: [("买东西", "go shopping"), ("什么东西", "what thing"), ("好东西", "good thing")]),
        Entry("动物", "dòngwù", "animal", traditional: "動物", examples: [("动物园", "zoo"), ("可爱的动物", "cute animal"), ("保护动物", "protect animals")]),
        Entry("堵车", "dǔchē", "traffic jam", traditional: "堵車", examples: [("堵车了", "there's a traffic jam"), ("经常堵车", "often congested"), ("不堵车", "no traffic jam")]),
        Entry("锻炼", "duànliàn", "exercise/train", traditional: "鍛煉", examples: [("去锻炼", "go exercise"), ("经常锻炼", "exercise regularly"), ("锻炼身体", "exercise the body")]),
        Entry("而且", "érqiě", "moreover", examples: [("而且好", "moreover good"), ("不但而且", "not only...but also"), ("而且来", "moreover coming")]),
        Entry("发现", "fāxiàn", "discover/find", traditional: "發現", examples: [("发现了", "discovered"), ("我发现", "I discovered"), ("新发现", "new discovery")]),
        Entry("方便", "fāngbiàn", "convenient", examples: [("很方便", "very convenient"), ("方便了", "became convenient"), ("不方便", "inconvenient")]),
        Entry("放", "fàng", "put/place", examples: [("放下", "put down"), ("放好", "put properly"), ("放在", "place at/put in")]),
        Entry("附近", "fùjìn", "nearby", examples: [("附近有", "nearby there is"), ("在附近", "nearby"), ("学校附近", "near the school")]),
        Entry("复习", "fùxí", "review", traditional: "複習", examples: [("复习了", "reviewed"), ("好好复习", "review carefully"), ("复习汉语", "review Chinese")]),
        Entry("干净", "gānjìng", "clean", traditional: "乾淨", examples: [("很干净", "very clean"), ("干净了", "clean now"), ("打扫干净", "clean up")]),
        Entry("感冒", "gǎnmào", "cold (illness)", examples: [("感冒了", "caught a cold"), ("治感冒", "treat a cold"), ("别感冒", "don't catch a cold")]),
        Entry("感谢", "gǎnxiè", "grateful/thanks", traditional: "感謝", examples: [("非常感谢", "thank you very much"), ("感谢你", "thank you"), ("感谢大家", "thank everyone")]),
        Entry("刚才", "gāngcái", "just now", examples: [("刚才来", "just came"), ("刚才说", "just said"), ("刚才好", "was fine just now")]),
        Entry("根据", "gēnjù", "according to", traditional: "根據", examples: [("根据你", "according to you"), ("根据规定", "according to the rules"), ("根据情况", "according to the situation")]),
        Entry("故事", "gùshi", "story", examples: [("讲故事", "tell a story"), ("听故事", "listen to a story"), ("一个故事", "a story")]),
        Entry("关系", "guānxi", "relationship", traditional: "關係", examples: [("有关系", "is related/matters"), ("没关系", "no problem/it's okay"), ("好关系", "good relationship")]),
        Entry("关心", "guānxīn", "care about", traditional: "關心", examples: [("很关心", "very caring"), ("关心你", "care about you"), ("关心大家", "care about everyone")]),
        Entry("国家", "guójiā", "country", traditional: "國家", examples: [("我的国家", "my country"), ("中国国家", "the country of China"), ("大国家", "big country")]),
        Entry("过去", "guòqù", "past/go over", traditional: "過去", examples: [("过去了", "passed/gone"), ("在过去", "in the past"), ("回过去", "go back")]),
        Entry("害怕", "hàipà", "afraid/fear", examples: [("很害怕", "very afraid"), ("不害怕", "not afraid"), ("别害怕", "don't be afraid")]),
        Entry("河", "hé", "river", examples: [("大河", "big river"), ("过河", "cross the river"), ("河里", "in the river")]),
        Entry("护照", "hùzhào", "passport", traditional: "護照", examples: [("我的护照", "my passport"), ("护照号", "passport number"), ("出示护照", "show the passport")]),
        Entry("花园", "huāyuán", "garden", traditional: "花園", examples: [("花园里", "in the garden"), ("美丽花园", "beautiful garden"), ("公共花园", "public garden")]),
        Entry("环境", "huánjìng", "environment", traditional: "環境", examples: [("环境好", "good environment"), ("保护环境", "protect the environment"), ("生活环境", "living environment")]),
        Entry("回答", "huídá", "answer", traditional: "回答", examples: [("回答问题", "answer a question"), ("回答了", "answered"), ("怎么回答", "how to answer")]),
        Entry("活动", "huódòng", "activity", traditional: "活動", examples: [("参加活动", "join an activity"), ("有活动", "there is an activity"), ("什么活动", "what activity")]),
        Entry("或者", "huòzhě", "or", examples: [("你或者他", "you or him"), ("来或者不来", "come or not come"), ("好或者不好", "good or not good")]),
        Entry("机会", "jīhuì", "opportunity", traditional: "機會", examples: [("有机会", "have an opportunity"), ("好机会", "good opportunity"), ("抓住机会", "seize the opportunity")]),
        Entry("极了", "jíle", "extremely", examples: [("好极了", "extremely good"), ("大极了", "extremely big"), ("热极了", "extremely hot")]),
        Entry("记得", "jìde", "remember", traditional: "記得", examples: [("记得了", "remembered"), ("不记得", "don't remember"), ("记得你", "remember you")]),
        Entry("检查", "jiǎnchá", "check/examine", traditional: "檢查", examples: [("检查了", "checked"), ("去检查", "go check"), ("检查身体", "get a physical checkup")]),
        Entry("简单", "jiǎndān", "simple", traditional: "簡單", examples: [("很简单", "very simple"), ("简单了", "simplified"), ("不简单", "not simple/impressive")]),
        Entry("健康", "jiànkāng", "healthy", examples: [("身体健康", "physically healthy"), ("很健康", "very healthy"), ("保持健康", "maintain health")]),
        Entry("讲", "jiǎng", "speak/tell", traditional: "講", examples: [("讲故事", "tell a story"), ("讲什么", "talk about what"), ("好好讲", "explain properly")]),
        Entry("节目", "jiémù", "program/show", traditional: "節目", examples: [("看节目", "watch a program"), ("什么节目", "what show"), ("好节目", "good program")]),
        Entry("节日", "jiérì", "holiday/festival", traditional: "節日", examples: [("什么节日", "what holiday"), ("好节日", "great holiday"), ("过节日", "celebrate a festival")]),
        Entry("结婚", "jiéhūn", "marry", traditional: "結婚", examples: [("结婚了", "got married"), ("要结婚", "going to get married"), ("结婚好", "marriage is good")]),
        Entry("解决", "jiějué", "solve/resolve", traditional: "解決", examples: [("解决了", "solved"), ("解决问题", "solve a problem"), ("怎么解决", "how to solve")]),
        Entry("经过", "jīngguò", "pass by/through", traditional: "經過", examples: [("经过了", "passed by"), ("经过这里", "pass through here"), ("经过什么", "pass through what")]),
        Entry("经济", "jīngjì", "economy", traditional: "經濟", examples: [("经济好", "economy is good"), ("经济发展", "economic development"), ("国家经济", "national economy")]),
        Entry("经常", "jīngcháng", "often", traditional: "經常", examples: [("经常来", "come often"), ("经常好", "often good"), ("经常做", "do often")]),
        Entry("久", "jiǔ", "long time", examples: [("很久", "a long time"), ("多久", "how long"), ("好久", "long time no see")]),
        Entry("举行", "jǔxíng", "hold (event)", traditional: "舉行", examples: [("举行活动", "hold an event"), ("举行比赛", "hold a competition"), ("举行了", "was held")]),
        Entry("可爱", "kě'ài", "cute/lovable", traditional: "可愛", examples: [("真可爱", "so cute"), ("很可爱", "very cute"), ("可爱的", "cute/adorable (adj)")]),
        Entry("渴", "kě", "thirsty", examples: [("很渴", "very thirsty"), ("口渴", "thirsty"), ("渴了", "became thirsty")]),
        Entry("空气", "kōngqì", "air", traditional: "空氣", examples: [("新鲜空气", "fresh air"), ("空气好", "good air quality"), ("空气质量", "air quality")]),
        Entry("口", "kǒu", "mouth/opening", examples: [("口渴", "thirsty"), ("门口", "doorway/entrance"), ("开口", "open one's mouth/speak")]),
        Entry("礼物", "lǐwù", "gift", traditional: "禮物", examples: [("送礼物", "give a gift"), ("收礼物", "receive a gift"), ("好礼物", "good gift")]),
        Entry("历史", "lìshǐ", "history", traditional: "歷史", examples: [("历史上", "in history"), ("学历史", "study history"), ("中国历史", "Chinese history")]),
        Entry("联系", "liánxì", "contact/link", traditional: "聯繫", examples: [("联系你", "contact you"), ("保持联系", "keep in touch"), ("怎么联系", "how to contact")]),
        Entry("楼", "lóu", "building/floor", traditional: "樓", examples: [("几楼", "which floor"), ("大楼", "big building"), ("楼上", "upstairs")]),
        Entry("绿", "lǜ", "green", traditional: "綠", examples: [("绿色", "green color"), ("绿茶", "green tea"), ("绿地", "green space/lawn")]),
        Entry("马上", "mǎshàng", "immediately", traditional: "馬上", examples: [("马上来", "come right away"), ("马上好", "ready right away"), ("马上走", "leave immediately")]),
        Entry("麻烦", "máfan", "trouble/bother", traditional: "麻煩", examples: [("麻烦你", "sorry to bother you"), ("很麻烦", "very troublesome"), ("别麻烦", "don't bother")]),
        Entry("其实", "qíshí", "actually", traditional: "其實", examples: [("其实好", "actually good"), ("其实来", "actually came"), ("其实是", "actually is")]),
        Entry("奇怪", "qíguài", "strange", examples: [("很奇怪", "very strange"), ("真奇怪", "truly strange"), ("奇怪了", "become strange")]),
        Entry("热情", "rèqíng", "enthusiastic", traditional: "熱情", examples: [("很热情", "very enthusiastic"), ("热情地", "enthusiastically"), ("热情了", "became enthusiastic")]),
        Entry("认真", "rènzhēn", "serious/earnest", traditional: "認真", examples: [("很认真", "very serious"), ("认真地", "seriously/earnestly"), ("认真学", "study earnestly")]),
        Entry("所以", "suǒyǐ", "therefore", traditional: "所以", examples: [("所以好", "therefore good"), ("所以来", "therefore came"), ("因为所以", "because...therefore")]),
        Entry("突然", "tūrán", "suddenly", examples: [("突然来", "suddenly came"), ("突然好", "suddenly good"), ("突然了", "happened suddenly")]),
        Entry("网站", "wǎngzhàn", "website", traditional: "網站", examples: [("上网站", "visit a website"), ("找网站", "find a website"), ("好网站", "good website")]),
        Entry("文化", "wénhuà", "culture", traditional: "文化", examples: [("中国文化", "Chinese culture"), ("文化好", "rich culture"), ("学文化", "learn about culture")]),
        Entry("相信", "xiāngxìn", "believe/trust", examples: [("我相信", "I believe"), ("相信你", "believe/trust you"), ("不相信", "don't believe")]),
        Entry("兴趣", "xìngqù", "interest", traditional: "興趣", examples: [("有兴趣", "have interest/be interested"), ("很感兴趣", "very interested"), ("什么兴趣", "what interests")]),
        Entry("需要", "xūyào", "need/require", examples: [("需要你", "need you"), ("我需要", "I need"), ("不需要", "don't need")]),
        Entry("选择", "xuǎnzé", "choose/select", traditional: "選擇", examples: [("选择好", "choose well"), ("你选择", "you choose"), ("怎么选择", "how to choose")]),
        Entry("研究", "yánjiū", "research/study", traditional: "研究", examples: [("研究了", "researched"), ("去研究", "go research"), ("研究什么", "research what")]),
        Entry("一定", "yīdìng", "certainly/must", examples: [("一定来", "definitely coming"), ("一定好", "definitely good"), ("一定对", "definitely right")]),
        Entry("以为", "yǐwéi", "think/thought", traditional: "以為", examples: [("我以为", "I thought"), ("以为好", "thought it was good"), ("以为来", "thought was coming")]),
        Entry("影响", "yǐngxiǎng", "influence", traditional: "影響", examples: [("影响大", "big influence"), ("有影响", "has influence"), ("好影响", "good influence")]),
        Entry("优秀", "yōuxiù", "excellent", traditional: "優秀", examples: [("很优秀", "very excellent"), ("真优秀", "truly outstanding"), ("优秀的", "excellent (adj)")]),
        Entry("语言", "yǔyán", "language", traditional: "語言", examples: [("汉语语言", "the Chinese language"), ("学语言", "study a language"), ("什么语言", "what language")]),
        Entry("原来", "yuánlái", "originally/so", traditional: "原來", examples: [("原来是", "so it is/turned out to be"), ("原来好", "was originally good"), ("原来你", "so it was you")]),
        Entry("站", "zhàn", "stand/station", examples: [("公交站", "bus stop"), ("站着", "standing"), ("终点站", "terminal station")]),
        Entry("长城", "chángchéng", "Great Wall", traditional: "長城", examples: [("去长城", "go to the Great Wall"), ("中国长城", "China's Great Wall"), ("参观长城", "visit the Great Wall")]),
        Entry("终于", "zhōngyú", "finally", traditional: "終於", examples: [("终于来", "finally came"), ("终于好", "finally good"), ("终于了", "finally done")]),
        Entry("重要", "zhòngyào", "important", examples: [("很重要", "very important"), ("重要的", "important (adj)"), ("最重要", "most important")]),
        Entry("注意", "zhùyì", "pay attention", examples: [("注意了", "pay attention"), ("请注意", "please note"), ("注意安全", "pay attention to safety")]),
    ]}
}
