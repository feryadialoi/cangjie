//
//  ChineseCharacterDatabase.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import Foundation
import SwiftUI

class ChineseCharacterDatabase: ObservableObject {
    static let shared = ChineseCharacterDatabase()
    
    @Published var characters: [ChineseCharacter] = []
    private var characterLookup: [String: ChineseCharacter] = [:]
    
    private init() {
        loadCharacters()
    }
    
    func findCharacter(_ char: String) -> ChineseCharacter? {
        return characterLookup[char]
    }
    
    func searchCharacters(by query: String) -> [ChineseCharacter] {
        let lowercaseQuery = query.lowercased()
        return characters.filter { character in
            character.character.contains(query) ||
            character.pinyin.lowercased().contains(lowercaseQuery) ||
            character.meaning.lowercased().contains(lowercaseQuery)
        }
    }
    
    func getCharactersByDifficulty(_ level: ChineseCharacter.DifficultyLevel) -> [ChineseCharacter] {
        return characters.filter { $0.difficulty == level }
    }
    
    private func loadCharacters() {
        // Sample character data - in a real app, this would load from a JSON file or database
        characters = createSampleCharacters()
        
        // Create lookup dictionary for fast access
        characterLookup = Dictionary(uniqueKeysWithValues: characters.map { ($0.character, $0) })
    }
    
    private func createSampleCharacters() -> [ChineseCharacter] {
        return [
            // Basic characters
            ChineseCharacter(
                character: "你",
                pinyin: "nǐ",
                meaning: "you",
                strokes: createStrokesForNi(),
                radicals: ["亻", "尔"],
                examples: ["你好", "你们", "你的"],
                difficulty: .beginner
            ),
            
            ChineseCharacter(
                character: "好",
                pinyin: "hǎo",
                meaning: "good, well",
                strokes: createStrokesForHao(),
                radicals: ["女", "子"],
                examples: ["你好", "很好", "好人"],
                difficulty: .beginner
            ),
            
            ChineseCharacter(
                character: "我",
                pinyin: "wǒ",
                meaning: "I, me",
                strokes: createStrokesForWo(),
                radicals: ["手", "戈"],
                examples: ["我是", "我的", "我们"],
                difficulty: .beginner
            ),
            
            ChineseCharacter(
                character: "是",
                pinyin: "shì",
                meaning: "to be, yes",
                strokes: createStrokesForShi(),
                radicals: ["日", "正"],
                examples: ["我是", "这是", "不是"],
                difficulty: .beginner
            ),
            
            ChineseCharacter(
                character: "的",
                pinyin: "de",
                meaning: "possessive particle",
                strokes: createStrokesForDe(),
                radicals: ["白", "勺"],
                examples: ["我的", "你的", "他的"],
                difficulty: .beginner
            ),
            
            // Intermediate characters
            ChineseCharacter(
                character: "学",
                pinyin: "xué",
                meaning: "to learn, study",
                strokes: createStrokesForXue(),
                radicals: ["学", "子"],
                examples: ["学习", "学生", "大学"],
                difficulty: .intermediate
            ),
            
            ChineseCharacter(
                character: "习",
                pinyin: "xí",
                meaning: "to practice, exercise",
                strokes: createStrokesForXi(),
                radicals: ["羽", "白"],
                examples: ["学习", "练习", "习惯"],
                difficulty: .intermediate
            ),
            
            ChineseCharacter(
                character: "中",
                pinyin: "zhōng",
                meaning: "middle, center, China",
                strokes: createStrokesForZhong(),
                radicals: ["丨", "口"],
                examples: ["中国", "中文", "中间"],
                difficulty: .intermediate
            ),
            
            // Advanced characters
            ChineseCharacter(
                character: "龍",
                pinyin: "lóng",
                meaning: "dragon",
                strokes: createStrokesForLong(),
                radicals: ["龍"],
                examples: ["龍王", "飛龍", "龍舟"],
                difficulty: .advanced
            ),
            
            ChineseCharacter(
                character: "鳳",
                pinyin: "fèng",
                meaning: "phoenix",
                strokes: createStrokesForFeng(),
                radicals: ["鳥", "几"],
                examples: ["鳳凰", "鳳梨", "鳳毛"],
                difficulty: .advanced
            )
        ]
    }
    
    // MARK: - Stroke Creation Methods
    // These methods create simplified stroke data for demonstration
    // In a real app, these would be loaded from detailed stroke order databases
    
    private func createStrokesForNi() -> [StrokeData] {
        return [
            StrokeData(order: 1, path: "M10,20 L30,20", type: .leftFalling),
            StrokeData(order: 2, path: "M30,20 L30,80", type: .vertical),
            StrokeData(order: 3, path: "M35,25 L55,25", type: .horizontal),
            StrokeData(order: 4, path: "M40,25 L40,50", type: .vertical),
            StrokeData(order: 5, path: "M55,25 L55,50", type: .vertical),
            StrokeData(order: 6, path: "M35,50 L55,50", type: .horizontal),
            StrokeData(order: 7, path: "M35,75 L55,75", type: .horizontal)
        ]
    }
    
    private func createStrokesForHao() -> [StrokeData] {
        return [
            StrokeData(order: 1, path: "M15,20 L15,40", type: .rightFalling),
            StrokeData(order: 2, path: "M10,30 L25,30", type: .horizontal),
            StrokeData(order: 3, path: "M10,45 L25,45", type: .horizontal),
            StrokeData(order: 4, path: "M35,20 L35,35", type: .vertical),
            StrokeData(order: 5, path: "M30,35 L50,35", type: .horizontal),
            StrokeData(order: 6, path: "M45,20 L45,50", type: .vertical)
        ]
    }
    
    private func createStrokesForWo() -> [StrokeData] {
        return [
            StrokeData(order: 1, path: "M10,20 L20,20", type: .horizontal),
            StrokeData(order: 2, path: "M15,20 L15,30", type: .vertical),
            StrokeData(order: 3, path: "M10,30 L30,30", type: .horizontal),
            StrokeData(order: 4, path: "M20,30 L40,50", type: .rightFalling),
            StrokeData(order: 5, path: "M40,30 L20,50", type: .leftFalling),
            StrokeData(order: 6, path: "M45,40 L55,30", type: .leftFalling),
            StrokeData(order: 7, path: "M55,30 L65,40", type: .rightFalling)
        ]
    }
    
    private func createStrokesForShi() -> [StrokeData] {
        return [
            StrokeData(order: 1, path: "M10,20 L50,20", type: .horizontal),
            StrokeData(order: 2, path: "M15,20 L15,35", type: .vertical),
            StrokeData(order: 3, path: "M45,20 L45,35", type: .vertical),
            StrokeData(order: 4, path: "M10,35 L50,35", type: .horizontal),
            StrokeData(order: 5, path: "M10,50 L50,50", type: .horizontal),
            StrokeData(order: 6, path: "M20,35 L20,65", type: .vertical),
            StrokeData(order: 7, path: "M40,35 L40,65", type: .vertical),
            StrokeData(order: 8, path: "M10,65 L50,65", type: .horizontal)
        ]
    }
    
    private func createStrokesForDe() -> [StrokeData] {
        return [
            StrokeData(order: 1, path: "M10,20 L30,20", type: .horizontal),
            StrokeData(order: 2, path: "M15,20 L15,35", type: .vertical),
            StrokeData(order: 3, path: "M25,20 L25,35", type: .vertical),
            StrokeData(order: 4, path: "M10,35 L30,35", type: .horizontal),
            StrokeData(order: 5, path: "M10,50 L30,50", type: .horizontal),
            StrokeData(order: 6, path: "M35,25 L45,35", type: .rightFalling),
            StrokeData(order: 7, path: "M35,50 L50,50", type: .horizontal),
            StrokeData(order: 8, path: "M40,35 L40,65", type: .vertical)
        ]
    }
    
    private func createStrokesForXue() -> [StrokeData] {
        return [
            StrokeData(order: 1, path: "M10,15 L20,25", type: .rightFalling),
            StrokeData(order: 2, path: "M20,25 L10,35", type: .leftFalling),
            StrokeData(order: 3, path: "M25,15 L35,25", type: .rightFalling),
            StrokeData(order: 4, path: "M35,25 L25,35", type: .leftFalling),
            StrokeData(order: 5, path: "M5,40 L40,40", type: .horizontal),
            StrokeData(order: 6, path: "M10,50 L30,50", type: .horizontal),
            StrokeData(order: 7, path: "M15,40 L15,65", type: .vertical),
            StrokeData(order: 8, path: "M25,40 L25,65", type: .vertical)
        ]
    }
    
    private func createStrokesForXi() -> [StrokeData] {
        return [
            StrokeData(order: 1, path: "M10,20 L30,20", type: .horizontal),
            StrokeData(order: 2, path: "M20,15 L20,30", type: .vertical),
            StrokeData(order: 3, path: "M15,30 L25,40", type: .rightFalling),
            StrokeData(order: 4, path: "M25,40 L15,50", type: .leftFalling),
            StrokeData(order: 5, path: "M35,30 L45,40", type: .rightFalling),
            StrokeData(order: 6, path: "M45,40 L35,50", type: .leftFalling)
        ]
    }
    
    private func createStrokesForZhong() -> [StrokeData] {
        return [
            StrokeData(order: 1, path: "M30,15 L30,65", type: .vertical),
            StrokeData(order: 2, path: "M10,25 L50,25", type: .horizontal),
            StrokeData(order: 3, path: "M15,35 L45,35", type: .horizontal),
            StrokeData(order: 4, path: "M10,55 L50,55", type: .horizontal)
        ]
    }
    
    private func createStrokesForLong() -> [StrokeData] {
        // Simplified strokes for 龍 (dragon) - a complex character
        return [
            StrokeData(order: 1, path: "M10,10 L20,10", type: .horizontal),
            StrokeData(order: 2, path: "M15,10 L15,20", type: .vertical),
            StrokeData(order: 3, path: "M25,15 L35,25", type: .rightFalling),
            StrokeData(order: 4, path: "M35,25 L25,35", type: .leftFalling),
            StrokeData(order: 5, path: "M10,40 L50,40", type: .horizontal),
            StrokeData(order: 6, path: "M20,40 L20,60", type: .vertical),
            StrokeData(order: 7, path: "M40,40 L40,60", type: .vertical),
            StrokeData(order: 8, path: "M15,60 L45,60", type: .horizontal),
            StrokeData(order: 9, path: "M30,20 L30,80", type: .vertical),
            StrokeData(order: 10, path: "M10,80 L50,80", type: .horizontal),
            StrokeData(order: 11, path: "M55,25 L65,35", type: .rightFalling),
            StrokeData(order: 12, path: "M65,35 L55,45", type: .leftFalling),
            StrokeData(order: 13, path: "M55,55 L70,55", type: .horizontal),
            StrokeData(order: 14, path: "M60,45 L60,70", type: .vertical),
            StrokeData(order: 15, path: "M55,70 L70,70", type: .horizontal),
            StrokeData(order: 16, path: "M75,30 L75,75", type: .vertical)
        ]
    }
    
    private func createStrokesForFeng() -> [StrokeData] {
        // Simplified strokes for 鳳 (phoenix) - a complex character
        return [
            StrokeData(order: 1, path: "M10,15 L25,15", type: .horizontal),
            StrokeData(order: 2, path: "M15,15 L15,25", type: .vertical),
            StrokeData(order: 3, path: "M10,25 L25,25", type: .horizontal),
            StrokeData(order: 4, path: "M30,20 L40,30", type: .rightFalling),
            StrokeData(order: 5, path: "M40,30 L30,40", type: .leftFalling),
            StrokeData(order: 6, path: "M10,45 L45,45", type: .horizontal),
            StrokeData(order: 7, path: "M20,45 L20,65", type: .vertical),
            StrokeData(order: 8, path: "M35,45 L35,65", type: .vertical),
            StrokeData(order: 9, path: "M15,65 L40,65", type: .horizontal),
            StrokeData(order: 10, path: "M50,25 L60,35", type: .rightFalling),
            StrokeData(order: 11, path: "M60,35 L50,45", type: .leftFalling),
            StrokeData(order: 12, path: "M65,30 L75,40", type: .rightFalling),
            StrokeData(order: 13, path: "M75,40 L65,50", type: .leftFalling),
            StrokeData(order: 14, path: "M50,55 L80,55", type: .horizontal)
        ]
    }
}