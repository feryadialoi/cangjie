//
//  WallpaperGeneratorView.swift
//  cangjie
//
//  Generates high-resolution wallpapers in the app's editorial paper-tones style.
//

import SwiftUI

// MARK: - Pinyin helper (duplicated here since TodayView's version is private)
private func wallpaperPinyin(for char: String) -> String {
    if let py = ChineseCharacterDatabase.shared.findCharacter(char)?.pinyin, !py.isEmpty { return py }
    let str = char as CFString
    let range = CFRangeMake(0, CFStringGetLength(str))
    let tokenizer = CFStringTokenizerCreate(nil, str, range, kCFStringTokenizerUnitWordBoundary, Locale(identifier: "zh") as CFLocale)
    CFStringTokenizerAdvanceToNextToken(tokenizer)
    return CFStringTokenizerCopyCurrentTokenAttribute(tokenizer, kCFStringTokenizerAttributeLatinTranscription) as? String ?? ""
}

// MARK: - Wallpaper sizes

enum WallpaperSize: String, CaseIterable, Identifiable {
    case iphone = "iPhone"
    case macbook = "MacBook"
    case ipad = "iPad"

    var id: String { rawValue }

    var size: CGSize {
        switch self {
        case .iphone:  return CGSize(width: 1290, height: 2796) // iPhone 16 Pro Max
        case .macbook: return CGSize(width: 3456, height: 2234) // MacBook Pro 16
        case .ipad:    return CGSize(width: 2732, height: 2048) // iPad Pro 12.9
        }
    }
}

// MARK: - Wallpaper styles

enum WallpaperStyle: String, CaseIterable, Identifiable {
    case characterGrid = "Character Grid"
    case poetryStrip   = "Poetry Strip"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .characterGrid: return "rectangle.grid.3x2"
        case .poetryStrip:   return "text.alignright"
        }
    }
}

// MARK: - Character Grid Wallpaper

struct CharacterGridWallpaper: View {
    let size: CGSize
    let characters: [String]
    var colorScheme: ColorScheme = .light

    private var cols: Int { Int(size.width / 120) + 1 }
    private var rows: Int { Int(size.height / 140) + 1 }
    private var fontSize: CGFloat { min(size.width, size.height) * 0.06 }

    private var bgColor: Color {
        colorScheme == .dark
            ? Color(red: 0.102, green: 0.094, blue: 0.082)
            : Color(red: 0.957, green: 0.933, blue: 0.875)
    }
    private var inkColor: Color {
        colorScheme == .dark
            ? Color(red: 0.871, green: 0.839, blue: 0.784)
            : Color(red: 0.106, green: 0.094, blue: 0.071)
    }
    private var watermarkColor: Color {
        colorScheme == .dark
            ? Color(red: 0.545, green: 0.510, blue: 0.459).opacity(0.5)
            : Color(red: 0.545, green: 0.510, blue: 0.459).opacity(0.6)
    }

    var body: some View {
        ZStack {
            bgColor

            VStack(spacing: 0) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<cols, id: \.self) { col in
                            let idx = (row * cols + col) % max(characters.count, 1)
                            let char = characters.isEmpty ? "字" : characters[idx]
                            let distFromCenter = distanceFromCenter(row: row, col: col)
                            Text(char)
                                .font(.custom("NotoSerifSC-Regular", size: fontSize))
                                .foregroundColor(inkColor.opacity(opacity(for: distFromCenter)))
                                .frame(width: size.width / CGFloat(cols),
                                       height: size.height / CGFloat(rows))
                        }
                    }
                }
            }

            RadialGradient(
                colors: [Color.clear, bgColor.opacity(0.5)],
                center: .center,
                startRadius: min(size.width, size.height) * 0.2,
                endRadius: min(size.width, size.height) * 0.75
            )

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    ZStack {
                        RoundedRectangle(cornerRadius: fontSize * 0.3)
                            .fill(Color(red: 0.722, green: 0.227, blue: 0.165))
                        Text("仓")
                            .font(.custom("NotoSerifSC-Regular", size: fontSize * 1.2))
                            .foregroundColor(.white)
                    }
                    .frame(width: fontSize * 2.2, height: fontSize * 2.2)
                    .rotationEffect(.degrees(-3))
                    .padding(fontSize * 1.2)
                }
            }

            VStack {
                Spacer()
                HStack {
                    Text("倉頡 · Cangjie")
                        .font(.custom("NotoSerifSC-Regular", size: fontSize * 0.4))
                        .foregroundColor(watermarkColor)
                        .padding(fontSize * 0.8)
                    Spacer()
                }
            }
        }
        .frame(width: size.width, height: size.height)
        .environment(\.colorScheme, colorScheme)
    }

    private func distanceFromCenter(row: Int, col: Int) -> CGFloat {
        let cx = CGFloat(cols) / 2
        let cy = CGFloat(rows) / 2
        let dx = (CGFloat(col) - cx) / cx
        let dy = (CGFloat(row) - cy) / cy
        return sqrt(dx * dx + dy * dy)
    }

    private func opacity(for distance: CGFloat) -> Double {
        let base = 0.08
        let peak = 0.65
        return base + (peak - base) * Double(max(0, 1 - distance * 1.2))
    }
}

// MARK: - Poetry Strip Wallpaper

struct PoetryStripWallpaper: View {
    let size: CGSize
    let poem: (title: String, author: String, lines: [String])
    var showPinyin: Bool = false
    var colorScheme: ColorScheme = .light

    // All columns: poem lines (right to left) + title/author
    private var allCols: Int { poem.lines.count + 1 }
    private var maxLineChars: Int { poem.lines.map(\.count).max() ?? 5 }

    // Fit charSize so columns don't overflow in either dimension
    private var charSize: CGFloat {
        let hPad = size.width * 0.18
        let vPad = size.height * 0.25
        let colSpacing: CGFloat = 0.6
        // Each char cell height = charSize + pinyin row (0.32 * charSize) + spacing (0.08 * charSize)
        let charCellHeight: CGFloat = 1.0 + 0.32 + 0.08  // relative to charSize
        let byWidth = (size.width - hPad) / (CGFloat(allCols) * (1 + colSpacing))
        let byHeight = (size.height - vPad) / (CGFloat(maxLineChars) * charCellHeight)
        // Cap differently for portrait (iPhone) vs landscape (MacBook/iPad)
        let isPortrait = size.height > size.width
        let maxSize = min(size.width, size.height) * (isPortrait ? 0.115 : 0.075)
        return min(byWidth, byHeight, maxSize)
    }
    private var colSpacing: CGFloat { charSize * 0.5 }
    private var sealSize: CGFloat { charSize * 1.2 }

    private var bgColor: Color {
        colorScheme == .dark
            ? Color(red: 0.102, green: 0.094, blue: 0.082)
            : Color(red: 0.957, green: 0.933, blue: 0.875)
    }
    private var inkColor: Color {
        colorScheme == .dark
            ? Color(red: 0.871, green: 0.839, blue: 0.784)
            : Color(red: 0.106, green: 0.094, blue: 0.071)
    }
    private var dividerColor: Color {
        colorScheme == .dark
            ? Color(red: 0.400, green: 0.380, blue: 0.340).opacity(0.4)
            : Color(red: 0.839, green: 0.800, blue: 0.706).opacity(0.4)
    }
    private var authorColor: Color {
        colorScheme == .dark
            ? Color(red: 0.600, green: 0.565, blue: 0.510)
            : Color(red: 0.545, green: 0.510, blue: 0.459)
    }
    private var watermarkColor: Color {
        colorScheme == .dark
            ? Color(red: 0.500, green: 0.471, blue: 0.420).opacity(0.6)
            : Color(red: 0.710, green: 0.671, blue: 0.604).opacity(0.7)
    }

    var body: some View {
        ZStack {
            bgColor

            Canvas { ctx, s in
                let totalW = CGFloat(allCols) * charSize + CGFloat(allCols - 1) * colSpacing
                let startX = (s.width - totalW) / 2
                for i in 1..<allCols {
                    let x = startX + CGFloat(i) * (charSize + colSpacing) - colSpacing / 2
                    var p = Path()
                    p.move(to: CGPoint(x: x, y: s.height * 0.1))
                    p.addLine(to: CGPoint(x: x, y: s.height * 0.9))
                    ctx.stroke(p, with: .color(dividerColor), lineWidth: 0.5)
                }
            }

            HStack(alignment: .top, spacing: colSpacing) {
                VStack(spacing: charSize * 0.15) {
                    ForEach(Array(poem.title), id: \.self) { ch in
                        Text(String(ch))
                            .font(.custom("NotoSerifSC-Regular", size: charSize * 0.6))
                            .foregroundColor(Color(red: 0.722, green: 0.227, blue: 0.165))
                            .frame(width: charSize, height: charSize * 0.7)
                    }
                    Text("—")
                        .font(.system(size: charSize * 0.3))
                        .foregroundColor(authorColor)
                        .frame(width: charSize)
                    ForEach(Array(poem.author), id: \.self) { ch in
                        Text(String(ch))
                            .font(.custom("NotoSerifSC-Regular", size: charSize * 0.38))
                            .foregroundColor(authorColor)
                            .frame(width: charSize, height: charSize * 0.45)
                    }
                }
                .frame(width: charSize)

                ForEach(poem.lines.reversed(), id: \.self) { line in
                    VStack(spacing: charSize * 0.08) {
                        ForEach(Array(line).filter { $0 != "，" && $0 != "。" && $0 != "、" }, id: \.self) { ch in
                            VStack(spacing: 2) {
                                let py = wallpaperPinyin(for: String(ch))
                                Text(py.isEmpty ? " " : py)
                                    .font(.system(size: charSize * 0.32))
                                    .foregroundColor(Color(red: 0.722, green: 0.227, blue: 0.165)
                                        .opacity(showPinyin ? 0.8 : 0))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                                Text(String(ch))
                                    .font(.custom("NotoSerifSC-Regular", size: charSize))
                                    .foregroundColor(inkColor)
                            }
                            .frame(width: charSize)
                        }
                    }
                    .frame(width: charSize)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack {
                Spacer()
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: sealSize * 0.18)
                            .fill(Color(red: 0.722, green: 0.227, blue: 0.165))
                        Text("仓")
                            .font(.custom("NotoSerifSC-Regular", size: sealSize * 0.6))
                            .foregroundColor(.white)
                    }
                    .frame(width: sealSize, height: sealSize)
                    .rotationEffect(.degrees(-5))
                    .padding(sealSize * 0.8)
                    Spacer()
                }
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text("倉頡 · Cangjie")
                        .font(.custom("NotoSerifSC-Regular", size: charSize * 0.28))
                        .foregroundColor(watermarkColor)
                        .padding(sealSize * 0.6)
                }
            }
        }
        .frame(width: size.width, height: size.height)
        .environment(\.colorScheme, colorScheme)
    }
}

// MARK: - Generator UI

struct WallpaperGeneratorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var db = ChineseCharacterDatabase.shared
    @State private var selectedStyle: WallpaperStyle = .characterGrid
    @State private var selectedSize: WallpaperSize = .iphone
    @State private var isRendering = false
    @State private var isSharing = false
    @State private var isSaved = false
    @State private var shareImage: UIImage? = nil
    @State private var selectedPoemIndex = 0
    @State private var showPinyin = false

    private let poems: [(title: String, author: String, lines: [String])] = [
        (title: "静夜思", author: "李白", lines: ["床前明月光", "疑是地上霜", "举头望明月", "低头思故乡"]),
        (title: "春晓", author: "孟浩然", lines: ["春眠不觉晓", "处处闻啼鸟", "夜来风雨声", "花落知多少"]),
        (title: "登鹳雀楼", author: "王之涣", lines: ["白日依山尽", "黄河入海流", "欲穷千里目", "更上一层楼"]),
        (title: "江雪", author: "柳宗元", lines: ["千山鸟飞绝", "万径人踪灭", "孤舟蓑笠翁", "独钓寒江雪"]),
        (title: "相思", author: "王维", lines: ["红豆生南国", "春来发几枝", "愿君多采撷", "此物最相思"]),
    ]

    private var sampleChars: [String] {
        Array(db.characters.prefix(200).map(\.character))
    }

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        // Style picker
                        VStack(alignment: .leading, spacing: 12) {
                            CJSectionHeader(label: "Style", marker: "§")
                            HStack(spacing: 10) {
                                ForEach(WallpaperStyle.allCases) { style in
                                    Button {
                                        selectedStyle = style
                                    } label: {
                                        VStack(spacing: 6) {
                                            Image(systemName: style.icon)
                                                .font(.system(size: 20, weight: .light))
                                            Text(style.rawValue)
                                                .font(.system(size: 12))
                                        }
                                        .foregroundColor(selectedStyle == style ? CJColors.vermillionDynamic : CJColors.inkMuteDynamic)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(selectedStyle == style ? CJColors.vermBgDynamic : CJColors.paperDeepDynamic)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .overlay(RoundedRectangle(cornerRadius: 12)
                                            .strokeBorder(selectedStyle == style ? CJColors.vermillionDynamic.opacity(0.4) : CJColors.ruleDynamic, lineWidth: 0.5))
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }

                        // Poem picker (only for poetry style)
                        if selectedStyle == .poetryStrip {
                            VStack(alignment: .leading, spacing: 12) {
                                CJSectionHeader(label: "Poem", marker: "§")
                                VStack(spacing: 8) {
                                    ForEach(poems.indices, id: \.self) { i in
                                        Button { selectedPoemIndex = i } label: {
                                            HStack {
                                                Text(poems[i].title)
                                                    .font(CJFont.hanSmall(16))
                                                    .foregroundColor(CJColors.inkDynamic)
                                                Text("·  \(poems[i].author)")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(CJColors.inkMuteDynamic)
                                                Spacer()
                                                if selectedPoemIndex == i {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .foregroundColor(CJColors.vermillionDynamic)
                                                }
                                            }
                                            .padding(12)
                                            .cjCard(cornerRadius: 10)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                        }

                        // Size picker
                        VStack(alignment: .leading, spacing: 12) {
                            CJSectionHeader(label: "Device", marker: "§")
                            HStack(spacing: 10) {
                                ForEach(WallpaperSize.allCases) { size in
                                    Button {
                                        selectedSize = size
                                    } label: {
                                        Text(size.rawValue)
                                            .font(.system(size: 13))
                                            .foregroundColor(selectedSize == size ? CJColors.vermillionDynamic : CJColors.inkMuteDynamic)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(selectedSize == size ? CJColors.vermBgDynamic : CJColors.paperDeepDynamic)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                            .overlay(RoundedRectangle(cornerRadius: 10)
                                                .strokeBorder(selectedSize == size ? CJColors.vermillionDynamic.opacity(0.4) : CJColors.ruleDynamic, lineWidth: 0.5))
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }

                        // Pinyin toggle (poetry only) — same style as poem card / duplex
                        if selectedStyle == .poetryStrip {
                            HStack {
                                Text("Pinyin")
                                    .font(Font.custom("Georgia", size: 15))
                                    .foregroundColor(CJColors.inkDynamic)
                                Spacer()
                                Button {
                                    withAnimation(.easeInOut(duration: 0.15)) { showPinyin.toggle() }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text("pīn")
                                            .font(.system(size: 11))
                                        Text("拼")
                                            .font(CJFont.hanSmall(14))
                                    }
                                    .foregroundColor(showPinyin ? CJColors.indigoDynamic : CJColors.inkMuteDynamic)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(showPinyin ? CJColors.indigoBgDynamic : CJColors.paperDeepDynamic)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().strokeBorder(
                                        showPinyin ? CJColors.indigoDynamic.opacity(0.4) : CJColors.ruleDynamic,
                                        lineWidth: 0.5))
                                }
                            }
                            .padding(14)
                            .cjCard(cornerRadius: 12)
                        }

                        // Preview
                        VStack(alignment: .leading, spacing: 12) {
                            CJSectionHeader(label: "Preview", marker: "§")
                            previewCard
                                .frame(maxWidth: .infinity)
                                .aspectRatio(selectedSize == .iphone ? 9/19.5 : selectedSize == .ipad ? 4/3 : 16/10, contentMode: .fit)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                                .shadow(color: CJColors.inkDynamic.opacity(0.08), radius: 8)
                        }

                        // Action buttons
                        if isSaved {
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(CJColors.mossDynamic)
                                Text("Saved to Photos!")
                                    .font(Font.custom("Georgia", size: 15))
                                    .foregroundColor(CJColors.mossDynamic)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .cjCard(cornerRadius: 12)
                        }

                        HStack(spacing: 10) {
                            // Save to Photos
                            Button {
                                renderWallpaper(saveToPhotos: true)
                            } label: {
                                HStack(spacing: 6) {
                                    if isRendering {
                                        ProgressView().tint(.white).scaleEffect(0.8)
                                    } else {
                                        Image(systemName: "photo.badge.plus")
                                    }
                                    Text("Save to Photos")
                                        .font(Font.custom("Georgia", size: 15))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(CJColors.vermillionDynamic)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(PlainButtonStyle())
                            .disabled(isRendering)

                            // Share
                            Button {
                                renderWallpaper(saveToPhotos: false)
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "square.and.arrow.up")
                                    Text("Share")
                                        .font(Font.custom("Georgia", size: 15))
                                }
                                .foregroundColor(CJColors.vermillionDynamic)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(CJColors.vermBgDynamic)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(CJColors.vermillionDynamic.opacity(0.4), lineWidth: 0.5))
                            }
                            .buttonStyle(PlainButtonStyle())
                            .disabled(isRendering)
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Wallpaper")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .sheet(isPresented: $isSharing) {
                if let img = shareImage {
                    ShareSheet(items: [img])
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Preview

    @ViewBuilder
    private var previewCard: some View {
        let previewSize = CGSize(width: 300, height: selectedSize == .iphone ? 650 : selectedSize == .ipad ? 225 : 188)
        switch selectedStyle {
        case .characterGrid:
            CharacterGridWallpaper(size: previewSize, characters: sampleChars, colorScheme: colorScheme)
        case .poetryStrip:
            PoetryStripWallpaper(size: previewSize, poem: poems[selectedPoemIndex], showPinyin: showPinyin, colorScheme: colorScheme)
        }
    }

    // MARK: - Render

    private func renderWallpaper(saveToPhotos: Bool) {
        isRendering = true
        isSaved = false
        let size = selectedSize.size
        let pinyinOn = showPinyin
        let poemIdx = selectedPoemIndex
        let scheme = colorScheme
        DispatchQueue.global(qos: .userInitiated).async {
            let chars = Array(db.characters.prefix(500).map(\.character))
            let image: UIImage?
            switch selectedStyle {
            case .characterGrid:
                let view = CharacterGridWallpaper(size: size, characters: chars, colorScheme: scheme)
                let renderer = ImageRenderer(content: view)
                renderer.scale = 1.0
                image = renderer.uiImage
            case .poetryStrip:
                let poem = poems[poemIdx]
                let view = PoetryStripWallpaper(size: size, poem: poem, showPinyin: pinyinOn, colorScheme: scheme)
                let renderer = ImageRenderer(content: view)
                renderer.scale = 1.0
                image = renderer.uiImage
            }
            DispatchQueue.main.async {
                isRendering = false
                if let img = image {
                    if saveToPhotos {
                        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
                        isSaved = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { isSaved = false }
                    } else {
                        shareImage = img
                        isSharing = true
                    }
                }
            }
        }
    }
}
