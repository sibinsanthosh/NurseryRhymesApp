//
//  CategoryListViewController.swift
//  NurseryRhymes For Chilldren
//
//  Created by Code Assistant.
//

import UIKit
import AVFoundation

final class CategoryListViewController: UIViewController {

    private var collectionView: UICollectionView!
    private let titleLabel = UILabel()
    private let backButton = UIButton(type: .system)
    private let headerContainer = UIView()
    
    private var thumbnailCache = [String: UIImage]()
    private var floatingLabels: [UILabel] = []
    
    private let mode: MediaMode
    private let audioItems: [MediaItem]
    private let videoItems: [VideoItem]
    private let gameItems: [GameItem]

    init(mode: MediaMode, audioItems: [MediaItem], videoItems: [VideoItem], gameItems: [GameItem]) {
        self.mode = mode
        self.audioItems = audioItems
        self.videoItems = videoItems
        self.gameItems = gameItems
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Per-mode background
        switch mode {
        case .audio: view.backgroundColor = UIColor(red: 0.88, green: 0.96, blue: 1.00, alpha: 1.0)
        case .video: view.backgroundColor = UIColor(red: 1.00, green: 0.92, blue: 0.88, alpha: 1.0)
        case .game:  view.backgroundColor = UIColor(red: 0.90, green: 1.00, blue: 0.92, alpha: 1.0)
        }
        
        setupHeader()
        if mode == .game { setupFloatingEmojis() }
        setupCollectionView()
        
        NotificationCenter.default.addObserver(self, selector: #selector(handlePremiumUpgrade), name: .PremiumStatusChanged, object: nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if mode == .game { startFloatingAnimations() }
    }
    
    @objc private func handlePremiumUpgrade() {
        collectionView.reloadData()
    }

    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: { _ in
            self.collectionView.collectionViewLayout.invalidateLayout()
        }, completion: nil)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let grad = headerContainer.layer.sublayers?.first as? CAGradientLayer {
            grad.frame = headerContainer.bounds
        }
    }

    // MARK: - Header

    private func setupHeader() {
        headerContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let grad = CAGradientLayer()
        grad.startPoint = CGPoint(x: 0, y: 0)
        grad.endPoint   = CGPoint(x: 1, y: 1)
        grad.cornerRadius = 36
        grad.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        
        let mascotEmoji: String
        let modeTitle: String
        let modeSubtitle: String
        let shadowColor: UIColor
        
        switch mode {
        case .audio:
            grad.colors = [
                UIColor(red: 0.20, green: 0.75, blue: 1.00, alpha: 1.0).cgColor,
                UIColor(red: 0.10, green: 0.50, blue: 0.95, alpha: 1.0).cgColor
            ]
            mascotEmoji  = "🎵"
            modeTitle    = "Songs 🎶"
            modeSubtitle = "Listen & Sing Along!"
            shadowColor  = UIColor(red: 0.10, green: 0.50, blue: 0.95, alpha: 1.0)
            
        case .video:
            grad.colors = [
                UIColor(red: 1.00, green: 0.45, blue: 0.30, alpha: 1.0).cgColor,
                UIColor(red: 1.00, green: 0.20, blue: 0.55, alpha: 1.0).cgColor
            ]
            mascotEmoji  = "🎬"
            modeTitle    = "Videos 🍿"
            modeSubtitle = "Watch & Dance!"
            shadowColor  = UIColor(red: 1.00, green: 0.20, blue: 0.55, alpha: 1.0)
            
        case .game:
            grad.colors = [
                UIColor(red: 0.20, green: 0.85, blue: 0.45, alpha: 1.0).cgColor,
                UIColor(red: 0.00, green: 0.70, blue: 0.60, alpha: 1.0).cgColor
            ]
            mascotEmoji  = "🎮"
            modeTitle    = "Fun Games! 🏆"
            modeSubtitle = "Pick a game & Play!"
            shadowColor  = UIColor(red: 0.00, green: 0.70, blue: 0.60, alpha: 1.0)
        }
        
        headerContainer.layer.insertSublayer(grad, at: 0)
        headerContainer.layer.shadowColor   = shadowColor.cgColor
        headerContainer.layer.shadowOffset  = CGSize(width: 0, height: 8)
        headerContainer.layer.shadowRadius  = 18
        headerContainer.layer.shadowOpacity = 0.35
        
        // Mascot emoji with bounce animation
        let mascotLabel = UILabel()
        mascotLabel.translatesAutoresizingMaskIntoConstraints = false
        mascotLabel.text = mascotEmoji
        mascotLabel.font = .systemFont(ofSize: 48)
        mascotLabel.textAlignment = .center
        
        let bounce = CAKeyframeAnimation(keyPath: "transform.scale")
        bounce.values   = [1.0, 1.18, 0.93, 1.07, 1.0]
        bounce.keyTimes = [0, 0.25, 0.55, 0.75, 1.0]
        bounce.duration = 2.0
        bounce.repeatCount = .infinity
        mascotLabel.layer.add(bounce, forKey: "bounce")
        
        // Title
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = modeTitle
        titleLabel.font = AppTheme.Fonts.rounded(ofSize: 28, weight: .heavy)
        titleLabel.textColor = .white
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.layer.shadowColor   = UIColor.black.cgColor
        titleLabel.layer.shadowOffset  = CGSize(width: 0, height: 2)
        titleLabel.layer.shadowRadius  = 4
        titleLabel.layer.shadowOpacity = 0.3
        
        // Subtitle
        let subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = modeSubtitle
        subtitleLabel.font = AppTheme.Fonts.rounded(ofSize: 14, weight: .semibold)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.88)
        
        // Back button
        let backConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
        backButton.setImage(UIImage(systemName: "chevron.left", withConfiguration: backConfig), for: .normal)
        backButton.tintColor = .white
        backButton.backgroundColor = UIColor.white.withAlphaComponent(0.25)
        backButton.layer.cornerRadius = 20
        backButton.layer.borderWidth = 2
        backButton.layer.borderColor = UIColor.white.withAlphaComponent(0.50).cgColor
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        
        headerContainer.addSubview(mascotLabel)
        headerContainer.addSubview(titleLabel)
        headerContainer.addSubview(subtitleLabel)
        headerContainer.addSubview(backButton)
        view.addSubview(headerContainer)

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerContainer.heightAnchor.constraint(equalToConstant: 190),
            
            backButton.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 16),
            backButton.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: -28),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            mascotLabel.leadingAnchor.constraint(equalTo: backButton.trailingAnchor, constant: 10),
            mascotLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            mascotLabel.widthAnchor.constraint(equalToConstant: 56),
            
            titleLabel.leadingAnchor.constraint(equalTo: mascotLabel.trailingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor, constant: -16),
            titleLabel.bottomAnchor.constraint(equalTo: mascotLabel.centerYAnchor, constant: 2),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 3)
        ])
    }
    
    // MARK: - Floating Emoji Confetti (Game mode only)
    
    private func setupFloatingEmojis() {
        let emojis  = ["⭐️", "🎈", "🎉", "🌟", "✨", "🎀", "🏅", "🌈"]
        let xRatios: [CGFloat] = [0.05, 0.88, 0.15, 0.78, 0.92, 0.03, 0.72, 0.45]
        let yOffsets: [CGFloat] = [220, 260, 400, 300, 480, 550, 600, 350]
        let sizes: [CGFloat]   = [20, 24, 18, 22, 16, 20, 18, 22]
        
        for i in 0..<emojis.count {
            let label = UILabel()
            label.text  = emojis[i]
            label.font  = .systemFont(ofSize: sizes[i])
            label.alpha = 0.50
            view.insertSubview(label, aboveSubview: headerContainer)
            label.frame = CGRect(
                x: view.bounds.width * xRatios[i],
                y: yOffsets[i],
                width: 34, height: 34
            )
            floatingLabels.append(label)
        }
    }
    
    private func startFloatingAnimations() {
        for (i, label) in floatingLabels.enumerated() {
            let delay    = Double(i) * 0.25
            let duration = 2.4 + Double(i % 3) * 0.6
            UIView.animate(
                withDuration: duration,
                delay: delay,
                options: [.autoreverse, .repeat, .curveEaseInOut],
                animations: {
                    label.transform = CGAffineTransform(translationX: 0, y: -20)
                        .rotated(by: i % 2 == 0 ? 0.18 : -0.18)
                }
            )
        }
    }
    
    @objc private func backTapped() {
        UIView.animate(withDuration: 0.12, animations: {
            self.backButton.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        }) { _ in
            UIView.animate(
                withDuration: 0.3,
                delay: 0,
                usingSpringWithDamping: 0.5,
                initialSpringVelocity: 8,
                options: [],
                animations: { self.backButton.transform = .identity }
            ) { _ in
                self.dismiss(animated: true)
            }
        }
    }

    // MARK: - CollectionView

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing      = mode == .game ? 20 : 16
        layout.minimumInteritemSpacing = mode == .game ? 16 : 16
        layout.sectionInset = mode == .game
            ? UIEdgeInsets(top: 24, left: 20, bottom: 40, right: 20)
            : UIEdgeInsets(top: 20, left: 16, bottom: 32, right: 16)

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false

        collectionView.register(RhymeCell.self, forCellWithReuseIdentifier: RhymeCell.id)
        collectionView.dataSource = self
        collectionView.delegate   = self

        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: headerContainer.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

// MARK: - CollectionView Delegate

extension CategoryListViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch mode {
        case .audio: return audioItems.count
        case .video: return videoItems.count
        case .game:  return gameItems.count
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: RhymeCell.id,
            for: indexPath
        ) as! RhymeCell

        if mode == .audio {
            let item = audioItems[indexPath.item]
            let isLocked = (indexPath.item >= 30) && !PremiumManager.shared.isPremium
            cell.configureAudio(title: item.title, imageName: item.thumbnail, index: indexPath.item, isLocked: isLocked)
        } else if mode == .video {
            let video = videoItems[indexPath.item]
            // Set placeholder immediately
            cell.configureVideo(title: video.title, thumbnail: UIImage(systemName: "video.fill"), index: indexPath.item)
            
            // Load and cache actual thumbnail asynchronously
            generateThumbnail(for: video.fileName) { [weak collectionView] image in
                guard let image = image else { return }
                // Only update if the cell is still visible at this index path
                if let visibleCell = collectionView?.cellForItem(at: indexPath) as? RhymeCell {
                    visibleCell.configureVideo(title: video.title, thumbnail: image, index: indexPath.item)
                }
            }
        } else {
            let game = gameItems[indexPath.item]
            cell.configureGame(title: game.title, imageName: game.thumbnail, index: indexPath.item)
        }

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if mode == .game {
            // 2-column grid for games — larger, more immersive cards
            let columns: CGFloat = 2
            let spacing: CGFloat = 16
            let inset: CGFloat   = 20
            let available        = collectionView.bounds.width - (inset * 2) - spacing
            let itemWidth        = floor(available / columns)
            return CGSize(width: itemWidth, height: itemWidth * 1.25)
        } else {
            // 3-column grid for audio/video
            let columns: CGFloat = 3
            let spacing: CGFloat = 16
            let totalSpacing     = (columns + 1) * spacing
            let width            = collectionView.bounds.width > 0 ? collectionView.bounds.width : view.bounds.width
            let itemWidth        = floor((width - totalSpacing) / columns)
            return CGSize(width: itemWidth, height: itemWidth * 1.35)
        }
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if mode == .audio {
            if indexPath.item >= 30 && !PremiumManager.shared.isPremium {
                let paywall = PaywallViewController()
                paywall.modalPresentationStyle = .overFullScreen
                paywall.modalTransitionStyle   = .crossDissolve
                present(paywall, animated: true)
                return
            }
            
            let vc = RhymeDetailViewController(items: audioItems, startIndex: indexPath.item)
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        } else if mode == .video {
            let vc = RhymeVideoViewController(items: videoItems, startIndex: indexPath.item)
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        } else {
            let game = gameItems[indexPath.item]
            var gameVC: UIViewController?
            
            switch game.type {
            case "BalloonPop": gameVC = BalloonPopViewController()
            case "ColorTap": gameVC = ColorTapViewController()
            case "MemoryGame": gameVC = MemoryGameViewController()
            case "ShapeMatch": gameVC = ShapeMatchViewController()
            default: break
            }
            
            if let vc = gameVC {
                vc.modalPresentationStyle = .fullScreen
                present(vc, animated: true)
            }
        }
    }

    // MARK: - Thumbnail Generation
    
    private func generateThumbnail(for fileName: String, completion: @escaping (UIImage?) -> Void) {
        if let cached = thumbnailCache[fileName] {
            completion(cached)
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            guard let url = Bundle.main.url(forResource: fileName, withExtension: nil) else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            let asset = AVAsset(url: url)
            let generator = AVAssetImageGenerator(asset: asset)
            generator.appliesPreferredTrackTransform = true
            
            do {
                let cgImage = try generator.copyCGImage(at: CMTime(seconds: 1, preferredTimescale: 60), actualTime: nil)
                let image = UIImage(cgImage: cgImage)
                DispatchQueue.main.async {
                    self.thumbnailCache[fileName] = image
                    completion(image)
                }
            } catch {
                print("Thumbnail generation error for \(fileName): \(error)")
                DispatchQueue.main.async { completion(nil) }
            }
        }
    }
}
