import Foundation

struct Song: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String
    let composer: String
    let genre: String
    let difficulty: String // "Beginner", "Intermediate", "Advanced"
    let durationSeconds: Int
    let midiFileUrl: String
    let isPremium: Bool
    let playCount: Int
    let createdAt: Date
    
    var durationFormatted: String {
        let minutes = durationSeconds / 60
        let seconds = durationSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case composer
        case genre
        case difficulty
        case durationSeconds = "duration_seconds"
        case midiFileUrl = "midi_file_url"
        case isPremium = "is_premium"
        case playCount = "play_count"
        case createdAt = "created_at"
    }
}

// Sample data for preview
extension Song {
    static let sample = Song(
        id: UUID(),
        title: "Für Elise",
        composer: "Ludwig van Beethoven",
        genre: "Classical",
        difficulty: "Intermediate",
        durationSeconds: 180,
        midiFileUrl: "https://example.com/fur-elise.mid",
        isPremium: false,
        playCount: 1250,
        createdAt: Date()
    )
    
    static let samples: [Song] = [
        Song(id: UUID(), title: "Für Elise", composer: "Ludwig van Beethoven", genre: "Classical", difficulty: "Intermediate", durationSeconds: 180, midiFileUrl: "", isPremium: false, playCount: 1250, createdAt: Date()),
        Song(id: UUID(), title: "Moonlight Sonata", composer: "Ludwig van Beethoven", genre: "Classical", difficulty: "Advanced", durationSeconds: 360, midiFileUrl: "", isPremium: false, playCount: 980, createdAt: Date()),
        Song(id: UUID(), title: "Twinkle Twinkle Little Star", composer: "Traditional", genre: "Children", difficulty: "Beginner", durationSeconds: 60, midiFileUrl: "", isPremium: false, playCount: 2100, createdAt: Date()),
        Song(id: UUID(), title: "Clair de Lune", composer: "Claude Debussy", genre: "Classical", difficulty: "Advanced", durationSeconds: 300, midiFileUrl: "", isPremium: true, playCount: 750, createdAt: Date()),
        Song(id: UUID(), title: "Happy Birthday", composer: "Traditional", genre: "Children", difficulty: "Beginner", durationSeconds: 30, midiFileUrl: "", isPremium: false, playCount: 3200, createdAt: Date())
    ]
}

