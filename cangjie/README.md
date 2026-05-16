# Cangjie - Chinese Language Learning App

## Overview

Cangjie is a comprehensive Chinese language communication app that provides multiple features for learning and recognizing Chinese characters (Hanzi). The app includes camera-based character recognition, character library browsing, handwriting practice, speech synthesis, and progress tracking.

## Features

### 1. Camera Recognition (扫描 - Scan)
- Real-time camera-based Chinese character recognition using Vision framework
- Bounding box overlays showing recognized characters
- Tap to hear pronunciation and view character details
- Photo capture for more detailed analysis
- Flash and camera switching support

### 2. Character Library (字库 - Library)
- Comprehensive database of Chinese characters with pinyin, meanings, and stroke orders
- Search functionality by character, pinyin, or meaning
- Filter by difficulty levels (Beginner, Intermediate, Advanced)
- Progress tracking showing mastered characters
- Audio playback for character pronunciation

### 3. Handwriting Practice (写字 - Write)
- Apple Pencil support for natural handwriting experience
- Character recognition of handwritten text
- Stroke order guidance and practice
- Character practice mode with accuracy feedback
- Undo/redo functionality

### 4. Progress Tracking (进度 - Progress)
- Overall learning progress visualization
- Learning streak tracking
- Progress breakdown by difficulty level
- Recent practice activity history
- Circular and linear progress indicators

### 5. Settings (设置 - Settings)
- Speech synthesis customization (rate, voice language)
- Learning preferences (stroke animation, timeouts)
- Data management (export/import progress)
- App appearance settings

## Technical Architecture

### Core Components

1. **Models.swift** - Data structures for characters, strokes, practice sessions
2. **ChineseCharacterDatabase.swift** - Character data management and lookup
3. **ChineseSpeechSynthesizer.swift** - Text-to-speech functionality
4. **TextRecognitionService.swift** - Camera-based character recognition
5. **HandwritingRecognitionService.swift** - Handwriting analysis and recognition

### Key Features Implementation

#### Vision Framework Integration
- Real-time text recognition from camera feed
- Image-based character recognition from photos
- Chinese-specific language models (zh-Hans, zh-Hant)

#### Speech Synthesis
- AVSpeechSynthesizer for Chinese pronunciation
- Multiple voice options (Simplified/Traditional Chinese)
- Adjustable speech rate and pronunciation

#### Handwriting Support
- PencilKit integration for natural drawing experience
- Custom stroke analysis algorithms
- Practice mode with guided stroke order

#### Data Persistence
- Core Data support for user progress
- Character database with stroke order information
- Practice session history and accuracy tracking

## Required Permissions and Setup

### Info.plist Requirements

Add these entries to your Info.plist file:

```xml
<key>NSCameraUsageDescription</key>
<string>This app uses the camera to recognize Chinese characters in real time, helping you learn their pronunciation and meaning.</string>

<key>NSMicrophoneUsageDescription</key>
<string>This app may use the microphone for voice recognition features to help with Chinese pronunciation practice.</string>

<key>NSSpeechRecognitionUsageDescription</key>
<string>This app uses speech recognition to help you practice Chinese pronunciation.</string>
```

### Required Frameworks

The app uses these Apple frameworks:
- SwiftUI (UI framework)
- Vision (text recognition)
- AVFoundation (speech synthesis, camera)
- PencilKit (handwriting support)
- Combine (reactive programming)
- VisionKit (document scanning)

### Privacy Considerations

- Camera access is required for character recognition
- Speech synthesis is performed on-device
- User progress data is stored locally
- No personal data is transmitted to external servers

## Character Database

The app includes a sample character database with:
- Common Chinese characters (你, 好, 我, 是, 的, etc.)
- Pinyin pronunciations with tone marks
- English meanings and example usage
- Stroke order data for practice
- Difficulty level classifications

### Expanding the Database

To add more characters, update the `createSampleCharacters()` method in `ChineseCharacterDatabase.swift`:

```swift
ChineseCharacter(
    character: "新",
    pinyin: "xīn",
    meaning: "new, fresh",
    strokes: createStrokesForXin(),
    radicals: ["斤", "木"],
    examples: ["新年", "新的", "新闻"],
    difficulty: .intermediate
)
```

## Development Notes

### Performance Optimization
- Character lookup uses dictionary for O(1) access
- Vision requests are performed on background queues
- UI updates are dispatched to main queue
- Image processing is optimized for real-time performance

### Accessibility
- VoiceOver support for all UI elements
- High contrast mode compatibility
- Dynamic Type support for text scaling
- Haptic feedback for important interactions

### Localization
- String resources support multiple languages
- RTL layout support for Arabic/Hebrew interfaces
- Cultural considerations for Chinese learners

## Testing

### Unit Testing
- Character database functionality
- Speech synthesis configuration
- Progress tracking calculations
- Search and filtering algorithms

### Integration Testing
- Camera permission handling
- Vision framework integration
- Audio playback functionality
- Handwriting recognition accuracy

### UI Testing
- Navigation between tabs
- Character detail view presentation
- Settings modification
- Practice session flow

## Deployment

### App Store Requirements
- Include privacy policy for camera and audio usage
- Provide app description in multiple languages
- Include screenshots showing key features
- Comply with educational app guidelines

### Version Control
- Use semantic versioning (e.g., 1.0.0)
- Tag releases with character database updates
- Maintain changelog for feature additions

## Future Enhancements

### Planned Features
- Additional character sets (Traditional Chinese)
- Voice pronunciation practice
- Spaced repetition learning algorithm
- Social features for sharing progress
- Offline character recognition models

### Technical Improvements
- Core ML model integration for better recognition
- CloudKit sync for cross-device progress
- Widget support for quick character lookup
- Apple Watch companion app

## Support and Maintenance

### Regular Updates
- Character database expansion
- iOS version compatibility
- Performance improvements
- Bug fixes and stability

### User Feedback Integration
- In-app feedback collection
- App Store review monitoring
- Feature request tracking
- Usage analytics (privacy-compliant)

## License and Attribution

### Third-Party Dependencies
- None required for basic functionality
- Optional: Enhanced ML models for recognition
- Consider open-source stroke order data

### Attribution Requirements
- Character stroke order data sources
- Font licensing for Chinese characters
- Icon and image attribution

---

## Getting Started

1. Clone the repository
2. Open `cangjie.xcodeproj` in Xcode
3. Add required Info.plist entries
4. Build and run on device (camera features require physical device)
5. Grant camera and speech permissions when prompted
6. Start learning Chinese characters!

For questions or contributions, please refer to the project documentation or contact the development team.