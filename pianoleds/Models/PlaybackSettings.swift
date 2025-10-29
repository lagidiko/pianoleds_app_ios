import Foundation

struct PlaybackSettings {
    var speed: Double = 1.0 // 0.5x to 2.0x
    var showLeftHand: Bool = true
    var showRightHand: Bool = true
    var loopEnabled: Bool = false
    var sendToLEDs: Bool = true
    
    var speedLabel: String {
        return String(format: "%.1fx", speed)
    }
}

