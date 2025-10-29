import SwiftUI

struct LibraryView: View {
    @StateObject private var viewModel = LibraryViewModel()
    @State private var selectedSong: Song?
    @State private var showPlayer = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Filter bar
                            FilterBarView(viewModel: viewModel)
                            
                            // Show filtered results if filters are active
                            if viewModel.selectedGenre != nil || viewModel.selectedDifficulty != nil || viewModel.showFavoritesOnly {
                                filteredSongsSection
                            } else {
                                // Show categorized sections
                                popularSection
                                recentlyAddedSection
                                genreSections
                            }
                        }
                    }
                }
            }
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await viewModel.loadSongs()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .task {
            await viewModel.loadSongs()
        }
        .fullScreenCover(isPresented: $showPlayer) {
            if let song = selectedSong {
                PlayerView(song: song)
                    .environmentObject(viewModel)
            }
        }
    }
    
    private var filteredSongsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Results (\(viewModel.filteredSongs.count))")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
            
            LazyVStack(spacing: 0) {
                ForEach(viewModel.filteredSongs) { song in
                    SongRowView(
                        song: song,
                        isFavorite: viewModel.isFavorite(song),
                        onTap: {
                            selectedSong = song
                            showPlayer = true
                        },
                        onFavoriteToggle: {
                            Task {
                                await viewModel.toggleFavorite(song)
                            }
                        }
                    )
                    
                    Divider()
                        .background(Color.gray.opacity(0.3))
                }
            }
        }
    }
    
    private var popularSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Popular")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.popularSongs()) { song in
                        SongCard(
                            song: song,
                            isFavorite: viewModel.isFavorite(song),
                            onTap: {
                                selectedSong = song
                                showPlayer = true
                            },
                            onFavoriteToggle: {
                                Task {
                                    await viewModel.toggleFavorite(song)
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    private var recentlyAddedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recently Added")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.recentlyAdded()) { song in
                        SongCard(
                            song: song,
                            isFavorite: viewModel.isFavorite(song),
                            onTap: {
                                selectedSong = song
                                showPlayer = true
                            },
                            onFavoriteToggle: {
                                Task {
                                    await viewModel.toggleFavorite(song)
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    private var genreSections: some View {
        ForEach(viewModel.songsByGenre(), id: \.genre) { genreGroup in
            VStack(alignment: .leading, spacing: 12) {
                Text(genreGroup.genre)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(genreGroup.songs) { song in
                            SongCard(
                                song: song,
                                isFavorite: viewModel.isFavorite(song),
                                onTap: {
                                    selectedSong = song
                                    showPlayer = true
                                },
                                onFavoriteToggle: {
                                    Task {
                                        await viewModel.toggleFavorite(song)
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }
}

struct SongCard: View {
    let song: Song
    let isFavorite: Bool
    let onTap: () -> Void
    let onFavoriteToggle: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                // Placeholder image
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 150, height: 150)
                    .overlay(
                        VStack {
                            Image(systemName: "music.note")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                            
                            if song.isPremium {
                                Image(systemName: "star.fill")
                                    .font(.caption)
                                    .foregroundColor(.yellow)
                                    .padding(.top, 4)
                            }
                        }
                    )
                
                // Song info
                VStack(alignment: .leading, spacing: 4) {
                    Text(song.title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    Text(song.composer)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(1)
                    
                    HStack(spacing: 4) {
                        Text(song.difficulty)
                        Text("•")
                        Text(song.durationFormatted)
                    }
                    .font(.caption2)
                    .foregroundColor(.gray)
                }
                .frame(width: 150, alignment: .leading)
                
                // Favorite button
                Button(action: onFavoriteToggle) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.caption)
                        .foregroundColor(isFavorite ? .red : .gray)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    LibraryView()
}

