import Foundation
import AVFoundation
import Combine

class MIDIPlayer: ObservableObject {
    @Published var isPlaying = false
    @Published var currentTime: Double = 0.0
    @Published var duration: Double = 0.0
    @Published var activeNotes: Set<MIDINote> = []
    
    private var notes: [MIDINote] = []
    private var settings: PlaybackSettings
    private var timer: Timer?
    private var startDate: Date?
    private var pausedTime: Double = 0.0
    
    private let bleManager = BLEManager.shared
    
    init(settings: PlaybackSettings = PlaybackSettings()) {
        self.settings = settings
    }
    
    func loadNotes(_ notes: [MIDINote]) {
        self.notes = notes
        self.duration = notes.map { $0.endTime }.max() ?? 0.0
        self.currentTime = 0.0
        self.pausedTime = 0.0
        self.activeNotes.removeAll()
    }
    
    func updateSettings(_ settings: PlaybackSettings) {
        self.settings = settings
    }
    
    func play() {
        guard !notes.isEmpty else { return }
        
        isPlaying = true
        startDate = Date().addingTimeInterval(-pausedTime / settings.speed)
        
        // Start timer for updating current time and triggering notes
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.update()
        }
    }
    
    func pause() {
        isPlaying = false
        pausedTime = currentTime
        timer?.invalidate()
        timer = nil
        
        // Turn off all active LEDs
        if settings.sendToLEDs {
            bleManager.turnOffAllLEDs()
        }
        activeNotes.removeAll()
    }
    
    func stop() {
        isPlaying = false
        currentTime = 0.0
        pausedTime = 0.0
        timer?.invalidate()
        timer = nil
        startDate = nil
        
        // Turn off all LEDs
        if settings.sendToLEDs {
            bleManager.turnOffAllLEDs()
        }
        activeNotes.removeAll()
    }
    
    func seek(to time: Double) {
        let wasPlaying = isPlaying
        
        if wasPlaying {
            pause()
        }
        
        currentTime = time
        pausedTime = time
        
        if wasPlaying {
            play()
        }
    }
    
    private func update() {
        guard let startDate = startDate else { return }
        
        // Calculate current time with speed adjustment
        currentTime = Date().timeIntervalSince(startDate) * settings.speed
        
        // Check if we've reached the end
        if currentTime >= duration {
            if settings.loopEnabled {
                seek(to: 0.0)
            } else {
                stop()
            }
            return
        }
        
        // Find notes that should be active now
        let newActiveNotes = notes.filter { note in
            note.startTime <= currentTime && note.endTime > currentTime
        }
        
        // Determine which notes to light up based on hand settings
        let filteredNotes = newActiveNotes.filter { note in
            switch note.hand {
            case .left:
                return settings.showLeftHand
            case .right:
                return settings.showRightHand
            case .both:
                return settings.showLeftHand || settings.showRightHand
            }
        }
        
        // Update LEDs for newly active notes
        if settings.sendToLEDs && bleManager.isConnected {
            // Turn off notes that are no longer active
            let deactivatedNotes = activeNotes.subtracting(Set(filteredNotes))
            for note in deactivatedNotes {
                bleManager.turnOffLED(ledIndex: note.pianoKeyIndex)
            }
            
            // Turn on newly active notes
            let newlyActivated = Set(filteredNotes).subtracting(activeNotes)
            for note in newlyActivated {
                bleManager.lightKey(keyIndex: note.pianoKeyIndex, hand: note.hand)
            }
        }
        
        activeNotes = Set(filteredNotes)
    }
    
    var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }
    
    var currentTimeFormatted: String {
        formatTime(currentTime)
    }
    
    var durationFormatted: String {
        formatTime(duration)
    }
    
    private func formatTime(_ time: Double) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

