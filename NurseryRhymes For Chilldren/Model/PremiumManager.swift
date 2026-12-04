import Foundation
import StoreKit
import Combine

extension Notification.Name {
    static let PremiumStatusChanged = Notification.Name("PremiumStatusChanged")
}

@MainActor
final class PremiumManager: ObservableObject {
    static let shared = PremiumManager()
    
    // The exact Product ID from App Store Connect
    private let productID = "com.nurseryrhymes.premium.monthly"
    
    // StoreKit 2 Product
    @Published private(set) var premiumProduct: Product?
    
    // Active subscription status
    @Published private(set) var isPremium: Bool = false {
        didSet {
            // Post notification for UIKit components
            NotificationCenter.default.post(name: .PremiumStatusChanged, object: nil)
        }
    }
    
    // Task to listen for background transactions
    private var updateListenerTask: Task<Void, Error>?

    private init() {
        // Start listening to transactions when the app launches
        updateListenerTask = listenForTransactions()
        
        Task {
            // Check immediately on launch if they have an active subscription
            await updatePremiumStatus()
            // Load the product details from the App Store
            await fetchProducts()
        }
    }
    
    deinit {
        updateListenerTask?.cancel()
    }
    
    // MARK: - Product Fetching
    
    func fetchProducts() async {
        do {
            let storeProducts = try await Product.products(for: [productID])
            premiumProduct = storeProducts.first
        } catch {
            print("Failed to fetch products from App Store: \(error)")
        }
    }
    
    // MARK: - Purchasing
    
    func purchasePremium() async throws -> Bool {
        guard let product = premiumProduct else {
            print("Product not loaded yet.")
            return false
        }
        
        // Initiate the purchase
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            // Check if the transaction is signed correctly by Apple
            let transaction = try checkVerified(verification)
            
            // Deliver content to the user
            await updatePremiumStatus()
            
            // Inform App Store we delivered the content
            await transaction.finish()
            return true
            
        case .userCancelled:
            print("User cancelled purchase.")
            return false
            
        case .pending:
            print("Purchase pending approval (e.g., Ask to Buy).")
            return false
            
        @unknown default:
            return false
        }
    }
    
    // MARK: - Restore Purchases
    
    func restorePurchases() async throws {
        // This prompts App Store to sync and re-evaluate entitlements
        try await AppStore.sync()
        await updatePremiumStatus()
    }
    
    // MARK: - Status Validation
    
    private func updatePremiumStatus() async {
        var hasActiveSubscription = false
        
        // Iterate through all currently active entitlements
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                
                // If it's our subscription and hasn't been revoked
                if transaction.productID == productID {
                    hasActiveSubscription = true
                }
            } catch {
                print("Transaction failed verification.")
            }
        }
        
        // Update the central source of truth
        self.isPremium = hasActiveSubscription
    }
    
    // MARK: - Transaction Listener
    
    private func listenForTransactions() -> Task<Void, Error> {
        return Task {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    
                    // Something changed in the background! (Renewal, Cancellation, etc)
                    await self.updatePremiumStatus()
                    
                    // Finish the transaction so it doesn't stay in the queue
                    await transaction.finish()
                } catch {
                    print("Transaction failed verification.")
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            // Signature mismatch, possible jailbreak/piracy attempt
            throw error
        case .verified(let safeData):
            // Valid transaction signed by Apple
            return safeData
        }
    }
}
