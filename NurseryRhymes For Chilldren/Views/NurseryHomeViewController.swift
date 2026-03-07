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

    private var collectionView: UICollectionView!
    private var bannerView: BannerView!
    private var audioPlayer: AVAudioPlayer?

    private var currentMode: MediaMode = .audio

    // MARK: - Audio Items (Already existing list)

    private let audioItems: [MediaItem] = songMediaList.map {
        MediaItem(
            id: $0.id,
            title: $0.title,
            thumbnail: $0.thumbnail,
            fileName: $0.fileName, type: .audio
        )
    }

    // MARK: - Video Items (YOU control titles)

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
    private let segmentContainer = UIView() // Background for "bubbles"
    private let audiosButton = UIButton(type: .system)
    private let videosButton = UIButton(type: .system)
    private let gamesButton = UIButton(type: .system)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.Colors.background
        setupHeader()
        setupSegment()
        setupBannerAd()
        setupCollectionView()
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: { _ in
            self.collectionView.collectionViewLayout.invalidateLayout()
        }, completion: nil)
    }

    // MARK: - Header

    private func setupHeader() {
        headerContainer.translatesAutoresizingMaskIntoConstraints = false
        
        // Create vibrant gradient background
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            AppTheme.Colors.pastelPurple.cgColor,
            AppTheme.Colors.pastelPink.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 32
        gradientLayer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        
        // We'll set the frame in layoutSubviews, but for now use a placeholder
        headerContainer.layer.insertSublayer(gradientLayer, at: 0)
        
        // Store gradient layer for frame updates
        headerContainer.layer.name = "hasGradient"
        
        // Soft shadow for depth
        headerContainer.layer.shadowColor = UIColor.black.cgColor
        headerContainer.layer.shadowOffset = CGSize(width: 0, height: 8)
        headerContainer.layer.shadowRadius = 16
        headerContainer.layer.shadowOpacity = 0.1

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        // Create rainbow title
        let text = "Nursery Rhymes"
        let attributedString = NSMutableAttributedString(string: text)
        let colors: [UIColor] = [
            .systemOrange, .systemGreen, .systemBlue, .systemIndigo, .systemPurple, .systemPink,
            .systemRed, .systemOrange, .systemGreen, .systemBlue, .systemIndigo, .systemPurple,
            .systemPink, .systemRed
        ]
        
        for (index, character) in text.enumerated() {
            let color = colors[index % colors.count]
            attributedString.addAttribute(.foregroundColor, value: color, range: NSRange(location: index, length: 1))
        }
        
        titleLabel.attributedText = attributedString
        titleLabel.font = AppTheme.Fonts.rounded(ofSize: 34, weight: .black)
        
        // Remove text shadow for cleaner rainbow look or keep subtle if needed
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        titleLabel.layer.shadowRadius = 2
        titleLabel.layer.shadowOpacity = 0.1

        headerContainer.addSubview(titleLabel)
        view.addSubview(headerContainer)

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            titleLabel.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: headerContainer.safeAreaLayoutGuide.topAnchor, constant: 16)
        ])
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // Update gradient layer frame
        if let gradientLayer = headerContainer.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = headerContainer.bounds
        }
    }

    // MARK: - Segment

    private func setupSegment() {
        segmentContainer.backgroundColor = UIColor.white.withAlphaComponent(0.3) // Semi-transparent white
        segmentContainer.layer.cornerRadius = 22
        segmentContainer.translatesAutoresizingMaskIntoConstraints = false

        // Audios Button
        audiosButton.setTitle("Audios", for: .normal)
        audiosButton.titleLabel?.font = AppTheme.Fonts.rounded(ofSize: 17, weight: .bold)
        audiosButton.layer.cornerRadius = 20
        audiosButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Videos Button
        videosButton.setTitle("Videos", for: .normal)
        videosButton.titleLabel?.font = AppTheme.Fonts.rounded(ofSize: 17, weight: .bold)
        videosButton.layer.cornerRadius = 20
        videosButton.translatesAutoresizingMaskIntoConstraints = false

        // Games Button
        gamesButton.setTitle("Games", for: .normal)
        gamesButton.titleLabel?.font = AppTheme.Fonts.rounded(ofSize: 17, weight: .bold)
        gamesButton.layer.cornerRadius = 20
        gamesButton.translatesAutoresizingMaskIntoConstraints = false

        audiosButton.addTarget(self, action: #selector(showAudios), for: .touchUpInside)
        videosButton.addTarget(self, action: #selector(showVideos), for: .touchUpInside)
        gamesButton.addTarget(self, action: #selector(showGames), for: .touchUpInside)

        headerContainer.addSubview(segmentContainer)
        segmentContainer.addSubview(audiosButton)
        segmentContainer.addSubview(videosButton)
        segmentContainer.addSubview(gamesButton)
        
        // Initial State
        updateSegmentState()

        NSLayoutConstraint.activate([
            segmentContainer.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            segmentContainer.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            segmentContainer.widthAnchor.constraint(equalToConstant: 340), // Increased width for 3 buttons
            segmentContainer.heightAnchor.constraint(equalToConstant: 52),
            
            // Header bottom pinned to segment bottom with padding
            headerContainer.bottomAnchor.constraint(equalTo: segmentContainer.bottomAnchor, constant: 12),
            
            audiosButton.leadingAnchor.constraint(equalTo: segmentContainer.leadingAnchor, constant: 4),
            audiosButton.topAnchor.constraint(equalTo: segmentContainer.topAnchor, constant: 4),
            audiosButton.bottomAnchor.constraint(equalTo: segmentContainer.bottomAnchor, constant: -4),
            audiosButton.widthAnchor.constraint(equalTo: segmentContainer.widthAnchor, multiplier: 0.33, constant: -4),
            
            videosButton.centerXAnchor.constraint(equalTo: segmentContainer.centerXAnchor),
            videosButton.topAnchor.constraint(equalTo: segmentContainer.topAnchor, constant: 4),
            videosButton.bottomAnchor.constraint(equalTo: segmentContainer.bottomAnchor, constant: -4),
            videosButton.widthAnchor.constraint(equalTo: segmentContainer.widthAnchor, multiplier: 0.33, constant: -4),

            gamesButton.trailingAnchor.constraint(equalTo: segmentContainer.trailingAnchor, constant: -4),
            gamesButton.topAnchor.constraint(equalTo: segmentContainer.topAnchor, constant: 4),
            gamesButton.bottomAnchor.constraint(equalTo: segmentContainer.bottomAnchor, constant: -4),
            gamesButton.widthAnchor.constraint(equalTo: segmentContainer.widthAnchor, multiplier: 0.33, constant: -4)
        ])
    }

    private func updateSegmentState() {
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
            if self.currentMode == .audio {
                self.audiosButton.backgroundColor = .white
                self.audiosButton.setTitleColor(AppTheme.Colors.accent, for: .normal)
                self.audiosButton.layer.shadowOpacity = 0.15
                
                self.videosButton.backgroundColor = .clear
                self.videosButton.setTitleColor(AppTheme.Colors.primaryText.withAlphaComponent(0.6), for: .normal)
                self.videosButton.layer.shadowOpacity = 0

                self.gamesButton.backgroundColor = .clear
                self.gamesButton.setTitleColor(AppTheme.Colors.primaryText.withAlphaComponent(0.6), for: .normal)
                self.gamesButton.layer.shadowOpacity = 0
            } else if self.currentMode == .video {
                self.videosButton.backgroundColor = .white
                self.videosButton.setTitleColor(AppTheme.Colors.accent, for: .normal)
                self.videosButton.layer.shadowOpacity = 0.15
                
                self.audiosButton.backgroundColor = .clear
                self.audiosButton.setTitleColor(AppTheme.Colors.primaryText.withAlphaComponent(0.6), for: .normal)
                self.audiosButton.layer.shadowOpacity = 0

                self.gamesButton.backgroundColor = .clear
                self.gamesButton.setTitleColor(AppTheme.Colors.primaryText.withAlphaComponent(0.6), for: .normal)
                self.gamesButton.layer.shadowOpacity = 0
            } else {
                self.gamesButton.backgroundColor = .white
                self.gamesButton.setTitleColor(AppTheme.Colors.accent, for: .normal)
                self.gamesButton.layer.shadowOpacity = 0.15
                
                self.audiosButton.backgroundColor = .clear
                self.audiosButton.setTitleColor(AppTheme.Colors.primaryText.withAlphaComponent(0.6), for: .normal)
                self.audiosButton.layer.shadowOpacity = 0

                self.videosButton.backgroundColor = .clear
                self.videosButton.setTitleColor(AppTheme.Colors.primaryText.withAlphaComponent(0.6), for: .normal)
                self.videosButton.layer.shadowOpacity = 0
            }
        }
    }

    @objc private func showAudios() {
        currentMode = .audio
        updateSegmentState()
        collectionView.reloadData()
    }

    @objc private func showVideos() {
        currentMode = .video
        updateSegmentState()
        collectionView.reloadData()
    }

    @objc private func showGames() {
        currentMode = .game
        updateSegmentState()
        collectionView.reloadData()
    }

    // MARK: - CollectionView

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 32, right: 12)

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false

        collectionView.register(RhymeCell.self, forCellWithReuseIdentifier: RhymeCell.id)
        collectionView.dataSource = self
        collectionView.delegate = self

        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: headerContainer.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bannerView.topAnchor)
        ])
    }

    // MARK: - AdMob

    private func setupBannerAd() {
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
        switch currentMode {
        case .audio: return audioItems.count
        case .video: return videoItems.count
        case .game: return gameItems.count
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: RhymeCell.id,
            for: indexPath
        ) as! RhymeCell

        if currentMode == .audio {
            let item = audioItems[indexPath.item]
            cell.configureAudio(title: item.title, imageName: item.thumbnail, index: indexPath.item)
        } else if currentMode == .video {
            let video = videoItems[indexPath.item]
            let thumbnail = generateThumbnail(for: video.fileName)
            cell.configureVideo(title: video.title, thumbnail: thumbnail, index: indexPath.item)
        } else {
            let game = gameItems[indexPath.item]
            cell.configureGame(title: game.title, imageName: game.thumbnail, index: indexPath.item)
        }

        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let columns: CGFloat = 3
        let spacing: CGFloat = 12
        let totalHorizontalSpacing = (columns + 1) * spacing
        
        // Use view width if collectionView width is not yet determined
        let width = collectionView.bounds.width > 0 ? collectionView.bounds.width : view.bounds.width
        let availableWidth = width - totalHorizontalSpacing
        let itemWidth = floor(availableWidth / columns)
        
        return CGSize(width: itemWidth, height: itemWidth * 1.35)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {

        if currentMode == .audio {
            let vc = RhymeDetailViewController(items: audioItems, startIndex: indexPath.item)
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        } else if currentMode == .video {
            let vc = RhymeVideoViewController(items: videoItems, startIndex: indexPath.item)
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        } else {
            let game = gameItems[indexPath.item]
            var gameVC: UIViewController?
            
            switch game.type {
            case "BalloonPop":
                gameVC = BalloonPopViewController()
            case "ColorTap":
                gameVC = ColorTapViewController()
            case "MemoryGame":
                gameVC = MemoryGameViewController()
            case "ShapeMatch":
                gameVC = ShapeMatchViewController()
            default:
                break
            }
            
            if let vc = gameVC {
                vc.modalPresentationStyle = .fullScreen
                present(vc, animated: true)
            }
        }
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
