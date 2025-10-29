import SwiftUI

struct PlayerView: View {
    @StateObject private var viewModel = PlayerViewModel()
    @EnvironmentObject var libraryViewModel: LibraryViewModel
    let song: Song
    
    @Environment(\.dismiss) private var dismiss
    @State private var showSettings = false
    
    var body: some View {
        ZStack {
            // Dark background
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top bar with back button and song info
                topBar
                
                // Full piano keyboard
                PianoKeyboardView(
                    activeNotes: viewModel.activeNotes,
                    compact: false
                )
                .padding(.horizontal)
                .padding(.top, 20)
                
                Spacer()
                
                // Song info
                songInfo
                
                // Compact piano keyboard
                PianoKeyboardView(
                    activeNotes: viewModel.activeNotes,
                    compact: true
                )
                .padding(.horizontal)
                .padding(.vertical, 10)
                
                // Progress bar
                progressBar
                
                // Playback controls
                playbackControls
                
                // Additional controls
                additionalControls
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .task {
            await viewModel.loadSong(song)
        }
        .sheet(isPresented: $showSettings) {
            settingsSheet
        }
    }
    
    private var topBar: some View {
        HStack {
            Button(action: {
                viewModel.stop()
                dismiss()
            }) {
                Image(systemName: "chevron.down")
                    .font(.title2)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Button(action: {
                Task {
                    await libraryViewModel.toggleFavorite(song)
                }
            }) {
                Image(systemName: libraryViewModel.isFavorite(song) ? "heart.fill" : "heart")
                    .font(.title2)
                    .foregroundColor(libraryViewModel.isFavorite(song) ? .red : .white)
            }
        }
        .padding()
    }
    
    private var songInfo: some View {
        VStack(spacing: 8) {
            Text(song.title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(song.composer)
                .font(.subheadline)
                .foregroundColor(.gray)
            
            HStack(spacing: 12) {
                Label(song.genre, systemImage: "music.note")
                Label(song.difficulty, systemImage: "chart.bar")
                if song.isPremium {
                    Label("Premium", systemImage: "star.fill")
                        .foregroundColor(.yellow)
                }
            }
            .font(.caption)
            .foregroundColor(.gray)
        }
        .padding(.vertical, 20)
    }
    
    private var progressBar: some View {
        VStack(spacing: 8) {
            // Progress slider
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 4)
                    
                    // Progress
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: geometry.size.width * viewModel.progress, height: 4)
                }
                .cornerRadius(2)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let progress = value.location.x / geometry.size.width
                            let clampedProgress = max(0, min(1, progress))
                            viewModel.seek(to: clampedProgress * viewModel.duration)
                        }
                )
            }
            .frame(height: 20)
            
            // Time labels
            HStack {
                Text(viewModel.currentTimeFormatted)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Spacer()
                
                Text(viewModel.durationFormatted)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal)
    }
    
    private var playbackControls: some View {
        HStack(spacing: 40) {
            // Previous (restart)
            Button(action: {
                viewModel.seek(to: 0)
            }) {
                Image(systemName: "backward.end.fill")
                    .font(.title)
                    .foregroundColor(.white)
            }
            
            // Play/Pause
            Button(action: {
                if viewModel.isPlaying {
                    viewModel.pause()
                } else {
                    viewModel.play()
                }
            }) {
                Image(systemName: viewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.white)
            }
            
            // Stop
            Button(action: {
                viewModel.stop()
            }) {
                Image(systemName: "stop.fill")
                    .font(.title)
                    .foregroundColor(.white)
            }
        }
        .padding(.vertical, 20)
    }
    
    private var additionalControls: some View {
        HStack(spacing: 30) {
            // Speed control
            Button(action: {
                showSettings = true
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "speedometer")
                    Text(viewModel.settings.speedLabel)
                        .font(.caption)
                }
                .foregroundColor(.white)
            }
            
            // Loop
            Button(action: {
                viewModel.toggleLoop()
            }) {
                Image(systemName: viewModel.settings.loopEnabled ? "repeat.1" : "repeat")
                    .foregroundColor(viewModel.settings.loopEnabled ? .green : .white)
            }
            
            // Left hand
            Button(action: {
                viewModel.toggleLeftHand()
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "hand.point.left.fill")
                    Text("Left")
                        .font(.caption)
                }
                .foregroundColor(viewModel.settings.showLeftHand ? .red : .gray)
            }
            
            // Right hand
            Button(action: {
                viewModel.toggleRightHand()
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "hand.point.right.fill")
                    Text("Right")
                        .font(.caption)
                }
                .foregroundColor(viewModel.settings.showRightHand ? .blue : .gray)
            }
            
            // LED toggle
            Button(action: {
                viewModel.toggleLEDs()
            }) {
                VStack(spacing: 4) {
                    Image(systemName: viewModel.settings.sendToLEDs ? "lightbulb.fill" : "lightbulb")
                    Text("LEDs")
                        .font(.caption)
                }
                .foregroundColor(viewModel.settings.sendToLEDs ? .yellow : .gray)
            }
        }
        .font(.title3)
        .padding(.horizontal)
    }
    
    private var settingsSheet: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Speed slider
                VStack(alignment: .leading, spacing: 10) {
                    Text("Playback Speed: \(viewModel.settings.speedLabel)")
                        .font(.headline)
                    
                    Slider(value: Binding(
                        get: { viewModel.settings.speed },
                        set: { viewModel.updateSpeed($0) }
                    ), in: 0.5...2.0, step: 0.1)
                    
                    HStack {
                        Text("0.5x")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Spacer()
                        Text("2.0x")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showSettings = false
                    }
                }
            }
        }
    }
}

#Preview {
    PlayerView(song: Song.sample)
        .environmentObject(LibraryViewModel())
}

