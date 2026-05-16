//
//  HandwritingRecognitionService.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import Foundation
import PencilKit
import Vision
import UIKit
import Combine

class HandwritingRecognitionService: NSObject, ObservableObject {
    
    func recognizeDrawing(_ drawing: PKDrawing, completion: @escaping (Result<String, Error>) -> Void) {
        guard !drawing.strokes.isEmpty else {
            completion(.failure(RecognitionError.noTextFound))
            return
        }
        let image = renderDrawingOnWhiteBackground(drawing)
        recognizeTextInImage(image, completion: completion)
    }

    private func renderDrawingOnWhiteBackground(_ drawing: PKDrawing) -> UIImage {
        let canvasSize = CGSize(width: 400, height: 400)
        let padding: CGFloat = 40

        // Scale drawing to fill the canvas
        let bounds = drawing.bounds
        let scale: CGFloat
        if bounds.width > 0 && bounds.height > 0 {
            let availableSize = CGSize(width: canvasSize.width - padding * 2,
                                      height: canvasSize.height - padding * 2)
            scale = min(availableSize.width / bounds.width, availableSize.height / bounds.height)
        } else {
            scale = 1.0
        }

        let transform = CGAffineTransform(translationX: -bounds.minX + padding / scale,
                                          y: -bounds.minY + padding / scale)
            .scaledBy(x: scale, y: scale)

        let scaledDrawing = drawing.transformed(using: transform)

        let renderer = UIGraphicsImageRenderer(size: canvasSize)
        return renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: canvasSize))
            let drawingImage = scaledDrawing.image(from: CGRect(origin: .zero, size: canvasSize), scale: UIScreen.main.scale)
            drawingImage.draw(in: CGRect(origin: .zero, size: canvasSize))
        }
    }

    private func recognizeTextInImage(_ image: UIImage, completion: @escaping (Result<String, Error>) -> Void) {
        guard let cgImage = image.cgImage else {
            completion(.failure(RecognitionError.invalidImage))
            return
        }

        let request = VNRecognizeTextRequest { request, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                completion(.failure(RecognitionError.noTextFound))
                return
            }

            let recognizedText = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }.joined(separator: "")

            if recognizedText.isEmpty {
                completion(.failure(RecognitionError.noTextFound))
            } else {
                completion(.success(recognizedText))
            }
        }

        request.recognitionLanguages = ["zh-Hans", "zh-Hant"]
        request.usesLanguageCorrection = true
        request.recognitionLevel = .accurate

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    // Analyze stroke accuracy (simplified implementation)
    func analyzeStrokeAccuracy(
        userStroke: PKStroke,
        referenceStroke: StrokeData,
        completion: @escaping (Double) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            // Simplified stroke analysis
            // In a real app, this would involve complex path comparison algorithms
            
            let strokePath = userStroke.path
            let referenceType = referenceStroke.type
            
            // Basic analysis based on stroke characteristics
            var accuracy: Double = 0.5
            
            // Get start and end points of the stroke
            let startPoint = strokePath.interpolatedLocation(at: 0)
            let endPoint = strokePath.interpolatedLocation(at: 1.0)
            
            let deltaX = endPoint.x - startPoint.x
            let deltaY = endPoint.y - startPoint.y
            
            // Check if stroke direction matches expected type
            switch referenceType {
            case .horizontal:
                if abs(deltaX) > abs(deltaY) * 2 {
                    accuracy += 0.3
                }
            case .vertical:
                if abs(deltaY) > abs(deltaX) * 2 {
                    accuracy += 0.3
                }
            case .leftFalling:
                if deltaX < 0 && deltaY > 0 {
                    accuracy += 0.3
                }
            case .rightFalling:
                if deltaX > 0 && deltaY > 0 {
                    accuracy += 0.3
                }
            case .turning:
                // More complex analysis needed for turning strokes
                accuracy += 0.2
            }
            
            // Add some randomness for demonstration
            accuracy += Double.random(in: -0.1...0.2)
            accuracy = max(0.0, min(1.0, accuracy))
            
            DispatchQueue.main.async {
                completion(accuracy)
            }
        }
    }
    
    // Extract individual strokes from a drawing
    func extractIndividualStrokes(from drawing: PKDrawing) -> [PKStroke] {
        return drawing.strokes
    }
    
    // Compare user drawing with reference character
    func compareWithReference(
        userDrawing: PKDrawing,
        referenceCharacter: ChineseCharacter,
        completion: @escaping (CharacterAnalysisResult) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            let userStrokes = userDrawing.strokes
            let referenceStrokes = referenceCharacter.strokes
            
            var strokeAccuracies: [Double] = []
            var overallAccuracy: Double = 0.0
            
            // Compare each stroke if counts match
            if userStrokes.count == referenceStrokes.count {
                for i in 0..<userStrokes.count {
                    self.analyzeStrokeAccuracy(
                        userStroke: userStrokes[i],
                        referenceStroke: referenceStrokes[i]
                    ) { accuracy in
                        strokeAccuracies.append(accuracy)
                        
                        if strokeAccuracies.count == referenceStrokes.count {
                            overallAccuracy = strokeAccuracies.reduce(0, +) / Double(strokeAccuracies.count)
                            
                            let result = CharacterAnalysisResult(
                                character: referenceCharacter,
                                overallAccuracy: overallAccuracy,
                                strokeAccuracies: strokeAccuracies,
                                feedback: self.generateFeedback(accuracy: overallAccuracy, strokeCount: userStrokes.count, expectedCount: referenceStrokes.count)
                            )
                            
                            DispatchQueue.main.async {
                                completion(result)
                            }
                        }
                    }
                }
            } else {
                // Handle different stroke counts
                let result = CharacterAnalysisResult(
                    character: referenceCharacter,
                    overallAccuracy: 0.3,
                    strokeAccuracies: [],
                    feedback: "Incorrect number of strokes. Expected \(referenceStrokes.count), got \(userStrokes.count)."
                )
                
                DispatchQueue.main.async {
                    completion(result)
                }
            }
        }
    }
    
    private func generateFeedback(accuracy: Double, strokeCount: Int, expectedCount: Int) -> String {
        if strokeCount != expectedCount {
            return "Incorrect number of strokes. Expected \(expectedCount), got \(strokeCount)."
        }
        
        if accuracy > 0.9 {
            return "Excellent! Your character writing is very accurate."
        } else if accuracy > 0.7 {
            return "Good job! Try to be more precise with stroke directions."
        } else if accuracy > 0.5 {
            return "Keep practicing. Focus on stroke order and direction."
        } else {
            return "Review the stroke order and try again."
        }
    }
}

// MARK: - Supporting Types

enum RecognitionError: Error, LocalizedError {
    case invalidImage
    case noTextFound
    case recognitionFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Invalid image for recognition"
        case .noTextFound:
            return "No text found in the image"
        case .recognitionFailed:
            return "Text recognition failed"
        }
    }
}

struct CharacterAnalysisResult {
    let character: ChineseCharacter
    let overallAccuracy: Double
    let strokeAccuracies: [Double]
    let feedback: String
}

// MARK: - Extensions

extension PKStroke {
    var simplifiedPath: [CGPoint] {
        var points: [CGPoint] = []
        let pointCount = 20 // Sample 20 points along the stroke
        
        for i in 0..<pointCount {
            let t = Double(i) / Double(pointCount - 1)
            let point = path.interpolatedLocation(at: t)
            points.append(point)
        }
        
        return points
    }
    
    var strokeDirection: StrokeDirection {
        let points = simplifiedPath
        guard points.count >= 2 else { return .unknown }
        
        let start = points.first!
        let end = points.last!
        
        let deltaX = end.x - start.x
        let deltaY = end.y - start.y
        
        let angle = atan2(deltaY, deltaX)
        let degrees = angle * 180 / .pi
        
        switch degrees {
        case -45...45:
            return .horizontal
        case 45...135:
            return .downward
        case 135...180, -180...(-135):
            return .leftward
        case -135...(-45):
            return .upward
        default:
            return .unknown
        }
    }
}

enum StrokeDirection {
    case horizontal
    case vertical
    case leftward
    case rightward
    case upward
    case downward
    case diagonal
    case curved
    case unknown
}

// Advanced stroke analysis helpers
extension HandwritingRecognitionService {
    
    private func calculateStrokeSimilarity(userPoints: [CGPoint], referencePoints: [CGPoint]) -> Double {
        guard !userPoints.isEmpty && !referencePoints.isEmpty else { return 0.0 }
        
        // Dynamic Time Warping for stroke comparison
        return dynamicTimeWarping(userPoints, referencePoints)
    }
    
    private func dynamicTimeWarping(_ sequence1: [CGPoint], _ sequence2: [CGPoint]) -> Double {
        let n = sequence1.count
        let m = sequence2.count
        
        // Create DTW matrix
        var dtw = Array(repeating: Array(repeating: Double.infinity, count: m + 1), count: n + 1)
        dtw[0][0] = 0.0
        
        for i in 1...n {
            for j in 1...m {
                let cost = distance(sequence1[i-1], sequence2[j-1])
                dtw[i][j] = cost + min(dtw[i-1][j], dtw[i][j-1], dtw[i-1][j-1])
            }
        }
        
        // Normalize by path length
        let maxLength = max(n, m)
        return 1.0 - (dtw[n][m] / (Double(maxLength) * 100.0)) // Assuming max distance of 100
    }
    
    private func distance(_ p1: CGPoint, _ p2: CGPoint) -> Double {
        let dx = p1.x - p2.x
        let dy = p1.y - p2.y
        return sqrt(Double(dx * dx + dy * dy))
    }
}