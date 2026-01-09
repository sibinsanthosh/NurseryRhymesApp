//
//  RhymeVideoViewcontroller.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 03/01/26.
//


import UIKit
import AVFoundation

final class RhymeVideoViewController: UIViewController {

    // MARK: - Properties
    var videoURL: URL!

    private var player: AVPlayer!
    private var playerLayer: AVPlayerLayer!

    private let playPauseButton = UIButton(type: .system)
    private let seekSlider = UISlider()
    private let volumeSlider = UISlider()
    private let closeButton = UIButton(type: .system)

    private var timeObserver: Any?
    private var isPlaying = true

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        setupPlayer()
        setupCloseButton()
        setupControls()
        setupObservers()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer.frame = view.bounds
    }

    deinit {
        if let observer = timeObserver {
            player.removeTimeObserver(observer)
        }
    }

    // MARK: - Player
    private func setupPlayer() {
        player = AVPlayer(url: videoURL)
        playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspect
        view.layer.addSublayer(playerLayer)
        player.play()
    }

    // MARK: - UI
    private func setupCloseButton() {
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.tintColor = .white
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)

        view.addSubview(closeButton)

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            closeButton.widthAnchor.constraint(equalToConstant: 32),
            closeButton.heightAnchor.constraint(equalToConstant: 32)
        ])
    }

    private func setupControls() {
        playPauseButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
        playPauseButton.tintColor = .white
        playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)

        seekSlider.minimumValue = 0
        seekSlider.addTarget(self, action: #selector(seekChanged), for: .valueChanged)

        volumeSlider.minimumValue = 0
        volumeSlider.maximumValue = 1
        volumeSlider.value = 1
        volumeSlider.addTarget(self, action: #selector(volumeChanged), for: .valueChanged)

        let stack = UIStackView(arrangedSubviews: [
            playPauseButton,
            seekSlider,
            volumeSlider
        ])

        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }

    // MARK: - Observers
    private func setupObservers() {
        let duration = player.currentItem?.asset.duration.seconds ?? 0
        seekSlider.maximumValue = Float(duration)

        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 1, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            self?.seekSlider.value = Float(time.seconds)
        }
    }

    // MARK: - Actions
    @objc private func closeTapped() {
        player.pause()
        dismiss(animated: true)
    }

    @objc private func playPauseTapped() {
        if isPlaying {
            player.pause()
            playPauseButton.setImage(UIImage(systemName: "play.fill"), for: .normal)
        } else {
            player.play()
            playPauseButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
        }
        isPlaying.toggle()
    }

    @objc private func seekChanged() {
        let time = CMTime(seconds: Double(seekSlider.value), preferredTimescale: 600)
        player.seek(to: time)
    }

    @objc private func volumeChanged() {
        player.volume = volumeSlider.value
    }
}
