import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showLogin = false
    @State private var showBLESettings = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                if viewModel.isAuthenticated {
                    authenticatedView
                } else {
                    unauthenticatedView
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showLogin) {
            LoginView()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showBLESettings) {
            BLESettingsView()
        }
    }
    
    private var authenticatedView: some View {
        ScrollView {
            VStack(spacing: 30) {
                // User info
                VStack(spacing: 12) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.white)
                    
                    if let user = viewModel.user {
                        Text(user.email)
                            .font(.title3)
                            .foregroundColor(.white)
                        
                        // Subscription status
                        HStack(spacing: 8) {
                            Image(systemName: viewModel.isPremium ? "star.fill" : "star")
                                .foregroundColor(viewModel.isPremium ? .yellow : .gray)
                            
                            Text(viewModel.subscriptionStatus)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(20)
                    }
                }
                .padding(.top, 20)
                
                // Subscription section
                if !viewModel.isPremium {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Upgrade to Premium")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        VStack(spacing: 12) {
                            SubscriptionOption(
                                title: "Monthly",
                                price: "€4.99/month",
                                features: ["Unlimited songs", "No ads", "Offline mode"],
                                action: {
                                    // TODO: Implement IAP
                                }
                            )
                            
                            SubscriptionOption(
                                title: "Annual",
                                price: "€49.99/year",
                                features: ["Save 17%", "Unlimited songs", "No ads", "Offline mode"],
                                highlighted: true,
                                action: {
                                    // TODO: Implement IAP
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
                
                // Settings sections
                VStack(spacing: 0) {
                    SettingsRow(
                        icon: "antenna.radiowaves.left.and.right",
                        title: "Bluetooth LED Strip",
                        action: {
                            showBLESettings = true
                        }
                    )
                    
                    Divider()
                        .background(Color.gray.opacity(0.3))
                    
                    SettingsRow(
                        icon: "bell",
                        title: "Notifications",
                        action: {}
                    )
                    
                    Divider()
                        .background(Color.gray.opacity(0.3))
                    
                    SettingsRow(
                        icon: "questionmark.circle",
                        title: "Help & Support",
                        action: {}
                    )
                    
                    Divider()
                        .background(Color.gray.opacity(0.3))
                    
                    SettingsRow(
                        icon: "doc.text",
                        title: "Terms & Privacy",
                        action: {}
                    )
                }
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal, 16)
                
                // Sign out button
                Button(action: {
                    Task {
                        await viewModel.signOut()
                    }
                }) {
                    Text("Sign Out")
                        .fontWeight(.semibold)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(25)
                }
                .padding(.horizontal, 16)
                
                Spacer()
            }
        }
    }
    
    private var unauthenticatedView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "person.circle")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            VStack(spacing: 12) {
                Text("Sign In to PianoLEDs")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Access your favorites, track progress, and sync across devices")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button(action: {
                showLogin = true
            }) {
                Text("Sign In")
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.white)
                    .cornerRadius(25)
            }
            .padding(.horizontal, 40)
            
            // Free access note
            VStack(spacing: 8) {
                Text("25 Free Songs Available")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text("No sign-in required to start learning")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.top, 20)
            
            // BLE Settings (available without login)
            Button(action: {
                showBLESettings = true
            }) {
                HStack {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                    Text("Connect LED Strip")
                }
                .foregroundColor(.blue)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
            }
            .padding(.top, 20)
            
            Spacer()
        }
    }
}

struct SubscriptionOption: View {
    let title: String
    let price: String
    let features: [String]
    var highlighted: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text(price)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    if highlighted {
                        Text("Best Value")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.yellow)
                            .cornerRadius(8)
                    }
                }
                
                ForEach(features, id: \.self) { feature in
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                        
                        Text(feature)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(highlighted ? Color.white.opacity(0.1) : Color.gray.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(highlighted ? Color.yellow : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 30)
                
                Text(title)
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding()
        }
    }
}

#Preview {
    ProfileView()
}

