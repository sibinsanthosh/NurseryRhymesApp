//
//  ViewController.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 30/12/25.
//

import UIKit
import AVFoundation
import GoogleMobileAds

// MARK: - Models

enum MediaMode {
    case audio
    case video
    case game
}

struct VideoItem {
    let id: Int
    let title: String
    let fileName: String
}

// MARK: - ViewController

final class NurseryHomeViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private var favoritesCollectionView: UICollectionView!
    private var bannerView: BannerView!
    private var favoritesPlaceholderLabel: UILabel!
    private var gamesCardView: UIView!

    // Filtered list of audio items that are favorited
    private var favoriteAudioItems: [MediaItem] {
        let ids = FavoritesManager.shared.favoriteIDs
        return audioItems.filter { ids.contains($0.id) }
    }

    // MARK: - Audio Items

    private let audioItems: [MediaItem] = songMediaList.map {
        MediaItem(
            id: $0.id,
            title: $0.title,
            thumbnail: $0.thumbnail,
            fileName: $0.fileName, type: .audio
        )
    }

    // MARK: - Video Items

    private let videoItems: [VideoItem] = [
        VideoItem(id: 0, title: "Buckle My Shoe", fileName: "video_bucklemyshoe.mp4"),
        VideoItem(id: 1, title: "Ding Dong Bell", fileName: "video_dingdong.mp4"),
        VideoItem(id: 2, title: "Eeny Meeny Miny Moe", fileName: "video_eenymeenyminy.mp4"),
        VideoItem(id: 3, title: "Hot Cross Buns", fileName: "video_hotcrossbuns.mp4"),
        VideoItem(id: 4, title: "Humpty Dumpty", fileName: "video_humptydumpty.mp4"),
        VideoItem(id: 5, title: "Johny Johny", fileName: "video_johnyjohny.mp4"),
        VideoItem(id: 6, title: "Little Teapot", fileName: "video_littleteapot.mp4"),
        VideoItem(id: 7, title: "Rain Rain Go Away", fileName: "video_rainrain.mp4"),
        VideoItem(id: 8, title: "Twinkle Twinkle", fileName: "video_twinkletwinkle.mp4")
    ]

    private let gameItems: [GameItem] = [
        GameItem(id: 0, title: "Balloon Pop", thumbnail: "game_balloon_pop", type: "BalloonPop"),
        GameItem(id: 1, title: "Color Tap", thumbnail: "game_color_tap", type: "ColorTap"),
        GameItem(id: 2, title: "Memory Match", thumbnail: "game_memory_expert", type: "MemoryGame"),
        GameItem(id: 3, title: "Shape Match", thumbnail: "game_shape_match", type: "ShapeMatch")
    ]

    // MARK: - UI

    private let headerContainer = UIView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let settingsButton = UIButton(type: .system)
    private var floatingLabels: [UILabel] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 1.0, green: 0.97, blue: 0.88, alpha: 1.0)
        
        setupScrollView()
        setupHeader()
        setupFloatingEmojis()
        setupCards()
        setupFavorites()
        setupBannerAd()
        
        NotificationCenter.default.addObserver(self, selector: #selector(handlePremiumUpgrade), name: .PremiumStatusChanged, object: nil)
    }
    
    @objc private func handlePremiumUpgrade() {
        favoritesCollectionView?.reloadData()
        if PremiumManager.shared.isPremium, let banner = bannerView {
            banner.removeFromSuperview()
            bannerView = nil
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        favoritesCollectionView?.reloadData()
        updateFavoritesPlaceholder()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        RateManager.shared.checkAndPromptIfAppropriate(from: self)
        startFloatingAnimations()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let gradientLayer = headerContainer.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = headerContainer.bounds
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    // MARK: - ScrollView
    
    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }

    // MARK: - Header

    private func setupHeader() {
        headerContainer.translatesAutoresizingMaskIntoConstraints = false
        
        // Vibrant rainbow-ish gradient: purple → pink → orange
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.56, green: 0.27, blue: 0.95, alpha: 1.0).cgColor, // deep purple
            UIColor(red: 0.98, green: 0.36, blue: 0.60, alpha: 1.0).cgColor, // hot pink
            UIColor(red: 1.00, green: 0.60, blue: 0.20, alpha: 1.0).cgColor  // sunny orange
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 44
        gradientLayer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        
        headerContainer.layer.insertSublayer(gradientLayer, at: 0)
        headerContainer.layer.shadowColor = UIColor(red: 0.98, green: 0.36, blue: 0.60, alpha: 1.0).cgColor
        headerContainer.layer.shadowOffset = CGSize(width: 0, height: 10)
        headerContainer.layer.shadowRadius = 20
        headerContainer.layer.shadowOpacity = 0.35

        // Mascot emoji label
        let mascotLabel = UILabel()
        mascotLabel.translatesAutoresizingMaskIntoConstraints = false
        mascotLabel.text = "🎵"
        mascotLabel.font = .systemFont(ofSize: 52)
        mascotLabel.textAlignment = .center
        
        // Bounce the mascot
        let bounce = CAKeyframeAnimation(keyPath: "transform.scale")
        bounce.values = [1.0, 1.15, 0.95, 1.08, 1.0]
        bounce.keyTimes = [0, 0.25, 0.5, 0.75, 1.0]
        bounce.duration = 1.8
        bounce.repeatCount = .infinity
        bounce.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        mascotLabel.layer.add(bounce, forKey: "bounce")

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Rhymes & Play! 🌟"
        titleLabel.font = AppTheme.Fonts.rounded(ofSize: 30, weight: .heavy)
        titleLabel.textColor = .white
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.layer.shadowColor = UIColor(red: 0.3, green: 0.0, blue: 0.5, alpha: 1.0).cgColor
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        titleLabel.layer.shadowRadius = 4
        titleLabel.layer.shadowOpacity = 0.4

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Sing • Watch • Play 🎉"
        subtitleLabel.font = AppTheme.Fonts.rounded(ofSize: 15, weight: .semibold)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.90)
        subtitleLabel.layer.shadowColor = UIColor.black.cgColor
        subtitleLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        subtitleLabel.layer.shadowRadius = 2
        subtitleLabel.layer.shadowOpacity = 0.2

        let gearConfig = UIImage.SymbolConfiguration(pointSize: 22, weight: .bold)
        let gearImage = UIImage(systemName: "gearshape.fill", withConfiguration: gearConfig)
        settingsButton.setImage(gearImage, for: .normal)
        settingsButton.tintColor = .white
        settingsButton.backgroundColor = UIColor.white.withAlphaComponent(0.25)
        settingsButton.layer.cornerRadius = 22
        settingsButton.layer.borderWidth = 2
        settingsButton.layer.borderColor = UIColor.white.withAlphaComponent(0.5).cgColor
        settingsButton.translatesAutoresizingMaskIntoConstraints = false
        settingsButton.addTarget(self, action: #selector(settingsTapped), for: .touchUpInside)
        
        headerContainer.addSubview(mascotLabel)
        headerContainer.addSubview(titleLabel)
        headerContainer.addSubview(subtitleLabel)
        headerContainer.addSubview(settingsButton)
        contentView.addSubview(headerContainer)

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            headerContainer.heightAnchor.constraint(equalToConstant: 210),

            mascotLabel.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 24),
            mascotLabel.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: -44),
            mascotLabel.widthAnchor.constraint(equalToConstant: 64),

            titleLabel.leadingAnchor.constraint(equalTo: mascotLabel.trailingAnchor, constant: 10),
            titleLabel.trailingAnchor.constraint(equalTo: settingsButton.leadingAnchor, constant: -10),
            titleLabel.bottomAnchor.constraint(equalTo: mascotLabel.centerYAnchor, constant: 2),

            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),

            settingsButton.centerYAnchor.constraint(equalTo: mascotLabel.centerYAnchor),
            settingsButton.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor, constant: -20),
            settingsButton.widthAnchor.constraint(equalToConstant: 44),
            settingsButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    // MARK: - Floating Emoji Background Decorations
    
    private func setupFloatingEmojis() {
        let emojis = ["⭐️", "🌈", "🎈", "🌸", "✨", "🦋", "🎀", "🌙"]
        let positions: [(CGFloat, CGFloat)] = [
            (0.08, 0.05), (0.88, 0.08), (0.15, 0.35),
            (0.82, 0.28), (0.05, 0.60), (0.90, 0.55),
            (0.20, 0.80), (0.75, 0.75)
        ]
        let sizes: [CGFloat] = [22, 18, 26, 20, 24, 16, 22, 18]
        
        for (i, emoji) in emojis.enumerated() {
            let label = UILabel()
            label.text = emoji
            label.font = .systemFont(ofSize: sizes[i])
            label.alpha = 0.45
            label.translatesAutoresizingMaskIntoConstraints = false
            contentView.insertSubview(label, at: 0)
            
            let (xRatio, yRatio) = positions[i]
            label.frame = CGRect(
                x: UIScreen.main.bounds.width * xRatio,
                y: UIScreen.main.bounds.height * yRatio,
                width: 36, height: 36
            )
            floatingLabels.append(label)
        }
    }
    
    private func startFloatingAnimations() {
        for (i, label) in floatingLabels.enumerated() {
            let delay = Double(i) * 0.3
            let duration = 2.5 + Double(i % 3) * 0.7
            
            UIView.animate(
                withDuration: duration,
                delay: delay,
                options: [.autoreverse, .repeat, .curveEaseInOut],
                animations: {
                    label.transform = CGAffineTransform(translationX: 0, y: -18)
                        .rotated(by: i % 2 == 0 ? 0.2 : -0.2)
                }
            )
        }
    }

    // MARK: - Cards Section
    
    private func setupCards() {
        let sectionLabel = makeSectionLabel("What do you want to do? 🤔")
        contentView.addSubview(sectionLabel)
        
        // Audios Card — sky blue
        let audiosCard = createCategoryCard(
            emoji: "🎵",
            title: "Songs",
            subtitle: "Listen & Sing!",
            gradientColors: [
                UIColor(red: 0.20, green: 0.75, blue: 1.00, alpha: 1.0),
                UIColor(red: 0.10, green: 0.55, blue: 0.95, alpha: 1.0)
            ],
            action: #selector(audiosTapped)
        )
        
        // Videos Card — coral + pink
        let videosCard = createCategoryCard(
            emoji: "🎬",
            title: "Videos",
            subtitle: "Watch & Dance!",
            gradientColors: [
                UIColor(red: 1.00, green: 0.45, blue: 0.30, alpha: 1.0),
                UIColor(red: 1.00, green: 0.25, blue: 0.55, alpha: 1.0)
            ],
            action: #selector(videosTapped)
        )
        
        let topStack = UIStackView(arrangedSubviews: [audiosCard, videosCard])
        topStack.axis = .horizontal
        topStack.spacing = 16
        topStack.distribution = .fillEqually
        topStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(topStack)
        
        let gamesCard = createGamesCard()
        gamesCardView = gamesCard
        contentView.addSubview(gamesCard)
        
        NSLayoutConstraint.activate([
            sectionLabel.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 22),
            sectionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            sectionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            topStack.topAnchor.constraint(equalTo: sectionLabel.bottomAnchor, constant: 14),
            topStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            topStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            topStack.heightAnchor.constraint(equalToConstant: 200),
            
            gamesCard.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 16),
            gamesCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            gamesCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            gamesCard.heightAnchor.constraint(equalToConstant: 110)
        ])
    }
    
    /// Creates a colorful gradient card with a large emoji icon
    private func createCategoryCard(
        emoji: String,
        title: String,
        subtitle: String,
        gradientColors: [UIColor],
        action: Selector
    ) -> UIControl {
        let wrapper = UIControl()
        wrapper.backgroundColor = .clear
        wrapper.layer.shadowColor = gradientColors.last?.cgColor ?? UIColor.black.cgColor
        wrapper.layer.shadowOffset = CGSize(width: 0, height: 10)
        wrapper.layer.shadowRadius = 16
        wrapper.layer.shadowOpacity = 0.40
        wrapper.addTarget(self, action: action, for: .touchUpInside)
        wrapper.addTarget(self, action: #selector(cardTouchDown(_:)), for: .touchDown)
        wrapper.addTarget(self, action: #selector(cardTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.layer.cornerRadius = 28
        card.layer.cornerCurve = .continuous
        card.clipsToBounds = true
        card.isUserInteractionEnabled = false
        wrapper.addSubview(card)

        let grad = CAGradientLayer()
        grad.colors = gradientColors.map { $0.cgColor }
        grad.startPoint = CGPoint(x: 0, y: 0)
        grad.endPoint = CGPoint(x: 1, y: 1)
        card.layer.insertSublayer(grad, at: 0)
        
        let circleBg = UIView()
        circleBg.translatesAutoresizingMaskIntoConstraints = false
        circleBg.backgroundColor = UIColor.white.withAlphaComponent(0.25)
        circleBg.layer.cornerRadius = 38
        circleBg.isUserInteractionEnabled = false
        card.addSubview(circleBg)
        
        let emojiLabel = UILabel()
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        emojiLabel.text = emoji
        emojiLabel.font = .systemFont(ofSize: 44)
        emojiLabel.textAlignment = .center
        emojiLabel.isUserInteractionEnabled = false
        card.addSubview(emojiLabel)

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.font = AppTheme.Fonts.rounded(ofSize: 22, weight: .heavy)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        titleLabel.layer.shadowRadius = 3
        titleLabel.layer.shadowOpacity = 0.3

        let subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = subtitle
        subtitleLabel.font = AppTheme.Fonts.rounded(ofSize: 13, weight: .semibold)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.90)
        subtitleLabel.textAlignment = .center

        card.addSubview(titleLabel)
        card.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: wrapper.topAnchor),
            card.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor),
            card.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor),

            circleBg.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            circleBg.topAnchor.constraint(equalTo: card.topAnchor, constant: 22),
            circleBg.widthAnchor.constraint(equalToConstant: 76),
            circleBg.heightAnchor.constraint(equalToConstant: 76),

            emojiLabel.centerXAnchor.constraint(equalTo: circleBg.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: circleBg.centerYAnchor),

            titleLabel.topAnchor.constraint(equalTo: circleBg.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 6),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -6),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 3),
            subtitleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 6),
            subtitleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -6)
        ])
        
        DispatchQueue.main.async {
            grad.frame = card.bounds
        }

        return wrapper
    }

    private func createGamesCard() -> UIControl {
        let card = UIControl()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.layer.cornerRadius = 28
        card.layer.cornerCurve = .continuous
        card.clipsToBounds = true
        card.addTarget(self, action: #selector(gamesTapped), for: .touchUpInside)
        card.addTarget(self, action: #selector(cardTouchDown(_:)), for: .touchDown)
        card.addTarget(self, action: #selector(cardTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        // Gradient: lime → teal
        let grad = CAGradientLayer()
        grad.colors = [
            UIColor(red: 0.20, green: 0.85, blue: 0.45, alpha: 1.0).cgColor,
            UIColor(red: 0.00, green: 0.72, blue: 0.60, alpha: 1.0).cgColor
        ]
        grad.startPoint = CGPoint(x: 0, y: 0)
        grad.endPoint = CGPoint(x: 1, y: 1)
        card.layer.insertSublayer(grad, at: 0)
        
        let bgImageView = UIImageView(image: UIImage(named: "games_bg"))
        bgImageView.translatesAutoresizingMaskIntoConstraints = false
        bgImageView.contentMode = .scaleAspectFill
        bgImageView.alpha = 0.3
        bgImageView.isUserInteractionEnabled = false
        card.addSubview(bgImageView)

        let iconCircle = UIView()
        iconCircle.translatesAutoresizingMaskIntoConstraints = false
        iconCircle.backgroundColor = UIColor.white.withAlphaComponent(0.28)
        iconCircle.layer.cornerRadius = 32
        iconCircle.isUserInteractionEnabled = false
        
        let emojiIcon = UILabel()
        emojiIcon.translatesAutoresizingMaskIntoConstraints = false
        emojiIcon.text = "🎮"
        emojiIcon.font = .systemFont(ofSize: 36)
        emojiIcon.textAlignment = .center
        iconCircle.addSubview(emojiIcon)
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Fun Games!"
        titleLabel.font = AppTheme.Fonts.rounded(ofSize: 28, weight: .heavy)
        titleLabel.textColor = .white
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOpacity = 0.25
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        titleLabel.layer.shadowRadius = 3
        
        let subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "🏆 Play & Learn"
        subtitleLabel.font = AppTheme.Fonts.rounded(ofSize: 16, weight: .bold)
        subtitleLabel.textColor = UIColor(red: 1.0, green: 0.95, blue: 0.50, alpha: 1.0)
        subtitleLabel.layer.shadowColor = UIColor.black.cgColor
        subtitleLabel.layer.shadowOpacity = 0.4
        subtitleLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        subtitleLabel.layer.shadowRadius = 2
        
        card.addSubview(iconCircle)
        card.addSubview(titleLabel)
        card.addSubview(subtitleLabel)
        
        NSLayoutConstraint.activate([
            bgImageView.topAnchor.constraint(equalTo: card.topAnchor),
            bgImageView.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            bgImageView.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            bgImageView.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            
            iconCircle.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            iconCircle.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            iconCircle.widthAnchor.constraint(equalToConstant: 64),
            iconCircle.heightAnchor.constraint(equalToConstant: 64),
            
            emojiIcon.centerXAnchor.constraint(equalTo: iconCircle.centerXAnchor),
            emojiIcon.centerYAnchor.constraint(equalTo: iconCircle.centerYAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconCircle.trailingAnchor, constant: 16),
            titleLabel.bottomAnchor.constraint(equalTo: card.centerYAnchor, constant: 2),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: iconCircle.trailingAnchor, constant: 16),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 3)
        ])
        
        DispatchQueue.main.async {
            grad.frame = card.bounds
        }
        
        return card
    }
    
    // MARK: - Card Bounce Animations
    
    @objc private func cardTouchDown(_ sender: UIControl) {
        UIView.animate(withDuration: 0.12, delay: 0, options: [.curveEaseOut], animations: {
            sender.transform = CGAffineTransform(scaleX: 0.94, y: 0.94)
        })
    }
    
    @objc private func cardTouchUp(_ sender: UIControl) {
        UIView.animate(
            withDuration: 0.45,
            delay: 0,
            usingSpringWithDamping: 0.45,
            initialSpringVelocity: 8,
            options: [],
            animations: {
                sender.transform = .identity
            }
        )
    }
    
    @objc private func settingsTapped() {
        let vc = SettingsViewController(style: .insetGrouped)
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .formSheet
        present(nav, animated: true)
    }

    // MARK: - Navigation Actions
    
    @objc private func videosTapped() {
        let vc = CategoryListViewController(mode: .video, audioItems: audioItems, videoItems: videoItems, gameItems: gameItems)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

    @objc private func audiosTapped() {
        let vc = CategoryListViewController(mode: .audio, audioItems: audioItems, videoItems: videoItems, gameItems: gameItems)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

    @objc private func gamesTapped() {
        let vc = CategoryListViewController(mode: .game, audioItems: audioItems, videoItems: videoItems, gameItems: gameItems)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

    // MARK: - Favorites Section

    private func setupFavorites() {
        let sectionTitle = makeSectionLabel("❤️ My Favourite Rhymes")
        contentView.addSubview(sectionTitle)
        
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        layout.itemSize = CGSize(width: 140, height: 160)

        favoritesCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        favoritesCollectionView.translatesAutoresizingMaskIntoConstraints = false
        favoritesCollectionView.backgroundColor = .clear
        favoritesCollectionView.showsHorizontalScrollIndicator = false

        favoritesCollectionView.register(RhymeCell.self, forCellWithReuseIdentifier: RhymeCell.id)
        favoritesCollectionView.dataSource = self
        favoritesCollectionView.delegate = self

        contentView.addSubview(favoritesCollectionView)

        let gamesCard = gamesCardView!
        
        favoritesPlaceholderLabel = UILabel()
        favoritesPlaceholderLabel.translatesAutoresizingMaskIntoConstraints = false
        favoritesPlaceholderLabel.text = "Tap ❤️ on any rhyme to add it here!"
        favoritesPlaceholderLabel.font = AppTheme.Fonts.rounded(ofSize: 15, weight: .semibold)
        favoritesPlaceholderLabel.textColor = UIColor(red: 0.60, green: 0.40, blue: 0.80, alpha: 0.6)
        favoritesPlaceholderLabel.textAlignment = .center
        favoritesPlaceholderLabel.numberOfLines = 2
        favoritesPlaceholderLabel.isHidden = true
        contentView.addSubview(favoritesPlaceholderLabel)
        
        NSLayoutConstraint.activate([
            sectionTitle.topAnchor.constraint(equalTo: gamesCard.bottomAnchor, constant: 28),
            sectionTitle.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            sectionTitle.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            favoritesCollectionView.topAnchor.constraint(equalTo: sectionTitle.bottomAnchor, constant: 14),
            favoritesCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            favoritesCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            favoritesCollectionView.heightAnchor.constraint(equalToConstant: 180),
            
            favoritesCollectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),

            favoritesPlaceholderLabel.centerXAnchor.constraint(equalTo: favoritesCollectionView.centerXAnchor),
            favoritesPlaceholderLabel.centerYAnchor.constraint(equalTo: favoritesCollectionView.centerYAnchor),
            favoritesPlaceholderLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            favoritesPlaceholderLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -32)
        ])
    }

    private func updateFavoritesPlaceholder() {
        let isEmpty = favoriteAudioItems.isEmpty
        favoritesPlaceholderLabel.isHidden = !isEmpty
        favoritesCollectionView.isHidden = isEmpty
    }
    
    // MARK: - Helpers
    
    private func makeSectionLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = text
        label.font = AppTheme.Fonts.rounded(ofSize: 21, weight: .heavy)
        label.textColor = UIColor(red: 0.50, green: 0.15, blue: 0.80, alpha: 1.0)
        return label
    }

    // MARK: - AdMob

    private func setupBannerAd() {
        if PremiumManager.shared.isPremium { return }
        
        bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.adUnitID = "ca-app-pub-2521590777237351/6153932384"
        bannerView.rootViewController = self
        bannerView.delegate = self
        bannerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bannerView)

        NSLayoutConstraint.activate([
            bannerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerView.heightAnchor.constraint(equalToConstant: 50)
        ])

        bannerView.load(Request())
    }

    // MARK: - Video Thumbnail

    private func generateThumbnail(for fileName: String) -> UIImage? {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: nil) else { return nil }

        let asset = AVAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true

        do {
            let cgImage = try generator.copyCGImage(
                at: CMTime(seconds: 1, preferredTimescale: 60),
                actualTime: nil
            )
            return UIImage(cgImage: cgImage)
        } catch {
            print("Thumbnail error:", error)
            return nil
        }
    }
}

// MARK: - CollectionView Delegate

extension NurseryHomeViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return favoriteAudioItems.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: RhymeCell.id,
            for: indexPath
        ) as! RhymeCell

        let item = favoriteAudioItems[indexPath.item]
        let originalIndex = audioItems.firstIndex(where: { $0.id == item.id }) ?? indexPath.item
        let isLocked = (originalIndex >= 30) && !PremiumManager.shared.isPremium
        cell.configureAudio(title: item.title, imageName: item.thumbnail, index: originalIndex, isLocked: isLocked)

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let favoriteItem = favoriteAudioItems[indexPath.item]
        let originalIndex = audioItems.firstIndex(where: { $0.id == favoriteItem.id }) ?? indexPath.item
        
        if originalIndex >= 30 && !PremiumManager.shared.isPremium {
            let paywall = PaywallViewController()
            paywall.modalPresentationStyle = .overFullScreen
            paywall.modalTransitionStyle = .crossDissolve
            present(paywall, animated: true)
            return
        }
        
        let vc = RhymeDetailViewController(items: audioItems, startIndex: originalIndex)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }
}

// MARK: - GADBannerViewDelegate

extension NurseryHomeViewController: BannerViewDelegate {
    func bannerViewDidReceiveAd(_ bannerView: BannerView) {
        print("Ad received")
    }

    func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
        print("Ad failed to receive with error: \(error.localizedDescription)")
    }
}
