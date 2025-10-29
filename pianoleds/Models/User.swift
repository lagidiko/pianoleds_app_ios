import Foundation

struct UserProfile: Codable {
    let id: UUID
    let email: String
    let subscriptionTier: String // "free", "premium"
    let subscriptionExpiration: Date?
    let createdAt: Date
    
    var isPremium: Bool {
        guard subscriptionTier == "premium",
              let expiration = subscriptionExpiration else {
            return false
        }
        return expiration > Date()
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case subscriptionTier = "subscription_tier"
        case subscriptionExpiration = "subscription_expiration"
        case createdAt = "created_at"
    }
}

