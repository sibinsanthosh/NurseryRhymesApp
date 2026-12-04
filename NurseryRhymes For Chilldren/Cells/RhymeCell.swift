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

    private let containerView   = UIView()
    private let imageView       = UIImageView()
    private let titleLabel      = UILabel()
    private let playIconView    = UIImageView()
    private let lockIconView    = UIImageView()
    
    // Game-mode exclusive views
    private let gameEmojiLabel  = UILabel()
    private let gameBadge       = UIView()
    private let gameBadgeLabel  = UILabel()
    private var gradientLayer   = CAGradientLayer()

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
        imageView.image          = nil
        imageView.alpha          = 1.0
        imageView.isHidden       = false
        titleLabel.text          = nil
        titleLabel.textColor     = UIColor(red: 0.1, green: 0.2, blue: 0.5, alpha: 1.0)
        playIconView.isHidden    = true
        lockIconView.isHidden    = true
        gameEmojiLabel.isHidden  = true
        gameBadge.isHidden       = true
        gradientLayer.colors     = nil
        containerView.backgroundColor = .white
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
    }

    // MARK: - Setup

    private func setupUI() {
        contentView.backgroundColor = .clear

        // Card base
        containerView.backgroundColor    = .white
        containerView.layer.cornerRadius = 22
        containerView.layer.cornerCurve  = .continuous
        containerView.layer.shadowColor  = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.12
        containerView.layer.shadowOffset = CGSize(width: 0, height: 6)
        containerView.layer.shadowRadius = 12
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        // Gradient layer (used for game cells)
        gradientLayer.cornerRadius = 22
        gradientLayer.cornerCurve  = .continuous
        containerView.layer.insertSublayer(gradientLayer, at: 0)

        imageView.contentMode            = .scaleAspectFill
        imageView.clipsToBounds          = true
        imageView.layer.cornerRadius     = 16
        imageView.layer.cornerCurve      = .continuous
        imageView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font          = AppTheme.Fonts.rounded(ofSize: 13, weight: .bold)
        titleLabel.textColor     = UIColor(red: 0.1, green: 0.2, blue: 0.5, alpha: 1.0)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        playIconView.image                = UIImage(systemName: "play.circle.fill")
        playIconView.tintColor            = .white
        playIconView.contentMode          = .scaleAspectFit
        playIconView.isHidden             = true
        playIconView.layer.shadowColor    = UIColor.black.cgColor
        playIconView.layer.shadowOpacity  = 0.3
        playIconView.layer.shadowOffset   = CGSize(width: 0, height: 2)
        playIconView.layer.shadowRadius   = 4
        playIconView.translatesAutoresizingMaskIntoConstraints = false
        
        lockIconView.image               = UIImage(systemName: "lock.fill")
        lockIconView.tintColor           = .white
        lockIconView.contentMode         = .scaleAspectFit
        lockIconView.isHidden            = true
        lockIconView.layer.shadowColor   = UIColor.black.cgColor
        lockIconView.layer.shadowOpacity = 0.5
        lockIconView.layer.shadowOffset  = CGSize(width: 0, height: 2)
        lockIconView.layer.shadowRadius  = 4
        lockIconView.translatesAutoresizingMaskIntoConstraints = false
        
        // Game emoji (big centered)
        gameEmojiLabel.font          = .systemFont(ofSize: 60)
        gameEmojiLabel.textAlignment = .center
        gameEmojiLabel.isHidden      = true
        gameEmojiLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // "Tap to Play" badge
        gameBadge.backgroundColor    = UIColor.white.withAlphaComponent(0.30)
        gameBadge.layer.cornerRadius = 12
        gameBadge.isHidden           = true
        gameBadge.translatesAutoresizingMaskIntoConstraints = false
        
        gameBadgeLabel.font          = AppTheme.Fonts.rounded(ofSize: 11, weight: .bold)
        gameBadgeLabel.textColor     = .white
        gameBadgeLabel.text          = "▶ TAP TO PLAY"
        gameBadgeLabel.textAlignment = .center
        gameBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        gameBadge.addSubview(gameBadgeLabel)

        containerView.addSubview(imageView)
        containerView.addSubview(playIconView)
        containerView.addSubview(lockIconView)
        containerView.addSubview(gameEmojiLabel)
        containerView.addSubview(gameBadge)
        containerView.addSubview(titleLabel)
        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            imageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 8),
            imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            imageView.heightAnchor.constraint(equalTo: containerView.widthAnchor, constant: -16),

            playIconView.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            playIconView.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
            playIconView.widthAnchor.constraint(equalToConstant: 40),
            playIconView.heightAnchor.constraint(equalToConstant: 40),
            
            lockIconView.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            lockIconView.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
            lockIconView.widthAnchor.constraint(equalToConstant: 36),
            lockIconView.heightAnchor.constraint(equalToConstant: 36),

            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 7),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -4),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -6),
            
            // Game emoji — vertically centered in upper 65% of card
            gameEmojiLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            gameEmojiLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor, constant: -24),
            
            // "Tap to Play" badge — bottom area
            gameBadge.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -14),
            gameBadge.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            gameBadge.heightAnchor.constraint(equalToConstant: 26),
            
            gameBadgeLabel.topAnchor.constraint(equalTo: gameBadge.topAnchor, constant: 4),
            gameBadgeLabel.bottomAnchor.constraint(equalTo: gameBadge.bottomAnchor, constant: -4),
            gameBadgeLabel.leadingAnchor.constraint(equalTo: gameBadge.leadingAnchor, constant: 10),
            gameBadgeLabel.trailingAnchor.constraint(equalTo: gameBadge.trailingAnchor, constant: -10)
        ])
    }
    
    // MARK: - Spring Bounce on Highlight
    
    override var isHighlighted: Bool {
        didSet {
            if isHighlighted {
                UIView.animate(withDuration: 0.10, delay: 0, options: .curveEaseOut) {
                    self.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
                }
            } else {
                UIView.animate(
                    withDuration: 0.40,
                    delay: 0,
                    usingSpringWithDamping: 0.45,
                    initialSpringVelocity: 8,
                    options: []
                ) {
                    self.transform = .identity
                }
            }
        }
    }

    // MARK: - Audio Config

    func configureAudio(title: String, imageName: String, index: Int, isLocked: Bool = false) {
        imageView.isHidden      = false
        gameEmojiLabel.isHidden = true
        gameBadge.isHidden      = true
        
        titleLabel.text      = title
        titleLabel.textColor = UIColor(red: 0.1, green: 0.2, blue: 0.5, alpha: 1.0)
        imageView.image      = loadWebPImage(named: imageName)
        playIconView.isHidden = true
        lockIconView.isHidden = !isLocked
        imageView.alpha       = isLocked ? 0.6 : 1.0
        gradientLayer.colors  = nil
        containerView.backgroundColor = AppTheme.Colors.pastel(for: index)
    }
    
    func loadWebPImage(named name: String) -> UIImage {
        if let image = UIImage(named: name) { return image }
        if let url = Bundle.main.url(forResource: name, withExtension: "webp"),
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) { return image }
        if let url = Bundle.main.url(forResource: name, withExtension: "png"),
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) { return image }
        return UIImage(named: "placeholder") ?? UIImage()
    }

    // MARK: - Video Config

    func configureVideo(title: String, thumbnail: UIImage?, index: Int) {
        imageView.isHidden      = false
        gameEmojiLabel.isHidden = true
        gameBadge.isHidden      = true
        
        titleLabel.text       = title
        titleLabel.textColor  = UIColor(red: 0.1, green: 0.2, blue: 0.5, alpha: 1.0)
        imageView.image       = thumbnail
        imageView.alpha       = 1.0
        playIconView.isHidden = false
        lockIconView.isHidden = true
        gradientLayer.colors  = nil
        containerView.backgroundColor = AppTheme.Colors.pastel(for: index + 3)
    }

    // MARK: - Game Config (vibrant emoji cards)

    func configureGame(title: String, imageName: String, index: Int) {
        // Hide the image view — use emoji + gradient instead
        imageView.isHidden      = true
        playIconView.isHidden   = true
        lockIconView.isHidden   = true
        gameEmojiLabel.isHidden = false
        gameBadge.isHidden      = true
        
        titleLabel.text      = title
        titleLabel.textColor = .white
        titleLabel.font      = AppTheme.Fonts.rounded(ofSize: 22, weight: .heavy)
        
        // Per-game emoji and gradient palette
        let gameConfigs: [(emoji: String, colors: [CGColor])] = [
            (
                "🎈",
                [UIColor(red: 1.00, green: 0.35, blue: 0.55, alpha: 1.0).cgColor,
                 UIColor(red: 0.90, green: 0.20, blue: 0.80, alpha: 1.0).cgColor]
            ),
            (
                "🎨",
                [UIColor(red: 1.00, green: 0.60, blue: 0.10, alpha: 1.0).cgColor,
                 UIColor(red: 1.00, green: 0.30, blue: 0.20, alpha: 1.0).cgColor]
            ),
            (
                "🧩",
                [UIColor(red: 0.30, green: 0.60, blue: 1.00, alpha: 1.0).cgColor,
                 UIColor(red: 0.50, green: 0.20, blue: 0.95, alpha: 1.0).cgColor]
            ),
            (
                "⭐️",
                [UIColor(red: 0.20, green: 0.85, blue: 0.55, alpha: 1.0).cgColor,
                 UIColor(red: 0.00, green: 0.65, blue: 0.80, alpha: 1.0).cgColor]
            )
        ]
        
        let config = gameConfigs[index % gameConfigs.count]
        gameEmojiLabel.text = config.emoji
        
        gradientLayer.colors      = config.colors
        gradientLayer.startPoint  = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint    = CGPoint(x: 1, y: 1)
        containerView.backgroundColor = .clear
        
        // Colored shadow matching card
        containerView.layer.shadowColor = config.colors.first.flatMap { UIColor(cgColor: $0) }?.cgColor ?? UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.40
        containerView.layer.shadowRadius  = 14
        
        setNeedsLayout()
        layoutIfNeeded()
    }
}
