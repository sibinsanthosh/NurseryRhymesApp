//
//  RhymeVideoViewcontroller.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 03/01/26.
//

import UIKit
import AVKit
import AVFoundation
import GoogleMobileAds

final class RhymeVideoViewController: AVPlayerViewController {

    private let items: [VideoItem]
    private var currentIndex: Int
    
    // Custom Navigation Overlay
    private let prevButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let audioButton = UIButton(type: .system)
    
    // AdMob Banner
    private var bannerView: BannerView!
    
    init(items: [VideoItem], startIndex: Int) {
        self.items = items
        self.currentIndex = startIndex
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupPlayer()
        setupOverlayUI()
        playVideo(at: currentIndex)
        
        // Listen for finish
        NotificationCenter.default.addObserver(self, selector: #selector(playerDidFinishPlaying), name: .AVPlayerItemDidPlayToEndTime, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handlePremiumUpgrade), name: .PremiumStatusChanged, object: nil)
    }
    
    @objc private func handlePremiumUpgrade() {
        if PremiumManager.shared.isPremium {
            bannerView?.removeFromSuperview()
            bannerView = nil
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupPlayer() {
        self.showsPlaybackControls = true
        self.view.backgroundColor = .black
        self.player = AVPlayer()
    }
    
    private func setupOverlayUI() {
        guard let overlay = contentOverlayView else { return }
        
        let configNav = UIImage.SymbolConfiguration(pointSize: 40, weight: .bold)
        
        // Previous Button
        prevButton.setImage(UIImage(systemName: "chevron.left.circle.fill", withConfiguration: configNav), for: .normal)
        prevButton.tintColor = UIColor.white.withAlphaComponent(0.8)
        prevButton.addTarget(self, action: #selector(prevTapped), for: .touchUpInside)
        prevButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Next Button
        nextButton.setImage(UIImage(systemName: "chevron.right.circle.fill", withConfiguration: configNav), for: .normal)
        nextButton.tintColor = UIColor.white.withAlphaComponent(0.8)
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        nextButton.translatesAutoresizingMaskIntoConstraints = false
        
        overlay.addSubview(prevButton)
        overlay.addSubview(nextButton)
        
        // Audio Button
        let configAudio = UIImage.SymbolConfiguration(pointSize: 30, weight: .bold)
        audioButton.setImage(UIImage(systemName: "music.note.list", withConfiguration: configAudio), for: .normal)
        audioButton.tintColor = .white
        audioButton.addTarget(self, action: #selector(audioButtonTapped), for: .touchUpInside)
        audioButton.translatesAutoresizingMaskIntoConstraints = false
        overlay.addSubview(audioButton)
        
        // Google AdMob Banner
        if !PremiumManager.shared.isPremium {
            bannerView = BannerView(adSize: AdSizeBanner)
            bannerView.adUnitID = "ca-app-pub-2521590777237351/2873040846" // Your production Ad Unit ID
            bannerView.rootViewController = self
            bannerView.translatesAutoresizingMaskIntoConstraints = false
            bannerView.backgroundColor = UIColor.black.withAlphaComponent(0.3)
            bannerView.layer.cornerRadius = 8
            bannerView.clipsToBounds = true
            overlay.addSubview(bannerView)
            
            // Load ad
            bannerView.load(Request())
        }
        
        var constraints: [NSLayoutConstraint] = [
            prevButton.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            prevButton.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 40),
            
            nextButton.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            nextButton.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -40),
            
            // Audio Button at top right
            audioButton.topAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.topAnchor, constant: 20),
            audioButton.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -20),
            audioButton.widthAnchor.constraint(equalToConstant: 44),
            audioButton.heightAnchor.constraint(equalToConstant: 44)
        ]
        
        if let banner = bannerView {
            constraints.append(contentsOf: [
                banner.bottomAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.bottomAnchor, constant: -8),
                banner.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
                banner.widthAnchor.constraint(equalToConstant: 320),
                banner.heightAnchor.constraint(equalToConstant: 50)
            ])
        }
        
        NSLayoutConstraint.activate(constraints)
    }

    private func playVideo(at index: Int) {
        guard index >= 0 && index < items.count else { return }
        currentIndex = index
        let item = items[index]
        
        guard let url = Bundle.main.url(forResource: item.fileName, withExtension: nil) else {
            print("Video not found: \(item.fileName)")
            return
        }
        
        let playerItem = AVPlayerItem(url: url)
        
        if player == nil {
            player = AVPlayer(playerItem: playerItem)
        } else {
            player?.replaceCurrentItem(with: playerItem)
        }
        player?.play()
        
        updateButtonStates()
    }
    
    private func updateButtonStates() {
        prevButton.isEnabled = currentIndex > 0
        prevButton.alpha = prevButton.isEnabled ? 1.0 : 0.3
        
        nextButton.isEnabled = currentIndex < items.count - 1
        nextButton.alpha = nextButton.isEnabled ? 1.0 : 0.3
    }
    
    // MARK: - Actions
    
    @objc private func prevTapped() {
        guard currentIndex > 0 else { return }
        playVideo(at: currentIndex - 1)
    }
    
    @objc private func nextTapped() {
        guard currentIndex < items.count - 1 else { return }
        playVideo(at: currentIndex + 1)
    }
    
    @objc private func playerDidFinishPlaying(note: NSNotification) {
        guard let item = note.object as? AVPlayerItem, item == player?.currentItem else { return }
        
        if currentIndex < items.count - 1 {
            playVideo(at: currentIndex + 1)
        }
    }
    
    @objc private func audioButtonTapped() {
        player?.pause()
        
        let videoTitle = items[currentIndex].title
        let audioItems = songMediaList.map {
            MediaItem(
                id: $0.id,
                title: $0.title,
                thumbnail: $0.thumbnail,
                fileName: $0.fileName,
                type: .audio
            )
        }
        
        // Find the index of the audio item that matches the current video title
        if let audioIndex = audioItems.firstIndex(where: { $0.title.lowercased().contains(videoTitle.lowercased()) || videoTitle.lowercased().contains($0.title.lowercased()) }) {
            
            if audioIndex >= 30 && !PremiumManager.shared.isPremium {
                let paywall = PaywallViewController()
                paywall.modalPresentationStyle = .overFullScreen
                paywall.modalTransitionStyle = .crossDissolve
                present(paywall, animated: true)
                return
            }
            
            let vc = RhymeDetailViewController(items: audioItems, startIndex: audioIndex)
            vc.modalPresentationStyle = .fullScreen
            
            // Present from the root view controller because this is dismissed
            if let rootVC = view.window?.rootViewController {
                self.dismiss(animated: true) {
                    rootVC.present(vc, animated: true)
                }
            }
        }
    }
}
