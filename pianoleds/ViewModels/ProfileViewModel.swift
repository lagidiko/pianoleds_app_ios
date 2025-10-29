import Foundation
import Combine

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var user: UserProfile?
    @Published var isAuthenticated = false
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    private let supabase = SupabaseService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // Observe Supabase auth state
        supabase.$isAuthenticated
            .assign(to: &$isAuthenticated)
        
        supabase.$currentUser
            .assign(to: &$user)
    }
    
    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await supabase.signIn(email: email, password: password)
        } catch {
            errorMessage = "Sign in failed: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func signUp(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await supabase.signUp(email: email, password: password)
        } catch {
            errorMessage = "Sign up failed: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func signOut() async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await supabase.signOut()
        } catch {
            errorMessage = "Sign out failed: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    var isPremium: Bool {
        user?.isPremium ?? false
    }
    
    var subscriptionStatus: String {
        guard let user = user else {
            return "Not signed in"
        }
        
        if user.isPremium {
            if let expiration = user.subscriptionExpiration {
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                return "Premium until \(formatter.string(from: expiration))"
            }
            return "Premium"
        } else {
            return "Free (25 songs)"
        }
    }
}

