import SwiftUI

struct PianoKeyboardView: View {
    let activeNotes: Set<MIDINote>
    let compact: Bool // true for small view, false for full view
    
    private let whiteKeyCount = 52 // 88 keys = 52 white + 36 black
    private let blackKeyPattern = [1, 1, 0, 1, 1, 1, 0] // Pattern of black keys in an octave
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                // White keys
                HStack(spacing: 0) {
                    ForEach(0..<88, id: \.self) { keyIndex in
                        if isWhiteKey(keyIndex) {
                            WhiteKeyView(
                                keyIndex: keyIndex,
                                isActive: isKeyActive(keyIndex),
                                activeColor: getKeyColor(keyIndex),
                                width: whiteKeyWidth(geometry: geometry),
                                height: keyHeight(geometry: geometry)
                            )
                        }
                    }
                }
                
                // Black keys (overlaid on top)
                HStack(spacing: 0) {
                    ForEach(0..<88, id: \.self) { keyIndex in
                        if isWhiteKey(keyIndex) {
                            ZStack(alignment: .topTrailing) {
                                Color.clear
                                    .frame(width: whiteKeyWidth(geometry: geometry))
                                
                                if shouldDrawBlackKey(after: keyIndex) {
                                    BlackKeyView(
                                        keyIndex: keyIndex + 1,
                                        isActive: isKeyActive(keyIndex + 1),
                                        activeColor: getKeyColor(keyIndex + 1),
                                        width: blackKeyWidth(geometry: geometry),
                                        height: blackKeyHeight(geometry: geometry)
                                    )
                                    .offset(x: blackKeyWidth(geometry: geometry) / 2)
                                }
                            }
                        }
                    }
                }
            }
        }
        .frame(height: compact ? 60 : 120)
        .background(Color.black)
    }
    
    private func whiteKeyWidth(geometry: GeometryProxy) -> CGFloat {
        return geometry.size.width / CGFloat(whiteKeyCount)
    }
    
    private func blackKeyWidth(geometry: GeometryProxy) -> CGFloat {
        return whiteKeyWidth(geometry: geometry) * 0.6
    }
    
    private func keyHeight(geometry: GeometryProxy) -> CGFloat {
        return compact ? 60 : 120
    }
    
    private func blackKeyHeight(geometry: GeometryProxy) -> CGFloat {
        return keyHeight(geometry: geometry) * 0.6
    }
    
    private func isWhiteKey(_ keyIndex: Int) -> Bool {
        let noteInOctave = (keyIndex + 9) % 12 // A0 is our first key
        return [0, 2, 4, 5, 7, 9, 11].contains(noteInOctave) // C, D, E, F, G, A, B
    }
    
    private func shouldDrawBlackKey(after whiteKeyIndex: Int) -> Bool {
        guard whiteKeyIndex < 87 else { return false }
        return !isWhiteKey(whiteKeyIndex + 1)
    }
    
    private func isKeyActive(_ keyIndex: Int) -> Bool {
        return activeNotes.contains { $0.pianoKeyIndex == keyIndex }
    }
    
    private func getKeyColor(_ keyIndex: Int) -> Color {
        guard let note = activeNotes.first(where: { $0.pianoKeyIndex == keyIndex }) else {
            return .clear
        }
        
        switch note.hand {
        case .left:
            return .red
        case .right:
            return .blue
        case .both:
            return .purple
        }
    }
}

struct WhiteKeyView: View {
    let keyIndex: Int
    let isActive: Bool
    let activeColor: Color
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        Rectangle()
            .fill(isActive ? activeColor : Color.white)
            .frame(width: width, height: height)
            .border(Color.black, width: 1)
    }
}

struct BlackKeyView: View {
    let keyIndex: Int
    let isActive: Bool
    let activeColor: Color
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        Rectangle()
            .fill(isActive ? activeColor : Color.black)
            .frame(width: width, height: height)
            .border(Color.gray, width: 0.5)
    }
}

#Preview {
    VStack(spacing: 20) {
        Text("Full Keyboard")
            .font(.headline)
        PianoKeyboardView(
            activeNotes: Set([
                MIDINote(noteNumber: 60, startTime: 0, duration: 1, velocity: 80, hand: .right),
                MIDINote(noteNumber: 64, startTime: 0, duration: 1, velocity: 80, hand: .right),
                MIDINote(noteNumber: 48, startTime: 0, duration: 1, velocity: 80, hand: .left)
            ]),
            compact: false
        )
        
        Text("Compact Keyboard")
            .font(.headline)
        PianoKeyboardView(
            activeNotes: Set([
                MIDINote(noteNumber: 60, startTime: 0, duration: 1, velocity: 80, hand: .both)
            ]),
            compact: true
        )
    }
    .padding()
}

