//
//  RhymeDetailViewController.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 01/01/26.
//

import UIKit
import AVFoundation

final class RhymeDetailViewController: UIViewController {

    private let items: [MediaItem]
    private var currentIndex: Int
    private var audioPlayer: AVAudioPlayer?

    // MARK: UI
    private let closeButton = UIButton(type: .system)
    private let imageContainer = UIView()
    private let imageView = UIImageView()
    private let titleLabel = UILabel()

    private let controlsStack = UIStackView()
    private let favButton = UIButton(type: .system)
    private let prevButton = UIButton(type: .system)
    private let playPauseButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)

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
        view.backgroundColor = .systemBackground

        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        closeButton.translatesAutoresizingMaskIntoConstraints = false

        imageContainer.layer.cornerRadius = 24
        imageContainer.clipsToBounds = true
        imageContainer.translatesAutoresizingMaskIntoConstraints = false

        imageView.contentMode = .scaleAspectFill
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageContainer.addSubview(imageView)
        
        let imageName = addR(afterFirstLetter: items[currentIndex].thumbnail)
        imageView.image = UIImage(named: imageName)

        titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        favButton.setImage(UIImage(systemName: "heart"), for: .normal)
        prevButton.setImage(UIImage(systemName: "backward.fill"), for: .normal)
        playPauseButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
        nextButton.setImage(UIImage(systemName: "forward.fill"), for: .normal)

        [favButton, prevButton, playPauseButton, nextButton].forEach {
            $0.tintColor = .systemPurple
        }

        prevButton.addTarget(self, action: #selector(prevTapped), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)

        controlsStack.axis = .horizontal
        controlsStack.spacing = 28
        controlsStack.translatesAutoresizingMaskIntoConstraints = false
        controlsStack.addArrangedSubview(favButton)
        controlsStack.addArrangedSubview(prevButton)
        controlsStack.addArrangedSubview(playPauseButton)
        controlsStack.addArrangedSubview(nextButton)

        view.addSubview(closeButton)
        view.addSubview(imageContainer)
        view.addSubview(titleLabel)
        view.addSubview(controlsStack)

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            imageContainer.topAnchor.constraint(equalTo: closeButton.bottomAnchor, constant: 16),
            imageContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            imageContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            imageContainer.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.55),

            imageView.topAnchor.constraint(equalTo: imageContainer.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: imageContainer.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: imageContainer.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: imageContainer.trailingAnchor),

            titleLabel.topAnchor.constraint(equalTo: imageContainer.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            controlsStack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            controlsStack.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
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

        audioPlayer?.stop()
        guard let url = Bundle.main.url(forResource: item.fileName, withExtension: nil) else { return }
        audioPlayer = try? AVAudioPlayer(contentsOf: url)
        audioPlayer?.play()

        playPauseButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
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

        if player.isPlaying {
            player.pause()
            playPauseButton.setImage(UIImage(systemName: "play.fill"), for: .normal)
        } else {
            player.play()
            playPauseButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
        }
    }

    // MARK: Animation
    private func animateImage() {
        imageContainer.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
        UIView.animate(withDuration: 0.3) {
            self.imageContainer.transform = .identity
        }
    }
}
