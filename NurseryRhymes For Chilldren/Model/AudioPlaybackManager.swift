//
//  AudioPlaybackManager.swift
//  NurseryRhymes For Chilldren
//
//  Created by Assistant on 24/09/26.
//

import UIKit
import AVFoundation
import MediaPlayer

protocol AudioPlaybackManagerDelegate: AnyObject {
    func audioPlaybackManager(_ manager: AudioPlaybackManager, didChangeTrack item: MediaItem, at index: Int)
    func audioPlaybackManager(_ manager: AudioPlaybackManager, didChangePlaybackState isPlaying: Bool)
    func audioPlaybackManagerDidRequestPaywall(_ manager: AudioPlaybackManager)
    func audioPlaybackManagerShouldPresentInterstitialAd(_ manager: AudioPlaybackManager, completion: @escaping () -> Void)
}

final class AudioPlaybackManager: NSObject, AVAudioPlayerDelegate {

    static let shared = AudioPlaybackManager()

    weak var delegate: AudioPlaybackManagerDelegate?

    private(set) var items: [MediaItem] = []
    private(set) var currentIndex: Int = 0
    private(set) var audioPlayer: AVAudioPlayer?

    var currentItem: MediaItem? {
        guard currentIndex >= 0 && currentIndex < items.count else { return nil }
        return items[currentIndex]
    }

    var isPlaying: Bool {
        return audioPlayer?.isPlaying ?? false
    }

    private static var rhymesPlayedCounter = 0
    private var isInterrupted = false

    private override init() {
        super.init()
        setupAudioSession()
        setupRemoteCommandCenter()
        setupNotificationObservers()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        teardownRemoteCommandCenter()
    }

    // MARK: - Audio Session Setup

    func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.allowAirPlay, .allowBluetooth, .allowBluetoothA2DP])
            try session.setActive(true)
        } catch {
            print("AudioPlaybackManager: Failed to configure AVAudioSession: \(error)")
        }
        UIApplication.shared.beginReceivingRemoteControlEvents()
    }

    // MARK: - Notifications (Interruptions & Route Changes)

    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioInterruption(_:)),
            name: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance()
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange(_:)),
            name: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance()
        )
    }

    @objc private func handleAudioInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

        switch type {
        case .began:
            isInterrupted = true
            updateNowPlayingPlaybackState()
            notifyPlaybackState()
        case .ended:
            guard isInterrupted else { return }
            isInterrupted = false
            let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            if options.contains(.shouldResume) {
                play()
            }
        @unknown default:
            break
        }
    }

    @objc private func handleRouteChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else { return }

        // Pause if headphones or bluetooth device disconnected
        if reason == .oldDeviceUnavailable {
            pause()
        }
    }

    // MARK: - Playback Control

    func startPlayback(items: [MediaItem], startIndex: Int) {
        self.items = items
        self.currentIndex = startIndex
        loadAndPlayCurrentItem()
    }

    func loadAndPlayCurrentItem() {
        guard let item = currentItem else { return }

        audioPlayer?.stop()
        audioPlayer = nil

        guard let url = Bundle.main.url(forResource: item.fileName, withExtension: nil) else {
            print("AudioPlaybackManager: File not found \(item.fileName)")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
        } catch {
            print("AudioPlaybackManager: Failed to initialize AVAudioPlayer: \(error)")
            return
        }

        // Notify track changed
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.delegate?.audioPlaybackManager(self, didChangeTrack: item, at: self.currentIndex)
        }

        // Check if an interstitial ad should be presented (only when app is active)
        if !PremiumManager.shared.isPremium {
            Self.rhymesPlayedCounter += 1
            if Self.rhymesPlayedCounter % 3 == 0 && UIApplication.shared.applicationState == .active {
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.delegate?.audioPlaybackManagerShouldPresentInterstitialAd(self) { [weak self] in
                        self?.resumePlaybackInternal()
                    }
                }
                return
            }
        }

        resumePlaybackInternal()
    }

    private func resumePlaybackInternal() {
        setupAudioSession()
        audioPlayer?.play()
        updateNowPlayingInfo()
        updateRemoteCommandStates()
        notifyPlaybackState()
    }

    func play() {
        setupAudioSession()
        audioPlayer?.play()
        updateNowPlayingPlaybackState()
        updateRemoteCommandStates()
        notifyPlaybackState()
    }

    func pause() {
        audioPlayer?.pause()
        updateNowPlayingPlaybackState()
        updateRemoteCommandStates()
        notifyPlaybackState()
    }

    func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }

    func next() {
        guard canPlayNext() else {
            if currentIndex + 1 >= 30 && !PremiumManager.shared.isPremium {
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.delegate?.audioPlaybackManagerDidRequestPaywall(self)
                }
            }
            return
        }

        currentIndex += 1
        loadAndPlayCurrentItem()
    }

    func previous() {
        // If played more than 3 seconds, restart current track
        if (audioPlayer?.currentTime ?? 0) > 3.0 {
            seek(to: 0)
            play()
            return
        }

        if currentIndex > 0 {
            currentIndex -= 1
            loadAndPlayCurrentItem()
        } else {
            seek(to: 0)
            play()
        }
    }

    func seek(to time: TimeInterval) {
        audioPlayer?.currentTime = time
        updateNowPlayingPlaybackState()
    }

    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
        clearNowPlayingInfo()
        notifyPlaybackState()
    }

    func canPlayNext() -> Bool {
        guard currentIndex < items.count - 1 else { return false }
        if currentIndex + 1 >= 30 && !PremiumManager.shared.isPremium {
            return false
        }
        return true
    }

    private func notifyPlaybackState() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.delegate?.audioPlaybackManager(self, didChangePlaybackState: self.isPlaying)
            UIApplication.shared.isIdleTimerDisabled = self.isPlaying
        }
    }

    // MARK: - AVAudioPlayerDelegate

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        guard flag else { return }

        if canPlayNext() {
            next()
        } else {
            // Track reached end and cannot advance
            updateNowPlayingPlaybackState()
            notifyPlaybackState()
            if currentIndex + 1 >= 30 && !PremiumManager.shared.isPremium && UIApplication.shared.applicationState == .active {
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.delegate?.audioPlaybackManagerDidRequestPaywall(self)
                }
            }
        }
    }

    // MARK: - Now Playing & Dynamic Island Integration

    func updateNowPlayingInfo() {
        guard let item = currentItem else {
            clearNowPlayingInfo()
            return
        }

        var nowPlayingInfo = [String: Any]()
        nowPlayingInfo[MPMediaItemPropertyTitle] = item.title
        nowPlayingInfo[MPMediaItemPropertyArtist] = "Nursery Rhymes"
        nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = "Kids Nursery Rhymes"
        nowPlayingInfo[MPNowPlayingInfoPropertyMediaType] = MPNowPlayingInfoMediaType.audio.rawValue

        if let player = audioPlayer {
            nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = player.duration
            nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = player.currentTime
            nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = player.isPlaying ? 1.0 : 0.0
            nowPlayingInfo[MPNowPlayingInfoPropertyDefaultPlaybackRate] = 1.0
        }

        if let artwork = getArtwork(for: item) {
            nowPlayingInfo[MPMediaItemPropertyArtwork] = artwork
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }

    private func updateNowPlayingPlaybackState() {
        guard var nowPlayingInfo = MPNowPlayingInfoCenter.default().nowPlayingInfo else {
            updateNowPlayingInfo()
            return
        }

        if let player = audioPlayer {
            nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = player.duration
            nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = player.currentTime
            nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = player.isPlaying ? 1.0 : 0.0
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }

    private func clearNowPlayingInfo() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    private func getArtwork(for item: MediaItem) -> MPMediaItemArtwork? {
        let roundName = addR(afterFirstLetter: item.thumbnail)
        let image = UIImage(named: roundName)
            ?? UIImage(named: item.thumbnail)
            ?? UIImage(named: "AppIcon")
            ?? UIImage(systemName: "music.note")

        guard let validImage = image else { return nil }
        let size = validImage.size.width > 0 ? validImage.size : CGSize(width: 300, height: 300)
        return MPMediaItemArtwork(boundsSize: size) { _ in
            return validImage
        }
    }

    private func addR(afterFirstLetter name: String) -> String {
        guard let first = name.first else { return name }
        let rest = name.dropFirst()
        return "\(first)r\(rest)"
    }

    // MARK: - Remote Command Center (Dynamic Island, Lock Screen, Control Center)

    private func setupRemoteCommandCenter() {
        let commandCenter = MPRemoteCommandCenter.shared()

        commandCenter.playCommand.isEnabled = true
        commandCenter.playCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            self.play()
            return .success
        }

        commandCenter.pauseCommand.isEnabled = true
        commandCenter.pauseCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            self.pause()
            return .success
        }

        commandCenter.togglePlayPauseCommand.isEnabled = true
        commandCenter.togglePlayPauseCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            self.togglePlayPause()
            return .success
        }

        commandCenter.nextTrackCommand.isEnabled = true
        commandCenter.nextTrackCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            if self.canPlayNext() {
                self.next()
                return .success
            }
            return .noActionableNowPlayingItem
        }

        commandCenter.previousTrackCommand.isEnabled = true
        commandCenter.previousTrackCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            self.previous()
            return .success
        }

        commandCenter.changePlaybackPositionCommand.isEnabled = true
        commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let self = self,
                  let positionEvent = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            self.seek(to: positionEvent.positionTime)
            return .success
        }
    }

    private func updateRemoteCommandStates() {
        let commandCenter = MPRemoteCommandCenter.shared()
        commandCenter.playCommand.isEnabled = true
        commandCenter.pauseCommand.isEnabled = true
        commandCenter.togglePlayPauseCommand.isEnabled = true
        commandCenter.nextTrackCommand.isEnabled = canPlayNext()
        commandCenter.previousTrackCommand.isEnabled = currentIndex > 0 || (audioPlayer?.currentTime ?? 0) > 3.0
        commandCenter.changePlaybackPositionCommand.isEnabled = true
    }

    private func teardownRemoteCommandCenter() {
        let commandCenter = MPRemoteCommandCenter.shared()
        commandCenter.playCommand.removeTarget(nil)
        commandCenter.pauseCommand.removeTarget(nil)
        commandCenter.togglePlayPauseCommand.removeTarget(nil)
        commandCenter.nextTrackCommand.removeTarget(nil)
        commandCenter.previousTrackCommand.removeTarget(nil)
        commandCenter.changePlaybackPositionCommand.removeTarget(nil)
    }
}
