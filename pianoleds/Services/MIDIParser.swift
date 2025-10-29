import Foundation

class MIDIParser {
    
    // Parse MIDI file data into notes
    // TODO: Integrate AudioKit for real MIDI parsing
    // For now, returns mock data
    func parse(midiData: Data) -> [MIDINote] {
        // This is a placeholder implementation
        // Real implementation will use AudioKit to parse MIDI files
        return generateMockNotes()
    }
    
    // Generate mock notes for testing (Für Elise opening)
    private func generateMockNotes() -> [MIDINote] {
        return [
            // Right hand melody
            MIDINote(noteNumber: 76, startTime: 0.0, duration: 0.3, velocity: 80, hand: .right),   // E
            MIDINote(noteNumber: 75, startTime: 0.3, duration: 0.3, velocity: 80, hand: .right),   // D#
            MIDINote(noteNumber: 76, startTime: 0.6, duration: 0.3, velocity: 80, hand: .right),   // E
            MIDINote(noteNumber: 75, startTime: 0.9, duration: 0.3, velocity: 80, hand: .right),   // D#
            MIDINote(noteNumber: 76, startTime: 1.2, duration: 0.3, velocity: 80, hand: .right),   // E
            MIDINote(noteNumber: 71, startTime: 1.5, duration: 0.3, velocity: 80, hand: .right),   // B
            MIDINote(noteNumber: 74, startTime: 1.8, duration: 0.3, velocity: 80, hand: .right),   // D
            MIDINote(noteNumber: 72, startTime: 2.1, duration: 0.6, velocity: 80, hand: .right),   // C
            
            // Left hand accompaniment
            MIDINote(noteNumber: 40, startTime: 0.0, duration: 0.6, velocity: 60, hand: .left),    // E
            MIDINote(noteNumber: 52, startTime: 0.6, duration: 0.6, velocity: 60, hand: .left),    // E
            MIDINote(noteNumber: 40, startTime: 1.2, duration: 0.6, velocity: 60, hand: .left),    // E
            MIDINote(noteNumber: 52, startTime: 1.8, duration: 0.6, velocity: 60, hand: .left),    // E
            
            // More right hand
            MIDINote(noteNumber: 76, startTime: 3.0, duration: 0.3, velocity: 80, hand: .right),
            MIDINote(noteNumber: 75, startTime: 3.3, duration: 0.3, velocity: 80, hand: .right),
            MIDINote(noteNumber: 76, startTime: 3.6, duration: 0.3, velocity: 80, hand: .right),
            MIDINote(noteNumber: 75, startTime: 3.9, duration: 0.3, velocity: 80, hand: .right),
            MIDINote(noteNumber: 76, startTime: 4.2, duration: 0.3, velocity: 80, hand: .right),
            MIDINote(noteNumber: 71, startTime: 4.5, duration: 0.3, velocity: 80, hand: .right),
            MIDINote(noteNumber: 74, startTime: 4.8, duration: 0.3, velocity: 80, hand: .right),
            MIDINote(noteNumber: 72, startTime: 5.1, duration: 0.3, velocity: 80, hand: .right),
            MIDINote(noteNumber: 69, startTime: 5.4, duration: 0.6, velocity: 80, hand: .right),   // A
            
            // More left hand
            MIDINote(noteNumber: 40, startTime: 3.0, duration: 0.6, velocity: 60, hand: .left),
            MIDINote(noteNumber: 52, startTime: 3.6, duration: 0.6, velocity: 60, hand: .left),
            MIDINote(noteNumber: 40, startTime: 4.2, duration: 0.6, velocity: 60, hand: .left),
            MIDINote(noteNumber: 52, startTime: 4.8, duration: 0.6, velocity: 60, hand: .left),
        ]
    }
}

// MARK: - AudioKit Integration (TODO)
/*
 To integrate real MIDI parsing with AudioKit:
 
 1. Add AudioKit dependency to Package.swift:
    .package(url: "https://github.com/AudioKit/AudioKit", from: "5.6.0")
 
 2. Import AudioKit and use MIDIFile:
    import AudioKit
 
 3. Parse real MIDI:
    func parse(midiData: Data) -> [MIDINote] {
        guard let midiFile = try? AKMIDIFile(data: midiData) else {
            return []
        }
        
        var notes: [MIDINote] = []
        
        for track in midiFile.tracks {
            for event in track.events {
                if event.type == .noteOn {
                    // Extract note number, timing, velocity
                    // Determine hand based on track or note range
                    // Create MIDINote objects
                }
            }
        }
        
        return notes.sorted { $0.startTime < $1.startTime }
    }
 
 4. Hand separation logic:
    - Track-based: If MIDI has separate tracks for left/right
    - Range-based: Notes below middle C (60) = left, above = right
    - Overlap detection: If both hands play same note = both
 */

