//
//  RhymeCell.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 30/12/25.
//

import UIKit

final class RhymeCell: UICollectionViewCell {

    static let id = "RhymeCell"

    // MARK: - UI

    private let containerView = UIView()
    private let imageView = UIImageView()
    private let titleLabel = UILabel()
    private let playIconView = UIImageView()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        titleLabel.text = nil
        playIconView.isHidden = true
        containerView.backgroundColor = .white // Reset
    }

    // MARK: - Setup

    private func setupUI() {

        contentView.backgroundColor = .clear

        // Bouncy card look
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 20
        containerView.layer.cornerCurve = .continuous
        // Softer, colorful shadow
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.shadowOffset = CGSize(width: 0, height: 6)
        containerView.layer.shadowRadius = 10
        containerView.translatesAutoresizingMaskIntoConstraints = false

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 16
        imageView.layer.cornerCurve = .continuous
        imageView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = AppTheme.Fonts.rounded(ofSize: 13, weight: .bold) // Smaller for 3 columns
        titleLabel.textColor = UIColor(red: 0.1, green: 0.2, blue: 0.5, alpha: 1.0) // Deep blue as in screenshot
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        playIconView.image = UIImage(systemName: "play.circle.fill")
        playIconView.tintColor = .white
        playIconView.contentMode = .scaleAspectFit
        playIconView.translatesAutoresizingMaskIntoConstraints = false
        playIconView.isHidden = true
        
        // Add a slight shadow to play icon for visibility
        playIconView.layer.shadowColor = UIColor.black.cgColor
        playIconView.layer.shadowOpacity = 0.3
        playIconView.layer.shadowOffset = CGSize(width: 0, height: 2)
        playIconView.layer.shadowRadius = 4

        containerView.addSubview(imageView)
        containerView.addSubview(playIconView)
        containerView.addSubview(titleLabel)

        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 2),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 2),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -2),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -2),

            imageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 6),
            imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 6),
            imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -6),
            imageView.heightAnchor.constraint(equalTo: containerView.widthAnchor, constant: -12), // Force square image

            playIconView.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            playIconView.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
            playIconView.widthAnchor.constraint(equalToConstant: 40),
            playIconView.heightAnchor.constraint(equalToConstant: 40),

            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 6),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -4),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -4)
        ])
    }
    
    // Animation for touch
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.95, y: 0.95) : .identity
            }
        }
    }

    // MARK: - Audio Config

    func configureAudio(title: String, imageName: String, index: Int) {
        titleLabel.text = title
        imageView.image = loadWebPImage(named: imageName)
        playIconView.isHidden = true
        
        // Apply aesthetic pastel background based on index
        containerView.backgroundColor = AppTheme.Colors.pastel(for: index)
    }
    
    func loadWebPImage(named name: String) -> UIImage {
        
        // 1. Try loading from Asset Catalog first (BEST)
        if let image = UIImage(named: name) {
            return image
        }

        // 2. Try loading raw webp from bundle
        if let url = Bundle.main.url(forResource: name, withExtension: "webp"),
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) {
            return image
        }
        
        // 3. Try loading raw png from bundle (Fallback for new assets)
        if let url = Bundle.main.url(forResource: name, withExtension: "png"),
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) {
            return image
        }

        // 4. Fallback image (ALWAYS succeeds)
        return UIImage(named: "placeholder") ?? UIImage()
    }

    // MARK: - Video Config

    func configureVideo(title: String, thumbnail: UIImage?, index: Int) {
        titleLabel.text = title
        imageView.image = thumbnail
        playIconView.isHidden = false
        
        // Apply aesthetic pastel background based on index (offset by some number to vary from audio)
        containerView.backgroundColor = AppTheme.Colors.pastel(for: index + 3)
    }

    // MARK: - Game Config

    func configureGame(title: String, imageName: String, index: Int) {
        titleLabel.text = title
        imageView.image = loadWebPImage(named: imageName)
        playIconView.isHidden = true
        
        // Apply aesthetic pastel background based on index (offset to vary from others)
        containerView.backgroundColor = AppTheme.Colors.pastel(for: index + 6)
    }
}
