import SwiftUI

struct SongRowView: View {
    let song: Song
    let isFavorite: Bool
    let onTap: () -> Void
    let onFavoriteToggle: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Placeholder for album art (not used, but keeping space for visual balance)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "music.note")
                            .foregroundColor(.gray)
                    )
                
                // Song info
                VStack(alignment: .leading, spacing: 4) {
                    Text(song.title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        if song.isPremium {
                            Image(systemName: "star.fill")
                                .font(.caption2)
                                .foregroundColor(.yellow)
                        }
                        
                        Text(song.composer)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                    
                    HStack(spacing: 8) {
                        Text(song.genre)
                        Text("•")
                        Text(song.difficulty)
                        Text("•")
                        Text(song.durationFormatted)
                    }
                    .font(.caption2)
                    .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Favorite button
                Button(action: onFavoriteToggle) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.title3)
                        .foregroundColor(isFavorite ? .red : .gray)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .background(Color.clear)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    VStack(spacing: 0) {
        SongRowView(
            song: Song.sample,
            isFavorite: false,
            onTap: {},
            onFavoriteToggle: {}
        )
        
        SongRowView(
            song: Song(
                id: UUID(),
                title: "Clair de Lune",
                composer: "Claude Debussy",
                genre: "Classical",
                difficulty: "Advanced",
                durationSeconds: 300,
                midiFileUrl: "",
                isPremium: true,
                playCount: 750,
                createdAt: Date()
            ),
            isFavorite: true,
            onTap: {},
            onFavoriteToggle: {}
        )
    }
    .background(Color.black)
}

