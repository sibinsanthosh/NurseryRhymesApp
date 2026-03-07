//
//  RhymeDetailViewController.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 01/01/26.
//

import UIKit
import AVFoundation
import GoogleMobileAds

final class RhymeDetailViewController: UIViewController, AVAudioPlayerDelegate {

    private let items: [MediaItem]
    private var currentIndex: Int
    private var audioPlayer: AVAudioPlayer?

    // MARK: UI
    private let closeButton = UIButton(type: .system)
    private let contentContainer = UIView() // New container for iPad center layout
    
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

    private var isPlaying = true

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
        loadCurrentItem()

    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        audioPlayer?.stop()
    }

    // MARK: UI Setup
    private func setupUI() {
        view.backgroundColor = .black // Dark background for immersive feel
        
        // Background Image (Blurred)
        let backgroundImageView = UIImageView()
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        
        let imageName = addR(afterFirstLetter: items[currentIndex].thumbnail)
        backgroundImageView.image = UIImage(named: imageName)
        
        // Add blur effect to background
        let blurEffect = UIBlurEffect(style: .dark)
        let blurView = UIVisualEffectView(effect: blurEffect)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(backgroundImageView)
        view.addSubview(blurView)
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            blurView.topAnchor.constraint(equalTo: view.topAnchor),
            blurView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            blurView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        
        // Main Image (Aspect Fill)
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(named: imageName)
        view.addSubview(imageView)

        // Close Button
        closeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        closeButton.tintColor = .white
        closeButton.layer.shadowColor = UIColor.black.cgColor
        closeButton.layer.shadowOpacity = 0.5
        closeButton.layer.shadowRadius = 4
        closeButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.imageView?.contentMode = .scaleAspectFit
        closeButton.contentHorizontalAlignment = .fill
        closeButton.contentVerticalAlignment = .fill
        
        view.addSubview(closeButton)

        // Controls
        let configNormal = UIImage.SymbolConfiguration(pointSize: 24, weight: .semibold)
        let configLarge = UIImage.SymbolConfiguration(pointSize: 50, weight: .bold)

        prevButton.setImage(UIImage(systemName: "backward.fill", withConfiguration: configNormal), for: .normal)
        playPauseButton.setImage(UIImage(systemName: "pause.circle.fill", withConfiguration: configLarge), for: .normal)
        nextButton.setImage(UIImage(systemName: "forward.fill", withConfiguration: configNormal), for: .normal)

        prevButton.tintColor = .white
        playPauseButton.tintColor = .white
        nextButton.tintColor = .white
        
        // Add shadows to buttons for visibility
        [prevButton, playPauseButton, nextButton].forEach {
            $0.layer.shadowColor = UIColor.black.cgColor
            $0.layer.shadowOpacity = 0.5
            $0.layer.shadowRadius = 4
            $0.layer.shadowOffset = CGSize(width: 0, height: 2)
        }

        prevButton.addTarget(self, action: #selector(prevTapped), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)

        controlsStack.axis = .horizontal
        controlsStack.alignment = .center
        controlsStack.distribution = .equalSpacing
        controlsStack.spacing = 40
        controlsStack.translatesAutoresizingMaskIntoConstraints = false
        
        controlsStack.addArrangedSubview(prevButton)
        controlsStack.addArrangedSubview(playPauseButton)
        controlsStack.addArrangedSubview(nextButton)
        
        view.addSubview(controlsStack)
        
        // Google AdMob Banner
        bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.adUnitID = "ca-app-pub-2521590777237351/2873040846"
        bannerView.rootViewController = self
        bannerView.translatesAutoresizingMaskIntoConstraints = false
        bannerView.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        bannerView.layer.cornerRadius = 8
        bannerView.clipsToBounds = true
        view.addSubview(bannerView)
        
        // Load ad
        bannerView.load(Request())

        NSLayoutConstraint.activate([
            // Main Image (Aspect Fill, centered)
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            imageView.widthAnchor.constraint(equalTo: view.widthAnchor),
            imageView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.7),
            
            // Close Button
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            closeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            closeButton.widthAnchor.constraint(equalToConstant: 44),
            closeButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Controls above the banner
            controlsStack.bottomAnchor.constraint(equalTo: bannerView.topAnchor, constant: -16),
            controlsStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            controlsStack.widthAnchor.constraint(equalToConstant: 260),
            
            // Banner Ad at bottom
            bannerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerView.widthAnchor.constraint(equalToConstant: 320),
            bannerView.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    
    // Extensions
    
    // Helper to prioritize constraint
    private func constraintWithPriority(_ constraint: NSLayoutConstraint, _ priority: UILayoutPriority) -> NSLayoutConstraint {
        constraint.priority = priority
        return constraint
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

    // MARK: Load Content
    private func loadCurrentItem() {
        let item = items[currentIndex]

        let imageName = addR(afterFirstLetter: item.thumbnail)
        imageView.image = UIImage(named: imageName)
        titleLabel.text = item.title
        
        // Update background color based on index for fun effect
        UIView.animate(withDuration: 0.3) {
            self.imageContainer.backgroundColor = AppTheme.Colors.pastel(for: self.currentIndex)
            // Optional: Change view background too slightly?
            // self.view.backgroundColor = AppTheme.Colors.pastel(for: self.currentIndex).withAlphaComponent(0.3)
        }

        audioPlayer?.stop()
        guard let url = Bundle.main.url(forResource: item.fileName, withExtension: nil) else { return }
        audioPlayer = try? AVAudioPlayer(contentsOf: url)
        audioPlayer?.delegate = self
        audioPlayer?.play()
        
        let configLarge = UIImage.SymbolConfiguration(pointSize: 44, weight: .bold)
        playPauseButton.setImage(UIImage(systemName: "pause.circle.fill", withConfiguration: configLarge), for: .normal)
        animateImage()
    }

    // MARK: Actions
    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    @objc private func nextTapped() {
        guard currentIndex < items.count - 1 else { return }
        currentIndex += 1
        loadCurrentItem()
    }

    @objc private func prevTapped() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
        loadCurrentItem()
    }

    @objc private func playPauseTapped() {
        guard let player = audioPlayer else { return }
        
        let configLarge = UIImage.SymbolConfiguration(pointSize: 44, weight: .bold)

        if player.isPlaying {
            player.pause()
            playPauseButton.setImage(UIImage(systemName: "play.circle.fill", withConfiguration: configLarge), for: .normal)
        } else {
            player.play()
            playPauseButton.setImage(UIImage(systemName: "pause.circle.fill", withConfiguration: configLarge), for: .normal)
        }
    }

    // MARK: Animation
    private func animateImage() {
        imageContainer.transform = CGAffineTransform(scaleX: 0.90, y: 0.90)
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: [], animations: {
            self.imageContainer.transform = .identity
        }, completion: nil)
    }

    // MARK: AVAudioPlayerDelegate
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if flag {
            // Auto-play the next rhyme if available
            if currentIndex < items.count - 1 {
                nextTapped()
            }
        }
    }
}

extension NSLayoutConstraint {
    func withPriority(_ priority: UILayoutPriority) -> NSLayoutConstraint {
        self.priority = priority
        return self
    }
}
