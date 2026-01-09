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
    }

    // MARK: - Setup

    private func setupUI() {

        contentView.backgroundColor = .clear

        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 16
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.08
        containerView.layer.shadowOffset = CGSize(width: 0, height: 4)
        containerView.layer.shadowRadius = 8
        containerView.translatesAutoresizingMaskIntoConstraints = false

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 12
        imageView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .darkText
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        playIconView.image = UIImage(systemName: "play.circle.fill")
        playIconView.tintColor = .white
        playIconView.contentMode = .scaleAspectFit
        playIconView.translatesAutoresizingMaskIntoConstraints = false
        playIconView.isHidden = true

        containerView.addSubview(imageView)
        containerView.addSubview(playIconView)
        containerView.addSubview(titleLabel)

        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            imageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 8),
            imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            imageView.heightAnchor.constraint(equalTo: containerView.heightAnchor, multiplier: 0.68),

            playIconView.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            playIconView.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
            playIconView.widthAnchor.constraint(equalToConstant: 42),
            playIconView.heightAnchor.constraint(equalToConstant: 42),

            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 6),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -8)
        ])
    }

    // MARK: - Audio Config

    func configureAudio(title: String, imageName: String) {
        titleLabel.text = title
        imageView.image = loadWebPImage(named: imageName)
        playIconView.isHidden = true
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

        // 3. Fallback image (ALWAYS succeeds)
        return UIImage(named: "placeholder")!
    }

    // MARK: - Video Config

    func configureVideo(title: String, thumbnail: UIImage?) {
        titleLabel.text = title
        imageView.image = thumbnail
        playIconView.isHidden = false
    }
}
