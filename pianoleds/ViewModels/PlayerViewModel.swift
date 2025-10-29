import Foundation
import Combine

@MainActor
class PlayerViewModel: ObservableObject {
    @Published var currentSong: Song?
    @Published var notes: [MIDINote] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var settings = PlaybackSettings()
    
    private let midiParser = MIDIParser()
    private let supabase = SupabaseService.shared
    let player = MIDIPlayer()
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // Observe player state
        player.$isPlaying
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
        
        player.$currentTime
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
        
        player.$activeNotes
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    func loadSong(_ song: Song) async {
        // Check if user has access to this song
        if song.isPremium && !(supabase.currentUser?.isPremium ?? false) {
            errorMessage = "This song requires a Premium subscription"
            return
        }
        
        isLoading = true
        errorMessage = nil
        currentSong = song
        
        do {
            // Download MIDI file
            let midiData = try await supabase.downloadMIDIFile(url: song.midiFileUrl)
            
            // Parse MIDI into notes
            let parsedNotes = midiParser.parse(midiData: midiData)
            notes = parsedNotes
            
            // Load into player
            player.loadNotes(parsedNotes)
            
            // Increment play count
            await supabase.incrementPlayCount(songId: song.id)
            
        } catch {
            errorMessage = "Failed to load song: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func play() {
        player.play()
    }
    
    func pause() {
        player.pause()
    }
    
    func stop() {
        player.stop()
    }
    
    func seek(to time: Double) {
        player.seek(to: time)
    }
    
    func updateSpeed(_ speed: Double) {
        settings.speed = speed
        player.updateSettings(settings)
    }
    
    func toggleLeftHand() {
        settings.showLeftHand.toggle()
        player.updateSettings(settings)
    }
    
    func toggleRightHand() {
        settings.showRightHand.toggle()
        player.updateSettings(settings)
    }
    
    func toggleLoop() {
        settings.loopEnabled.toggle()
        player.updateSettings(settings)
    }
    
    func toggleLEDs() {
        settings.sendToLEDs.toggle()
        player.updateSettings(settings)
    }
    
    var isPlaying: Bool {
        player.isPlaying
    }
    
    var currentTime: Double {
        player.currentTime
    }
    
    var duration: Double {
        player.duration
    }
    
    var progress: Double {
        player.progress
    }
    
    var currentTimeFormatted: String {
        player.currentTimeFormatted
    }
    
    var durationFormatted: String {
        player.durationFormatted
    }
    
    var activeNotes: Set<MIDINote> {
        player.activeNotes
    }
}

