//
//  ViewController.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 30/12/25.
//


//

import UIKit
import AVFoundation

// MARK: - Models

enum MediaMode {
    case audio
    case video
}

struct VideoItem {
    let id: Int
    let title: String
    let fileName: String
}

// MARK: - ViewController

final class NurseryHomeViewController: UIViewController {

    private var collectionView: UICollectionView!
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

    // MARK: - UI

    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let segmentView = UIStackView()
    private let audiosButton = UIButton(type: .system)
    private let videosButton = UIButton(type: .system)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        setupHeader()
        setupSegment()
        setupCollectionView()
    }

    // MARK: - Header

    private func setupHeader() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = .systemTeal

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Nursery Rhymes"
        titleLabel.textColor = .white
        titleLabel.font = .boldSystemFont(ofSize: 20)

        headerView.addSubview(titleLabel)
        view.addSubview(headerView)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 100),

            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
        ])
    }

    // MARK: - Segment

    private func setupSegment() {
        segmentView.axis = .horizontal
        segmentView.distribution = .fillEqually
        segmentView.translatesAutoresizingMaskIntoConstraints = false

        audiosButton.setTitle("Audios", for: .normal)
        videosButton.setTitle("Videos", for: .normal)

        audiosButton.setTitleColor(.white, for: .normal)
        videosButton.setTitleColor(.white.withAlphaComponent(0.6), for: .normal)

        audiosButton.addTarget(self, action: #selector(showAudios), for: .touchUpInside)
        videosButton.addTarget(self, action: #selector(showVideos), for: .touchUpInside)

        segmentView.addArrangedSubview(audiosButton)
        segmentView.addArrangedSubview(videosButton)

        headerView.addSubview(segmentView)

        NSLayoutConstraint.activate([
            segmentView.bottomAnchor.constraint(equalTo: headerView.bottomAnchor),
            segmentView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            segmentView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            segmentView.heightAnchor.constraint(equalToConstant: 36)
        ])
    }

    @objc private func showAudios() {
        currentMode = .audio
        audiosButton.setTitleColor(.white, for: .normal)
        videosButton.setTitleColor(.white.withAlphaComponent(0.6), for: .normal)
        collectionView.reloadData()
    }

    @objc private func showVideos() {
        currentMode = .video
        videosButton.setTitleColor(.white, for: .normal)
        audiosButton.setTitleColor(.white.withAlphaComponent(0.6), for: .normal)
        collectionView.reloadData()
    }

    // MARK: - CollectionView

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear

        collectionView.register(RhymeCell.self, forCellWithReuseIdentifier: RhymeCell.id)
        collectionView.dataSource = self
        collectionView.delegate = self

        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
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
        currentMode == .audio ? audioItems.count : videoItems.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: RhymeCell.id,
            for: indexPath
        ) as! RhymeCell

        if currentMode == .audio {
            let item = audioItems[indexPath.item]
            cell.configureAudio(title: item.title, imageName: item.thumbnail)
        } else {
            let video = videoItems[indexPath.item]
            let thumbnail = generateThumbnail(for: video.fileName)
            cell.configureVideo(title: video.title, thumbnail: thumbnail)
        }

        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let width = (collectionView.frame.width - 16) / 2
        return CGSize(width: width, height: width * 1.25)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {

        if currentMode == .audio {
            let vc = RhymeDetailViewController(items: audioItems, startIndex: indexPath.item)
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        } else {
            let video = videoItems[indexPath.item]
            let vc = RhymeVideoViewController()
            vc.videoURL = Bundle.main.url(forResource: video.fileName, withExtension: nil)
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        }
    }
}
