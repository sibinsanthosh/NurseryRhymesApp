//
//  RhymeDetailViewController.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 01/01/26.
//

import UIKit
import AVFoundation
import GoogleMobileAds

final class RhymeDetailViewController: UIViewController, AudioPlaybackManagerDelegate, FullScreenContentDelegate {

    private let items: [MediaItem]
    private var currentIndex: Int
    
    // Interstitial Ad
    private var interstitialAd: InterstitialAd?
    private var pendingAdCompletion: (() -> Void)?

    // MARK: UI
    private let closeButton = UIButton(type: .system)
    private let favButton = UIButton(type: .system)
    private let contentContainer = UIView()
    
    private let imageContainer = UIView()
    private let imageView = UIImageView()
    private let titleLabel = UILabel()

    // Controls
    private let controlsStack = UIStackView()
    private let prevButton = UIButton(type: .system)
    private let playPauseButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    
    // AdMob Banner
    private var bannerView: BannerView!

    // MARK: Init
    init(items: [MediaItem], startIndex: Int) {
        self.items = items
        self.currentIndex = startIndex
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupGestures()
        loadInterstitialAd()
        
        AudioPlaybackManager.shared.delegate = self
        AudioPlaybackManager.shared.startPlayback(items: items, startIndex: currentIndex)
        
        NotificationCenter.default.addObserver(self, selector: #selector(handlePremiumUpgrade), name: .PremiumStatusChanged, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        AudioPlaybackManager.shared.delegate = self
        currentIndex = AudioPlaybackManager.shared.currentIndex
        syncUI()
    }
    
    @objc private func handlePremiumUpgrade() {
        if PremiumManager.shared.isPremium {
            bannerView?.removeFromSuperview()
            bannerView = nil
            interstitialAd = nil
        }
    }

    // MARK: Ad Load
    private func loadInterstitialAd() {
        if PremiumManager.shared.isPremium { return }
        let request = Request()
        InterstitialAd.load(with: "ca-app-pub-2521590777237351/1135527466",
                               request: request) { [weak self] ad, error in
            if let error = error {
                print("Failed to load interstitial ad: \(error.localizedDescription)")
                return
            }
            self?.interstitialAd = ad
            self?.interstitialAd?.fullScreenContentDelegate = self
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isBeingDismissed || navigationController?.isBeingDismissed == true {
            AudioPlaybackManager.shared.stop()
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    // MARK: UI Setup
    private func setupUI() {
        view.backgroundColor = .white
        
        // 1. Background Gradient (Yellow/Peach to soft pinkish white)
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 1.0, green: 0.93, blue: 0.8, alpha: 1.0).cgColor,
            UIColor(red: 1.0, green: 0.85, blue: 0.8, alpha: 1.0).cgColor,
            UIColor(red: 1.0, green: 0.95, blue: 0.95, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 0.4, 1.0]
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)
        
        // 2. Main Image Card
        let imageName = addR(afterFirstLetter: items[currentIndex].thumbnail)
        
        imageContainer.translatesAutoresizingMaskIntoConstraints = false
        imageContainer.backgroundColor = .white
        imageContainer.layer.cornerRadius = 32
        imageContainer.layer.cornerCurve = .continuous
        imageContainer.layer.shadowColor = UIColor.black.cgColor
        imageContainer.layer.shadowOpacity = 0.2
        imageContainer.layer.shadowOffset = CGSize(width: 0, height: 10)
        imageContainer.layer.shadowRadius = 15
        
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 28
        imageView.layer.cornerCurve = .continuous
        imageView.image = UIImage(named: imageName)
        
        imageContainer.addSubview(imageView)
        view.addSubview(imageContainer)

        // 3. Floating Controls Pill
        let controlsContainer = UIView()
        controlsContainer.translatesAutoresizingMaskIntoConstraints = false
        controlsContainer.layer.cornerRadius = 40
        controlsContainer.layer.cornerCurve = .continuous
        controlsContainer.clipsToBounds = true
        
        let tealColor = UIColor(red: 0.35, green: 0.7, blue: 0.65, alpha: 1.0)
        controlsContainer.backgroundColor = tealColor
        
        let controlsShadowWrapper = UIView()
        controlsShadowWrapper.translatesAutoresizingMaskIntoConstraints = false
        controlsShadowWrapper.layer.shadowColor = UIColor.black.cgColor
        controlsShadowWrapper.layer.shadowOpacity = 0.25
        controlsShadowWrapper.layer.shadowOffset = CGSize(width: 0, height: 8)
        controlsShadowWrapper.layer.shadowRadius = 12
        view.addSubview(controlsShadowWrapper)
        
        controlsShadowWrapper.addSubview(controlsContainer)
        
        // Setup Buttons inside Pill
        let btnConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
        
        func styleCircularButton(_ btn: UIButton, icon: String) {
            btn.setImage(UIImage(systemName: icon, withConfiguration: btnConfig), for: .normal)
            btn.tintColor = UIColor.darkGray
            btn.backgroundColor = .white
            btn.layer.cornerRadius = 22
            btn.translatesAutoresizingMaskIntoConstraints = false
            btn.widthAnchor.constraint(equalToConstant: 44).isActive = true
            btn.heightAnchor.constraint(equalToConstant: 44).isActive = true
        }
        
        styleCircularButton(closeButton, icon: "xmark.circle.fill")
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        
        styleCircularButton(favButton, icon: "heart.fill")
        favButton.tintColor = .lightGray
        favButton.addTarget(self, action: #selector(favTapped), for: .touchUpInside)
        
        styleCircularButton(prevButton, icon: "backward.end.fill")
        prevButton.addTarget(self, action: #selector(prevTapped), for: .touchUpInside)
        
        styleCircularButton(nextButton, icon: "forward.end.fill")
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        
        let playConfig = UIImage.SymbolConfiguration(pointSize: 28, weight: .bold)
        playPauseButton.setImage(UIImage(systemName: "pause.fill", withConfiguration: playConfig), for: .normal)
        playPauseButton.tintColor = .white
        playPauseButton.backgroundColor = UIColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0)
        playPauseButton.layer.cornerRadius = 30
        playPauseButton.layer.borderWidth = 3
        playPauseButton.layer.borderColor = UIColor.white.cgColor
        playPauseButton.translatesAutoresizingMaskIntoConstraints = false
        playPauseButton.widthAnchor.constraint(equalToConstant: 60).isActive = true
        playPauseButton.heightAnchor.constraint(equalToConstant: 60).isActive = true
        playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)

        controlsStack.axis = .horizontal
        controlsStack.alignment = .center
        controlsStack.distribution = .equalSpacing
        controlsStack.spacing = 15
        controlsStack.translatesAutoresizingMaskIntoConstraints = false
        
        controlsStack.addArrangedSubview(closeButton)
        controlsStack.addArrangedSubview(favButton)
        controlsStack.addArrangedSubview(prevButton)
        controlsStack.addArrangedSubview(playPauseButton)
        controlsStack.addArrangedSubview(nextButton)
        
        controlsContainer.addSubview(controlsStack)

        // Google AdMob Banner
        if !PremiumManager.shared.isPremium {
            bannerView = BannerView(adSize: AdSizeBanner)
            bannerView.adUnitID = "ca-app-pub-2521590777237351/2873040846"
            bannerView.rootViewController = self
            bannerView.translatesAutoresizingMaskIntoConstraints = false
            bannerView.backgroundColor = UIColor.black.withAlphaComponent(0.0)
            view.addSubview(bannerView)
            bannerView.load(Request())
        }

        // Layout Constraints
        var constraints: [NSLayoutConstraint] = [
            controlsShadowWrapper.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            controlsShadowWrapper.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            controlsShadowWrapper.heightAnchor.constraint(equalToConstant: 80),
            
            controlsContainer.topAnchor.constraint(equalTo: controlsShadowWrapper.topAnchor),
            controlsContainer.bottomAnchor.constraint(equalTo: controlsShadowWrapper.bottomAnchor),
            controlsContainer.leadingAnchor.constraint(equalTo: controlsShadowWrapper.leadingAnchor),
            controlsContainer.trailingAnchor.constraint(equalTo: controlsShadowWrapper.trailingAnchor),
            
            controlsStack.centerYAnchor.constraint(equalTo: controlsContainer.centerYAnchor),
            controlsStack.leadingAnchor.constraint(equalTo: controlsContainer.leadingAnchor, constant: 16),
            controlsStack.trailingAnchor.constraint(equalTo: controlsContainer.trailingAnchor, constant: -16),
            
            imageContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            imageContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            imageContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            imageContainer.bottomAnchor.constraint(equalTo: controlsShadowWrapper.topAnchor, constant: -80),
            
            imageView.topAnchor.constraint(equalTo: imageContainer.topAnchor, constant: 6),
            imageView.leadingAnchor.constraint(equalTo: imageContainer.leadingAnchor, constant: 6),
            imageView.trailingAnchor.constraint(equalTo: imageContainer.trailingAnchor, constant: -6),
            imageView.bottomAnchor.constraint(equalTo: imageContainer.bottomAnchor, constant: -6)
        ]
        
        let wrapperBottomConstraint = bannerView != nil ? 
            controlsShadowWrapper.bottomAnchor.constraint(equalTo: bannerView.topAnchor, constant: -20) :
            controlsShadowWrapper.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        
        constraints.append(wrapperBottomConstraint)
            
        if let banner = bannerView {
            constraints.append(contentsOf: [
                banner.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
                banner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                banner.widthAnchor.constraint(equalToConstant: 320),
                banner.heightAnchor.constraint(equalToConstant: 50)
            ])
        }
        
        NSLayoutConstraint.activate(constraints)
    }

    func addR(afterFirstLetter name: String) -> String {
        guard let first = name.first else { return name }
        let rest = name.dropFirst()
        return "\(first)r\(rest)"
    }

    // MARK: Gestures
    private func setupGestures() {
        let left = UISwipeGestureRecognizer(target: self, action: #selector(nextTapped))
        left.direction = .left

        let right = UISwipeGestureRecognizer(target: self, action: #selector(prevTapped))
        right.direction = .right

        view.addGestureRecognizer(left)
        view.addGestureRecognizer(right)
    }

    // MARK: Sync UI
    private func syncUI() {
        guard currentIndex >= 0 && currentIndex < items.count else { return }
        let item = items[currentIndex]

        let imageName = addR(afterFirstLetter: item.thumbnail)
        imageView.image = UIImage(named: imageName) ?? UIImage(named: item.thumbnail)
        titleLabel.text = item.title
        
        UIView.animate(withDuration: 0.3) {
            self.imageContainer.backgroundColor = AppTheme.Colors.pastel(for: self.currentIndex)
        }

        updatePlayPauseButton(isPlaying: AudioPlaybackManager.shared.isPlaying)
        updateFavButton()
    }

    private func updatePlayPauseButton(isPlaying: Bool) {
        let playConfig = UIImage.SymbolConfiguration(pointSize: 28, weight: .bold)
        let iconName = isPlaying ? "pause.fill" : "play.fill"
        playPauseButton.setImage(UIImage(systemName: iconName, withConfiguration: playConfig), for: .normal)
    }

    // MARK: Actions
    @objc private func closeTapped() {
        AudioPlaybackManager.shared.stop()
        dismiss(animated: true)
    }

    @objc private func favTapped() {
        guard currentIndex >= 0 && currentIndex < items.count else { return }
        let item = items[currentIndex]
        FavoritesManager.shared.toggleFavorite(id: item.id)
        updateFavButton()

        UIView.animate(withDuration: 0.15, animations: {
            self.favButton.transform = CGAffineTransform(scaleX: 1.35, y: 1.35)
        }, completion: { _ in
            UIView.animate(withDuration: 0.15) {
                self.favButton.transform = .identity
            }
        })
    }

    private func updateFavButton() {
        guard currentIndex >= 0 && currentIndex < items.count else { return }
        let item = items[currentIndex]
        let isFav = FavoritesManager.shared.isFavorite(id: item.id)
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
        favButton.setImage(UIImage(systemName: "heart.fill", withConfiguration: config), for: .normal)
        favButton.tintColor = isFav ? UIColor(red: 1.0, green: 0.27, blue: 0.35, alpha: 1.0) : .lightGray
    }

    @objc private func nextTapped() {
        AudioPlaybackManager.shared.next()
    }

    @objc private func prevTapped() {
        AudioPlaybackManager.shared.previous()
    }

    @objc private func playPauseTapped() {
        AudioPlaybackManager.shared.togglePlayPause()
    }

    // MARK: Animation
    private func animateImage() {
        imageContainer.transform = CGAffineTransform(scaleX: 0.90, y: 0.90)
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: [], animations: {
            self.imageContainer.transform = .identity
        }, completion: nil)
    }

    // MARK: - AudioPlaybackManagerDelegate

    func audioPlaybackManager(_ manager: AudioPlaybackManager, didChangeTrack item: MediaItem, at index: Int) {
        self.currentIndex = index
        syncUI()
        animateImage()
    }

    func audioPlaybackManager(_ manager: AudioPlaybackManager, didChangePlaybackState isPlaying: Bool) {
        updatePlayPauseButton(isPlaying: isPlaying)
    }

    func audioPlaybackManagerDidRequestPaywall(_ manager: AudioPlaybackManager) {
        let paywall = PaywallViewController()
        paywall.modalPresentationStyle = .overFullScreen
        paywall.modalTransitionStyle = .crossDissolve
        present(paywall, animated: true)
    }

    func audioPlaybackManagerShouldPresentInterstitialAd(_ manager: AudioPlaybackManager, completion: @escaping () -> Void) {
        guard let ad = interstitialAd else {
            completion()
            return
        }
        self.pendingAdCompletion = completion
        ad.present(from: self)
    }
    
    // MARK: GADFullScreenContentDelegate
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        loadInterstitialAd()
        let completion = pendingAdCompletion
        pendingAdCompletion = nil
        completion?()
    }
}

extension NSLayoutConstraint {
    func withPriority(_ priority: UILayoutPriority) -> NSLayoutConstraint {
        self.priority = priority
        return self
    }
}
