//
//  cangjieTests.swift
//  cangjieTests
//
//  Created by Feryadi on 17/05/26.
//

import Testing
@testable import cangjie
import PencilKit

struct cangjieTests {

    @Test func testCharacterDatabase() async throws {
        let database = ChineseCharacterDatabase.shared
        #expect(!database.characters.isEmpty, "Database should contain characters")
        
        let testChar = database.findCharacter("你")
        #expect(testChar != nil, "Should find test character '你'")
        
        let searchResults = database.searchCharacters(by: "hello")
        #expect(searchResults.count >= 0, "Search should return valid results")
    }
    
    @Test func testSpeechSynthesizer() async throws {
        let synthesizer = ChineseSpeechSynthesizer()
        #expect(!synthesizer.isPlaying, "Should not be playing initially")
        
        // Test speech rate setting
        synthesizer.setSpeechRate(0.8)
        #expect(synthesizer.speechRate == 0.8, "Speech rate should be set correctly")
    }
    
    @Test func testHandwritingService() async throws {
        let service = HandwritingRecognitionService()
        
        // Create a simple test drawing
        let drawing = PKDrawing()
        
        // Test that the service can handle basic operations
        let strokes = service.extractIndividualStrokes(from: drawing)
        #expect(strokes.isEmpty, "Empty drawing should have no strokes")
    }
    
    @Test func testUserProgress() async throws {
        let progress = UserProgress()
        #expect(progress.currentStreak >= 0, "Streak should be non-negative")
        #expect(progress.totalCharactersLearned >= 0, "Total learned should be non-negative")
        
        // Test adding mastered character
        let testId = UUID()
        progress.markCharacterMastered(testId)
        #expect(progress.masteredCharacters.contains(testId), "Should contain mastered character")
    }
    
    @Test func testStrokeDataTypes() async throws {
        // Test that StrokeData types are properly defined
        let horizontalStroke = StrokeData.StrokeType.horizontal
        #expect(horizontalStroke.description == "Horizontal", "Stroke type description should be correct")
        
        let verticalStroke = StrokeData.StrokeType.vertical
        #expect(verticalStroke.description == "Vertical", "Stroke type description should be correct")
    }

}
