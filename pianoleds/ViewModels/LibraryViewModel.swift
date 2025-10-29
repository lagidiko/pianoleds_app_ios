import Foundation
import Combine

@MainActor
class LibraryViewModel: ObservableObject {
    @Published var allSongs: [Song] = []
    @Published var filteredSongs: [Song] = []
    @Published var favorites: Set<UUID> = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    @Published var selectedGenre: String? = nil
    @Published var selectedDifficulty: String? = nil
    @Published var showFavoritesOnly = false
    
    private let supabase = SupabaseService.shared
    private var cancellables = Set<AnyCancellable>()
    
    var genres: [String] {
        let allGenres = Set(allSongs.map { $0.genre })
        return Array(allGenres).sorted()
    }
    
    var difficulties = ["Beginner", "Intermediate", "Advanced"]
    
    init() {
        // Observe authentication state
        supabase.$isAuthenticated
            .sink { [weak self] isAuth in
                if isAuth {
                    Task {
                        await self?.loadFavorites()
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    func loadSongs() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load all songs (premium check will be done when playing)
            let songs = try await supabase.fetchAllSongs()
            allSongs = songs
            applyFilters()
            
            // Load favorites if authenticated
            if supabase.isAuthenticated {
                await loadFavorites()
            }
        } catch {
            errorMessage = "Failed to load songs: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func loadFavorites() async {
        guard supabase.isAuthenticated else {
            favorites.removeAll()
            return
        }
        
        do {
            let favoriteSongs = try await supabase.fetchFavorites()
            favorites = Set(favoriteSongs.map { $0.id })
        } catch {
            print("Failed to load favorites: \(error)")
        }
    }
    
    func toggleFavorite(_ song: Song) async {
        guard supabase.isAuthenticated else {
            errorMessage = "Please sign in to add favorites"
            return
        }
        
        let isFavorite = favorites.contains(song.id)
        
        do {
            if isFavorite {
                try await supabase.removeFavorite(songId: song.id)
                favorites.remove(song.id)
            } else {
                try await supabase.addFavorite(songId: song.id)
                favorites.insert(song.id)
            }
        } catch {
            errorMessage = "Failed to update favorite: \(error.localizedDescription)"
        }
    }
    
    func isFavorite(_ song: Song) -> Bool {
        return favorites.contains(song.id)
    }
    
    func setGenreFilter(_ genre: String?) {
        selectedGenre = genre
        applyFilters()
    }
    
    func setDifficultyFilter(_ difficulty: String?) {
        selectedDifficulty = difficulty
        applyFilters()
    }
    
    func toggleFavoritesFilter() {
        showFavoritesOnly.toggle()
        applyFilters()
    }
    
    func clearFilters() {
        selectedGenre = nil
        selectedDifficulty = nil
        showFavoritesOnly = false
        applyFilters()
    }
    
    private func applyFilters() {
        var songs = allSongs
        
        // Filter by genre
        if let genre = selectedGenre {
            songs = songs.filter { $0.genre == genre }
        }
        
        // Filter by difficulty
        if let difficulty = selectedDifficulty {
            songs = songs.filter { $0.difficulty == difficulty }
        }
        
        // Filter by favorites
        if showFavoritesOnly {
            songs = songs.filter { favorites.contains($0.id) }
        }
        
        filteredSongs = songs
    }
    
    // Group songs by category for horizontal scrolling rows
    func songsByGenre() -> [(genre: String, songs: [Song])] {
        let grouped = Dictionary(grouping: allSongs) { $0.genre }
        return grouped.map { (genre: $0.key, songs: $0.value) }
            .sorted { $0.genre < $1.genre }
    }
    
    func popularSongs() -> [Song] {
        return allSongs.sorted { $0.playCount > $1.playCount }.prefix(10).map { $0 }
    }
    
    func recentlyAdded() -> [Song] {
        return allSongs.sorted { $0.createdAt > $1.createdAt }.prefix(10).map { $0 }
    }
    
    func freeSongs() -> [Song] {
        return allSongs.filter { !$0.isPremium }
    }
}

