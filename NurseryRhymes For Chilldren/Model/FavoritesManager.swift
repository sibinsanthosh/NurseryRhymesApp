//
//  FavoritesManager.swift
//  NurseryRhymes For Chilldren
//
//  Singleton that persists favorited rhyme IDs via UserDefaults.
//

import UIKit

final class FavoritesManager {

    static let shared = FavoritesManager()
    private init() {}

    private let key = "favoriteRhymeIDs"

    /// Returns the set of favorited MediaItem IDs.
    var favoriteIDs: Set<Int> {
        get {
            let array = UserDefaults.standard.array(forKey: key) as? [Int] ?? []
            return Set(array)
        }
        set {
            UserDefaults.standard.set(Array(newValue), forKey: key)
        }
    }

    func isFavorite(id: Int) -> Bool {
        favoriteIDs.contains(id)
    }

    @discardableResult
    func toggleFavorite(id: Int) -> Bool {
        var ids = favoriteIDs
        if ids.contains(id) {
            ids.remove(id)
            favoriteIDs = ids
            return false // removed
        } else {
            ids.insert(id)
            favoriteIDs = ids
            return true // added
        }
    }
}

// MARK: - Rate Us Manager

final class RateManager {
    static let shared = RateManager()
    
    private let hasRatedKey = "RateManager_hasRated"
    private let lastLaterClickDateKey = "RateManager_lastLaterClickDate"
    private let appID = "6757390639"
    
    // Set to 20 days as requested. You can change this to 0 or 1 for testing.
    private let daysInterval = 20
    
    var hasCheckedThisSession = false
    
    private init() {}
    
    func shouldShowRatingPrompt() -> Bool {
        // If the user has already rated, do not ask again.
        if UserDefaults.standard.bool(forKey: hasRatedKey) {
            return false
        }
        
        // If they clicked "Later", check if the day interval has passed.
        if let lastLaterDate = UserDefaults.standard.object(forKey: lastLaterClickDateKey) as? Date {
            let daysPassed = Calendar.current.dateComponents([.day], from: lastLaterDate, to: Date()).day ?? 0
            if daysPassed < daysInterval {
                return false
            }
        }
        
        return true
    }
    
    func markAsRated() {
        UserDefaults.standard.set(true, forKey: hasRatedKey)
    }
    
    func markAsLater() {
        UserDefaults.standard.set(Date(), forKey: lastLaterClickDateKey)
    }
    
    func redirectToAppStore() {
        markAsRated()
        let urlString = "itms-apps://itunes.apple.com/app/id\(appID)?action=write-review"
        if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        } else {
            let fallbackUrlString = "https://apps.apple.com/app/id\(appID)?action=write-review"
            if let url = URL(string: fallbackUrlString) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }
    
    func checkAndPromptIfAppropriate(from viewController: UIViewController) {
        guard !hasCheckedThisSession else { return }
        hasCheckedThisSession = true
        
        if shouldShowRatingPrompt() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                if viewController.isViewLoaded && viewController.view.window != nil {
                    self.showRatingPrompt(from: viewController)
                }
            }
        }
    }
    
    func showRatingPrompt(from viewController: UIViewController) {
        let alert = UIAlertController(
            title: "Enjoying the App?",
            message: "If you love listening to Nursery Rhymes, please take a moment to rate us on the App Store. It really helps us support the app!",
            preferredStyle: .alert
        )
        
        let rateAction = UIAlertAction(title: "Rate Now", style: .default) { _ in
            self.redirectToAppStore()
        }
        
        let laterAction = UIAlertAction(title: "Later", style: .cancel) { _ in
            self.markAsLater()
        }
        
        alert.addAction(rateAction)
        alert.addAction(laterAction)
        
        viewController.present(alert, animated: true)
    }
}
