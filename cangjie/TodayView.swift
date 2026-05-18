//
//  TodayView.swift
//  cangjie
//

import SwiftUI

struct TodayView: View {
    @ObservedObject private var database = ChineseCharacterDatabase.shared
    @StateObject private var speechSynthesizer = ChineseSpeechSynthesizer()
    @State private var selectedCharacter: ChineseCharacter?

    // Pick today's character deterministically by day-of-year
    private var todayCharacter: ChineseCharacter? {
        guard !database.characters.isEmpty else { return nil }
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = (dayOfYear - 1) % database.characters.count
        return database.characters[index]
    }

    // Recently added — use first 6 HSK1 chars as "recently studied" placeholder
    private var recentCharacters: [ChineseCharacter] {
        Array(database.characters.prefix(6))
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
    }

    // MARK: - Masthead

    private var masthead: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(dateString.uppercased())
                    .font(.system(size: 10, weight: .regular))
                    .kerning(2.5)
                    .foregroundColor(CJColors.inkMuteDynamic)
                Spacer()
                Text("Vol. Ⅷ")
                    .font(.system(size: 10, weight: .regular))
                    .kerning(2.5)
                    .foregroundColor(CJColors.inkMuteDynamic)
            }

            HStack(alignment: .lastTextBaseline, spacing: 0) {
                Text("Cangjie")
                    .font(Font.custom("Georgia", size: 42).weight(.medium))
                    .kerning(-0.5)
                    .foregroundColor(CJColors.inkDynamic)
                Text(" 倉頡")
                    .font(CJFont.hanLarge(28))
                    .foregroundColor(CJColors.vermillionDynamic)
            }
            .padding(.top, 14)

            Text("A dictionary that listens, watches, and writes back.")
                .font(Font.custom("Georgia", size: 13).italic())
                .foregroundColor(CJColors.inkMuteDynamic)
                .padding(.top, 6)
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
                Text("TODAY'S CHARACTER")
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
                    Text("Read full entry →")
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
    }

    // MARK: - Quick actions

    private var quickActions: some View {
        HStack(spacing: 10) {
            TodayQuickAction(icon: "camera.viewfinder", label: "Scan a hanzi", sub: "Use the camera")
            TodayQuickAction(icon: "pencil.and.scribble", label: "Practice", sub: "Trace today's")
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
    }

    // MARK: - Recent section

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            CJSectionHeader(label: "Recently Studied", marker: "§")
                .padding(.horizontal, 24)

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
        VStack(alignment: .leading, spacing: 0) {
            CJSectionHeader(label: "Collections", marker: "§")
                .padding(.horizontal, 24)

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
