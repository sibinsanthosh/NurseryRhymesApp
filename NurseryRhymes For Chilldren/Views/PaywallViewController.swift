import UIKit
import StoreKit

final class PaywallViewController: UIViewController {

    private let containerView = UIView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let featureListStack = UIStackView()
    private let subscribeButton = UIButton(type: .system)
    private let restoreButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)
    private let subscriptionInfoLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchPrice()
    }
    
    private func fetchPrice() {
        Task {
            // First try to check if it's already there
            if let product = PremiumManager.shared.premiumProduct {
                subscribeButton.setTitle("Subscribe - \(product.displayPrice) / month", for: .normal)
                updateInfoLabel(with: product)
            } else {
                // Otherwise tell manager to fetch it real quick
                await PremiumManager.shared.fetchProducts()
                if let product = PremiumManager.shared.premiumProduct {
                    subscribeButton.setTitle("Subscribe - \(product.displayPrice) / month", for: .normal)
                    updateInfoLabel(with: product)
                } else {
                    subscribeButton.setTitle("Subscribe Now", for: .normal)
                }
            }
        }
    }
    
    private func updateInfoLabel(with product: Product) {
        // App Review Guideline 3.1.2 requires Explicit Title, Length, and Price
        let title = product.displayName.isEmpty ? "Premium Monthly" : product.displayName
        subscriptionInfoLabel.text = "\(title)\nAuto-renewing subscription for \(product.displayPrice) per month."
    }

    private func setupUI() {
        view.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 32
        containerView.layer.cornerCurve = .continuous
        containerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerView)

        // Close Button
        let closeConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .bold)
        closeButton.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: closeConfig), for: .normal)
        closeButton.tintColor = .lightGray
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        containerView.addSubview(closeButton)

        // Title
        titleLabel.text = "Unlock Premium"
        titleLabel.font = AppTheme.Fonts.rounded(ofSize: 28, weight: .black)
        titleLabel.textColor = AppTheme.Colors.primaryText
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(titleLabel)

        // Subtitle
        subtitleLabel.text = "Get access to all amazing rhymes and enjoy an ad-free experience."
        subtitleLabel.font = AppTheme.Fonts.rounded(ofSize: 16, weight: .medium)
        subtitleLabel.textColor = .darkGray
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(subtitleLabel)

        // Feature List
        featureListStack.axis = .vertical
        featureListStack.spacing = 16
        featureListStack.alignment = .leading
        featureListStack.translatesAutoresizingMaskIntoConstraints = false
        
        addFeatureRow(icon: "music.note.list", text: "Unlimited access to all Audio Rhymes")
        addFeatureRow(icon: "eye.slash.fill", text: "Completely Ad-Free forever")
        addFeatureRow(icon: "star.fill", text: "Support future updates & games")
        
        containerView.addSubview(featureListStack)

        // Subscribe Button
        subscribeButton.setTitle("Subscribe Now", for: .normal)
        subscribeButton.titleLabel?.font = AppTheme.Fonts.rounded(ofSize: 20, weight: .bold)
        subscribeButton.backgroundColor = AppTheme.Colors.accent
        subscribeButton.setTitleColor(.white, for: .normal)
        subscribeButton.layer.cornerRadius = 28
        subscribeButton.layer.shadowColor = AppTheme.Colors.accent.cgColor
        subscribeButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        subscribeButton.layer.shadowOpacity = 0.4
        subscribeButton.layer.shadowRadius = 8
        subscribeButton.translatesAutoresizingMaskIntoConstraints = false
        subscribeButton.addTarget(self, action: #selector(subscribeTapped), for: .touchUpInside)
        containerView.addSubview(subscribeButton)

        // Restore Button
        restoreButton.setTitle("Restore Purchases", for: .normal)
        restoreButton.titleLabel?.font = AppTheme.Fonts.rounded(ofSize: 15, weight: .semibold)
        restoreButton.setTitleColor(.gray, for: .normal)
        restoreButton.translatesAutoresizingMaskIntoConstraints = false
        restoreButton.addTarget(self, action: #selector(restoreTapped), for: .touchUpInside)
        containerView.addSubview(restoreButton)
        
        // Subscription Info Label (App Review Requirement)
        subscriptionInfoLabel.font = UIFont.systemFont(ofSize: 11)
        subscriptionInfoLabel.textColor = .lightGray
        subscriptionInfoLabel.textAlignment = .center
        subscriptionInfoLabel.numberOfLines = 0
        subscriptionInfoLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(subscriptionInfoLabel)
        
        // Legal Links Stack
        let legalStack = UIStackView()
        legalStack.axis = .horizontal
        legalStack.spacing = 16
        legalStack.alignment = .center
        legalStack.translatesAutoresizingMaskIntoConstraints = false
        
        let termsButton = UIButton(type: .system)
        termsButton.setTitle("Terms of Use", for: .normal)
        termsButton.titleLabel?.font = UIFont.systemFont(ofSize: 12)
        termsButton.setTitleColor(.lightGray, for: .normal)
        termsButton.addTarget(self, action: #selector(termsTapped), for: .touchUpInside)
        
        let privacyButton = UIButton(type: .system)
        privacyButton.setTitle("Privacy Policy", for: .normal)
        privacyButton.titleLabel?.font = UIFont.systemFont(ofSize: 12)
        privacyButton.setTitleColor(.lightGray, for: .normal)
        privacyButton.addTarget(self, action: #selector(privacyTapped), for: .touchUpInside)
        
        legalStack.addArrangedSubview(termsButton)
        legalStack.addArrangedSubview(privacyButton)
        containerView.addSubview(legalStack)

        NSLayoutConstraint.activate([
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            containerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 450),

            closeButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),

            titleLabel.topAnchor.constraint(equalTo: closeButton.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            subtitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),

            featureListStack.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 32),
            featureListStack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 24),
            featureListStack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -24),

            subscribeButton.topAnchor.constraint(equalTo: featureListStack.bottomAnchor, constant: 40),
            subscribeButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 30),
            subscribeButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -30),
            subscribeButton.heightAnchor.constraint(equalToConstant: 56),

            restoreButton.topAnchor.constraint(equalTo: subscribeButton.bottomAnchor, constant: 16),
            restoreButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            
            subscriptionInfoLabel.topAnchor.constraint(equalTo: restoreButton.bottomAnchor, constant: 20),
            subscriptionInfoLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            subscriptionInfoLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            legalStack.topAnchor.constraint(equalTo: subscriptionInfoLabel.bottomAnchor, constant: 10),
            legalStack.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            legalStack.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -20)
        ])
    }

    private func addFeatureRow(icon: String, text: String) {
        let rowStack = UIStackView()
        rowStack.axis = .horizontal
        rowStack.spacing = 16
        rowStack.alignment = .center

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = AppTheme.Colors.accent
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.widthAnchor.constraint(equalToConstant: 30).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 30).isActive = true

        let label = UILabel()
        label.text = text
        label.font = AppTheme.Fonts.rounded(ofSize: 16, weight: .semibold)
        label.textColor = .darkGray
        label.numberOfLines = 2

        rowStack.addArrangedSubview(iconView)
        rowStack.addArrangedSubview(label)

        featureListStack.addArrangedSubview(rowStack)
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    @objc private func subscribeTapped() {
        // First check if the product was actually loaded from Apple
        guard PremiumManager.shared.premiumProduct != nil else {
            self.showError("Product not found. Apple's servers didn't return the subscription. If you just added bank details, you must wait until your Paid Apps Agreement is 'Active' in App Store Connect.")
            return
        }
        
        // Show loading state here if needed
        subscribeButton.setTitle("Processing...", for: .normal)
        subscribeButton.isUserInteractionEnabled = false

        Task {
            do {
                let success = try await PremiumManager.shared.purchasePremium()
                if success {
                    self.dismiss(animated: true)
                } else {
                    self.resetSubscribeButton()
                }
            } catch {
                self.showError("Purchase failed. Please ensure you are logged into an Apple ID.")
                self.resetSubscribeButton()
            }
        }
    }

    @objc private func restoreTapped() {
        restoreButton.setTitle("Restoring...", for: .normal)
        restoreButton.isUserInteractionEnabled = false

        Task {
            do {
                try await PremiumManager.shared.restorePurchases()
                if PremiumManager.shared.isPremium {
                    self.dismiss(animated: true)
                } else {
                    self.showError("No active subscription found for your Apple ID.")
                    self.resetRestoreButton()
                }
            } catch {
                self.showError("Failed to restore purchases. Please check your connection.")
                self.resetRestoreButton()
            }
        }
    }
    
    @objc private func termsTapped() {
        if let url = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/") {
            UIApplication.shared.open(url)
        }
    }
    
    @objc private func privacyTapped() {
        if let url = URL(string: "https://docs.google.com/document/d/e/2PACX-1vQTYKkveZpg2sKY7ORxWUBCj2REgbpAY6wH8gHOp-zMJv2uw8qo-kNkWuwq-vIYr8RndXK1J47nzT-B/pub") { // Replace with actual privacy policy URL
            UIApplication.shared.open(url)
        }
    }
    
    private func resetSubscribeButton() {
        fetchPrice()
        subscribeButton.isUserInteractionEnabled = true
    }

    private func resetRestoreButton() {
        restoreButton.setTitle("Restore Purchases", for: .normal)
        restoreButton.isUserInteractionEnabled = true
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Notice", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
