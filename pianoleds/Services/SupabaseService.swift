import Foundation
import Supabase

class SupabaseService: ObservableObject {
    static let shared = SupabaseService()
    
    private let client: SupabaseClient
    @Published var currentUser: UserProfile?
    @Published var isAuthenticated = false
    
    private init() {
        self.client = SupabaseClient(
            supabaseURL: URL(string: SupabaseConfig.url)!,
            supabaseKey: SupabaseConfig.anonKey
        )
        
        // Check for existing session
        Task {
            await checkSession()
        }
    }
    
    // MARK: - Authentication
    
    func checkSession() async {
        do {
            let session = try await client.auth.session
            await fetchUserProfile(userId: session.user.id)
            await MainActor.run {
                isAuthenticated = true
            }
        } catch {
            await MainActor.run {
                isAuthenticated = false
                currentUser = nil
            }
        }
    }
    
    func signUp(email: String, password: String) async throws {
        let response = try await client.auth.signUp(
            email: email,
            password: password
        )
        
        // Profile is auto-created by trigger
        await fetchUserProfile(userId: response.user.id)
        await MainActor.run {
            isAuthenticated = true
        }
    }
    
    func signIn(email: String, password: String) async throws {
        let response = try await client.auth.signIn(
            email: email,
            password: password
        )
        
        await fetchUserProfile(userId: response.user.id)
        await MainActor.run {
            isAuthenticated = true
        }
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
        await MainActor.run {
            isAuthenticated = false
            currentUser = nil
        }
    }
    
    private func fetchUserProfile(userId: UUID) async {
        do {
            let profile: UserProfile = try await client
                .from("profiles")
                .select()
                .eq("id", value: userId.uuidString)
                .single()
                .execute()
                .value
            
            await MainActor.run {
                currentUser = profile
            }
        } catch {
            print("Error fetching profile: \(error)")
        }
    }
    
    // MARK: - Songs
    
    func fetchAllSongs() async throws -> [Song] {
        let songs: [Song] = try await client
            .from("songs")
            .select()
            .order("play_count", ascending: false)
            .execute()
            .value
        
        return songs
    }
    
    func fetchFreeSongs() async throws -> [Song] {
        let songs: [Song] = try await client
            .from("songs")
            .select()
            .eq("is_premium", value: false)
            .order("play_count", ascending: false)
            .execute()
            .value
        
        return songs
    }
    
    func fetchSongsByGenre(_ genre: String) async throws -> [Song] {
        let songs: [Song] = try await client
            .from("songs")
            .select()
            .eq("genre", value: genre)
            .order("play_count", ascending: false)
            .execute()
            .value
        
        return songs
    }
    
    func fetchSongsByDifficulty(_ difficulty: String) async throws -> [Song] {
        let songs: [Song] = try await client
            .from("songs")
            .select()
            .eq("difficulty", value: difficulty)
            .order("play_count", ascending: false)
            .execute()
            .value
        
        return songs
    }
    
    func incrementPlayCount(songId: UUID) async {
        do {
            _ = try await client
                .rpc("increment_play_count", params: ["song_id": songId.uuidString])
                .execute()
        } catch {
            print("Error incrementing play count: \(error)")
        }
    }
    
    // MARK: - Favorites
    
    func fetchFavorites() async throws -> [Song] {
        guard let userId = currentUser?.id else {
            throw NSError(domain: "SupabaseService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        let songs: [Song] = try await client
            .rpc("get_user_favorites", params: ["user_id": userId.uuidString])
            .execute()
            .value
        
        return songs
    }
    
    func addFavorite(songId: UUID) async throws {
        guard let userId = currentUser?.id else {
            throw NSError(domain: "SupabaseService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        struct FavoriteInsert: Encodable {
            let userId: UUID
            let songId: UUID
            
            enum CodingKeys: String, CodingKey {
                case userId = "user_id"
                case songId = "song_id"
            }
        }
        
        let favorite = FavoriteInsert(userId: userId, songId: songId)
        
        _ = try await client
            .from("favorites")
            .insert(favorite)
            .execute()
    }
    
    func removeFavorite(songId: UUID) async throws {
        guard let userId = currentUser?.id else {
            throw NSError(domain: "SupabaseService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        _ = try await client
            .from("favorites")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq("song_id", value: songId.uuidString)
            .execute()
    }
    
    func isFavorite(songId: UUID) async -> Bool {
        guard let userId = currentUser?.id else {
            return false
        }
        
        do {
            struct FavoriteCount: Decodable {
                let count: Int
            }
            
            let result: FavoriteCount = try await client
                .from("favorites")
                .select("*", head: false, count: .exact)
                .eq("user_id", value: userId.uuidString)
                .eq("song_id", value: songId.uuidString)
                .single()
                .execute()
                .value
            
            return result.count > 0
        } catch {
            return false
        }
    }
    
    // MARK: - MIDI File Download
    
    func downloadMIDIFile(url: String) async throws -> Data {
        guard let fileURL = URL(string: url) else {
            throw NSError(domain: "SupabaseService", code: 400, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
        }
        
        let (data, _) = try await URLSession.shared.data(from: fileURL)
        return data
    }
}

