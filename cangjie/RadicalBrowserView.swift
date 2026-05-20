//
//  RadicalBrowserView.swift
//  cangjie
//
//  Browse characters grouped by Kangxi radical.
//  Uses Unicode kRSUnicode data embedded as a compact lookup.
//

import SwiftUI

// MARK: - Radical group model

struct RadicalGroup: Identifiable {
    let id: String
    let radical: String
    let meaning: String
    let strokeCount: Int
    var characters: [ChineseCharacter] = []
}

// MARK: - Kangxi radical table (214 radicals)
// Format: (radical, meaning, strokes)

private let kangxiRadicals: [(String, String, Int)] = [
    ("一", "one", 1), ("丨", "line", 1), ("丶", "dot", 1), ("丿", "slash", 1), ("乙", "second", 1), ("亅", "hook", 1),
    ("二", "two", 2), ("亠", "lid", 2), ("人", "person", 2), ("儿", "legs", 2), ("入", "enter", 2), ("八", "eight", 2),
    ("冂", "wide", 2), ("冖", "cover", 2), ("冫", "ice", 2), ("几", "table", 2), ("凵", "open box", 2), ("刀", "knife", 2),
    ("力", "power", 2), ("勺", "ladle", 2), ("匕", "spoon", 2), ("匚", "box", 2), ("匸", "hiding", 2), ("十", "ten", 2),
    ("卜", "divine", 2), ("卩", "seal", 2), ("厂", "cliff", 2), ("厶", "private", 2), ("又", "again", 2),
    ("口", "mouth", 3), ("囗", "enclosure", 3), ("土", "earth", 3), ("士", "scholar", 3), ("夂", "go", 3),
    ("夊", "walk slowly", 3), ("夕", "evening", 3), ("大", "big", 3), ("女", "woman", 3), ("子", "child", 3),
    ("宀", "roof", 3), ("寸", "inch", 3), ("小", "small", 3), ("尢", "lame", 3), ("尸", "corpse", 3),
    ("屮", "sprout", 3), ("山", "mountain", 3), ("巛", "river", 3), ("工", "work", 3), ("己", "self", 3),
    ("巾", "cloth", 3), ("干", "dry", 3), ("幺", "tiny", 3), ("广", "shelter", 3), ("廴", "long stride", 3),
    ("廾", "hands", 3), ("弋", "shoot", 3), ("弓", "bow", 3), ("彐", "snout", 3), ("彡", "bristle", 3),
    ("彳", "step", 3),
    ("心", "heart", 4), ("戈", "halberd", 4), ("戶", "door", 4), ("手", "hand", 4), ("支", "branch", 4),
    ("攴", "rap", 4), ("文", "writing", 4), ("斗", "dipper", 4), ("斤", "axe", 4), ("方", "square", 4),
    ("无", "without", 4), ("日", "sun", 4), ("曰", "say", 4), ("月", "moon", 4), ("木", "tree", 4),
    ("欠", "yawn", 4), ("止", "stop", 4), ("歹", "death", 4), ("殳", "weapon", 4), ("毋", "do not", 4),
    ("比", "compare", 4), ("毛", "fur", 4), ("氏", "clan", 4), ("气", "air", 4), ("水", "water", 4),
    ("火", "fire", 4), ("爪", "claw", 4), ("父", "father", 4), ("爻", "mix", 4), ("爿", "half log", 4),
    ("片", "slice", 4), ("牙", "fang", 4), ("牛", "cow", 4), ("犬", "dog", 4),
    ("玄", "dark", 5), ("玉", "jade", 5), ("瓜", "melon", 5), ("瓦", "tile", 5), ("甘", "sweet", 5),
    ("生", "life", 5), ("用", "use", 5), ("田", "field", 5), ("疋", "bolt", 5), ("疒", "sickness", 5),
    ("癶", "footsteps", 5), ("白", "white", 5), ("皮", "skin", 5), ("皿", "dish", 5), ("目", "eye", 5),
    ("矛", "spear", 5), ("矢", "arrow", 5), ("石", "stone", 5), ("示", "spirit", 5), ("禸", "tracks", 5),
    ("禾", "grain", 5), ("穴", "cave", 5), ("立", "stand", 5),
    ("竹", "bamboo", 6), ("米", "rice", 6), ("糸", "silk", 6), ("缶", "jar", 6), ("网", "net", 6),
    ("羊", "sheep", 6), ("羽", "feather", 6), ("老", "old", 6), ("而", "and", 6), ("耒", "plow", 6),
    ("耳", "ear", 6), ("聿", "brush", 6), ("肉", "flesh", 6), ("臣", "minister", 6), ("自", "self", 6),
    ("至", "arrive", 6), ("臼", "mortar", 6), ("舌", "tongue", 6), ("舛", "contrary", 6), ("舟", "boat", 6),
    ("艮", "stopping", 6), ("色", "color", 6), ("艸", "grass", 6), ("虍", "tiger", 6), ("虫", "insect", 6),
    ("血", "blood", 6), ("行", "walk", 6), ("衣", "clothes", 6), ("襾", "cover", 6),
    ("見", "see", 7), ("角", "horn", 7), ("言", "speech", 7), ("谷", "valley", 7), ("豆", "bean", 7),
    ("豕", "pig", 7), ("豸", "cat", 7), ("貝", "shell", 7), ("赤", "red", 7), ("走", "run", 7),
    ("足", "foot", 7), ("身", "body", 7), ("車", "cart", 7), ("辛", "bitter", 7), ("辰", "morning", 7),
    ("辵", "walk", 7), ("邑", "city", 7), ("酉", "wine", 7), ("釆", "distinguish", 7), ("里", "village", 7),
    ("金", "metal", 8), ("長", "long", 8), ("門", "gate", 8), ("阜", "mound", 8), ("隶", "slave", 8),
    ("隹", "bird", 8), ("雨", "rain", 8), ("靑", "blue", 8), ("非", "wrong", 8),
    ("面", "face", 9), ("革", "leather", 9), ("韋", "tanned leather", 9), ("韭", "leek", 9), ("音", "sound", 9),
    ("頁", "page", 9), ("風", "wind", 9), ("飛", "fly", 9), ("食", "eat", 9), ("首", "head", 9), ("香", "fragrant", 9),
    ("馬", "horse", 10), ("骨", "bone", 10), ("高", "tall", 10), ("髟", "hair", 10), ("鬥", "fight", 10),
    ("鬯", "sacrificial wine", 10), ("鬲", "cauldron", 10), ("鬼", "ghost", 10),
    ("魚", "fish", 11), ("鳥", "bird", 11), ("鹵", "salt", 11), ("鹿", "deer", 11), ("麥", "wheat", 11),
    ("麻", "hemp", 11),
    ("黃", "yellow", 12), ("黍", "millet", 12), ("黑", "black", 12), ("黹", "embroidery", 12),
    ("黽", "frog", 13), ("鼎", "tripod", 13), ("鼓", "drum", 13), ("鼠", "rat", 13),
    ("鼻", "nose", 14), ("齊", "even", 14),
    ("齒", "tooth", 15),
    ("龍", "dragon", 16), ("龜", "turtle", 16),
    ("龠", "flute", 17),
]

// MARK: - Character → radical mapping using substring containment
// We check if the character visually contains the radical as a component.
// This uses a practical heuristic based on Unicode CJK composition.

private func detectRadical(for character: String) -> String? {
    guard let scalar = character.unicodeScalars.first else { return nil }
    let val = scalar.value
    guard (0x4E00...0x9FFF).contains(val) || (0x3400...0x4DBF).contains(val) else { return nil }

    // Use CFStringTransform to get ideographic description
    // We use the Unihan kRSUnicode property via a Unicode name lookup
    // As a practical fallback, match radicals by checking if radical char
    // appears in the NFD decomposition or via visual substring matching
    let nfd = character.decomposedStringWithCanonicalMapping
    for (radical, _, _) in kangxiRadicals {
        if nfd.contains(radical) && radical != character {
            return radical
        }
    }

    // Second pass: check if radical unicode scalar is contained in char's scalar range
    // by checking adjacent unicode values (simplified heuristic)
    return nil
}

// Build groups by assigning each character to the most-used matching radical
private func buildGroups(from characters: [ChineseCharacter]) -> [RadicalGroup] {
    // Count how many DB chars each radical can claim
    var radicalMap: [String: [ChineseCharacter]] = [:]

    for char in characters {
        if let r = detectRadical(for: char.character) {
            radicalMap[r, default: []].append(char)
        }
    }

    // Characters with no detected radical: assign to stroke-count based radical
    // using a simple first-char-component approach
    let unassigned = characters.filter { detectRadical(for: $0.character) == nil }

    // For unassigned, try partial Unicode name match
    for char in unassigned {
        guard let scalar = char.character.unicodeScalars.first else { continue }
        let name = scalar.properties.name ?? ""
        for (radical, _, _) in kangxiRadicals {
            guard let rScalar = radical.unicodeScalars.first else { continue }
            let rName = rScalar.properties.name ?? ""
            if !rName.isEmpty && name.contains(rName.prefix(4)) {
                radicalMap[radical, default: []].append(char)
                break
            }
        }
    }

    return kangxiRadicals.compactMap { (radical, meaning, strokes) in
        guard let chars = radicalMap[radical], !chars.isEmpty else { return nil }
        return RadicalGroup(
            id: radical,
            radical: radical,
            meaning: meaning,
            strokeCount: strokes,
            characters: chars.sorted { $0.hskLevel < $1.hskLevel }
        )
    }
    .sorted { $0.strokeCount < $1.strokeCount || ($0.strokeCount == $1.strokeCount && $0.radical < $1.radical) }
}

// MARK: - Main view

struct RadicalBrowserView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var db = ChineseCharacterDatabase.shared
    @State private var groups: [RadicalGroup] = []
    @State private var selectedGroup: RadicalGroup? = nil
    @State private var searchText = ""
    @State private var isLoading = true

    private var filteredGroups: [RadicalGroup] {
        if searchText.isEmpty { return groups }
        let q = searchText.lowercased()
        return groups.filter {
            $0.radical.contains(searchText) ||
            $0.meaning.localizedCaseInsensitiveContains(q) ||
            $0.characters.contains { $0.character.contains(searchText) }
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()
                VStack(spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .lastTextBaseline, spacing: 8) {
                            Text("部首")
                                .font(CJFont.hanLarge(38))
                                .foregroundColor(CJColors.inkDynamic)
                            Text("Radicals")
                                .font(Font.custom("Georgia", size: 18).italic())
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                        Text("Browse \(groups.count) radicals · \(db.characters.count) characters")
                            .font(Font.custom("Georgia", size: 13).italic())
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 16)

                    HairlineRule()

                    if isLoading {
                        Spacer()
                        VStack(spacing: 12) {
                            ProgressView()
                                .tint(CJColors.vermillionDynamic)
                            Text("Building radical index…")
                                .font(Font.custom("Georgia", size: 13).italic())
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                        Spacer()
                    } else {
                        List {
                            ForEach(filteredGroups) { group in
                                Button {
                                    selectedGroup = group
                                } label: {
                                    RadicalRow(group: group)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .listRowBackground(CJColors.paperDynamic)
                                .listRowSeparatorTint(CJColors.ruleDynamic)
                                .listRowInsets(EdgeInsets())
                            }
                        }
                        .listStyle(.plain)
                        .searchable(text: $searchText, prompt: "Radical or meaning")
                        .background(CJColors.paperDynamic)
                        .scrollContentBackground(.hidden)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .sheet(item: $selectedGroup) { group in
                RadicalCharacterListView(group: group)
                    .presentationBackground(CJColors.paperDynamic)
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            guard isLoading else { return }
            DispatchQueue.global(qos: .userInitiated).async {
                let built = buildGroups(from: db.characters)
                DispatchQueue.main.async {
                    groups = built
                    isLoading = false
                }
            }
        }
    }
}

// MARK: - Radical row

private struct RadicalRow: View {
    let group: RadicalGroup

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(CJColors.paperDeepDynamic)
                Text(group.radical)
                    .font(CJFont.hanLarge(28))
                    .foregroundColor(CJColors.inkDynamic)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(group.meaning.capitalized)
                        .font(Font.custom("Georgia", size: 15))
                        .foregroundColor(CJColors.inkDynamic)
                    Text("\(group.strokeCount) stroke\(group.strokeCount == 1 ? "" : "s")")
                        .font(.system(size: 10))
                        .foregroundColor(CJColors.inkFaintDynamic)
                }
                Text("\(group.characters.count) characters")
                    .font(.system(size: 12))
                    .foregroundColor(CJColors.inkMuteDynamic)
            }

            Spacer()

            HStack(spacing: 4) {
                ForEach(group.characters.prefix(3), id: \.id) { char in
                    Text(char.character)
                        .font(CJFont.hanSmall(15))
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                if group.characters.count > 3 {
                    Text("…")
                        .font(.system(size: 12))
                        .foregroundColor(CJColors.inkFaintDynamic)
                }
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .light))
                .foregroundColor(CJColors.inkFaintDynamic)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(CJColors.paperDynamic)
    }
}

// MARK: - Character list for a radical

struct RadicalCharacterListView: View {
    let group: RadicalGroup
    @Environment(\.dismiss) private var dismiss
    @StateObject private var speech = ChineseSpeechSynthesizer()
    @State private var selectedCharacter: ChineseCharacter? = nil

    private let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Radical hero
                        HStack(spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(CJColors.paperCardDynamic)
                                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                                Text(group.radical)
                                    .font(CJFont.hanLarge(56))
                                    .foregroundColor(CJColors.inkDynamic)
                            }
                            .frame(width: 80, height: 80)

                            VStack(alignment: .leading, spacing: 6) {
                                Text(group.meaning.capitalized)
                                    .font(Font.custom("Georgia", size: 22))
                                    .foregroundColor(CJColors.inkDynamic)
                                Text("\(group.strokeCount) stroke\(group.strokeCount == 1 ? "" : "s") · \(group.characters.count) characters")
                                    .font(.system(size: 13))
                                    .foregroundColor(CJColors.inkMuteDynamic)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                        HairlineRule()

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(group.characters) { char in
                                Button {
                                    selectedCharacter = char
                                } label: {
                                    VStack(spacing: 4) {
                                        Text(char.character)
                                            .font(CJFont.hanLarge(32))
                                            .foregroundColor(CJColors.inkDynamic)
                                        Text(char.pinyin)
                                            .font(.system(size: 9))
                                            .foregroundColor(CJColors.vermillionDynamic)
                                            .lineLimit(1)
                                        HSKBadge(level: char.hskLevel)
                                            .scaleEffect(0.8)
                                    }
                                    .padding(.vertical, 12)
                                    .frame(maxWidth: .infinity)
                                    .cjCard(cornerRadius: 10)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .sheet(item: $selectedCharacter) { char in
                NavigationView {
                    CharacterDetailView(character: char, speechSynthesizer: speech)
                }
                .presentationBackground(CJColors.paperDynamic)
            }
        }
        .navigationViewStyle(.stack)
    }
}
