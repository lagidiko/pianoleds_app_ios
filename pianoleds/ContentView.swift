import SwiftUI

struct ContentView: View {
    @StateObject private var libraryViewModel = LibraryViewModel()
    @StateObject private var profileViewModel = ProfileViewModel()
    
    var body: some View {
        TabView {
            LibraryView()
                .environmentObject(libraryViewModel)
                .tabItem {
                    Label("Library", systemImage: "music.note.list")
                }
            
            ProfileView()
                .environmentObject(profileViewModel)
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
        }
        .accentColor(.white)
    }
}

#Preview {
    ContentView()
}

