import Foundation

struct MIDINote: Identifiable, Hashable {
    let id = UUID()
    let noteNumber: Int // MIDI note number (21-108 for 88-key piano)
    let startTime: Double // seconds
    let duration: Double // seconds
    let velocity: Int // 0-127
    let hand: Hand // left, right, or both
    
    enum Hand: String, Codable {
        case left
        case right
        case both
        
        var color: (r: UInt8, g: UInt8, b: UInt8) {
            switch self {
            case .left:
                return (255, 0, 0) // Red
            case .right:
                return (0, 0, 255) // Blue
            case .both:
                return (128, 0, 128) // Purple
            }
        }
    }
    
    var endTime: Double {
        return startTime + duration
    }
    
    // Convert MIDI note number to piano key index (0-87 for 88 keys)
    var pianoKeyIndex: Int {
        return noteNumber - 21 // A0 is MIDI note 21, our first key
    }
}

// Sample data for testing
extension MIDINote {
    static let samples: [MIDINote] = [
        MIDINote(noteNumber: 60, startTime: 0.0, duration: 1.0, velocity: 80, hand: .right),
        MIDINote(noteNumber: 64, startTime: 1.0, duration: 1.0, velocity: 80, hand: .right),
        MIDINote(noteNumber: 67, startTime: 2.0, duration: 1.0, velocity: 80, hand: .right),
        MIDINote(noteNumber: 48, startTime: 0.0, duration: 3.0, velocity: 60, hand: .left)
    ]
}

