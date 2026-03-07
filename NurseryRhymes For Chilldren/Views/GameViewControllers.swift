//
//  GameViewControllers.swift
//  NurseryRhymes For Chilldren
//
//  Created by Antigravity on 05/03/26.
//

import UIKit
import AVFoundation

// MARK: - Game Completion View
class GameCompletionView: UIView {
    let container = UIView()
    let trophyLabel = UILabel()
    let scoreLabel = UILabel()
    let restartButton = UIButton(type: .system)
    let exitButton = UIButton(type: .system)
    
    var onRestart: (() -> Void)?
    var onExit: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        backgroundColor = UIColor.black.withAlphaComponent(0.6)
        
        container.backgroundColor = .white
        container.layer.cornerRadius = 30
        container.translatesAutoresizingMaskIntoConstraints = false
        addSubview(container)
        
        trophyLabel.text = "🏆"
        trophyLabel.font = .systemFont(ofSize: 80)
        trophyLabel.textAlignment = .center
        trophyLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(trophyLabel)
        
        let wellDoneLabel = UILabel()
        wellDoneLabel.text = "WELL DONE!"
        wellDoneLabel.font = AppTheme.Fonts.rounded(ofSize: 32, weight: .black)
        wellDoneLabel.textColor = AppTheme.Colors.accent
        wellDoneLabel.textAlignment = .center
        wellDoneLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(wellDoneLabel)
        
        scoreLabel.font = AppTheme.Fonts.rounded(ofSize: 22, weight: .bold)
        scoreLabel.textColor = .darkGray
        scoreLabel.textAlignment = .center
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(scoreLabel)
        
        restartButton.setTitle("Play Again", for: .normal)
        restartButton.backgroundColor = .systemBlue
        restartButton.setTitleColor(.white, for: .normal)
        restartButton.titleLabel?.font = AppTheme.Fonts.rounded(ofSize: 22, weight: .black)
        restartButton.layer.cornerRadius = 25
        restartButton.layer.shadowColor = UIColor.systemBlue.cgColor
        restartButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        restartButton.layer.shadowOpacity = 0.3
        restartButton.layer.shadowRadius = 8
        restartButton.translatesAutoresizingMaskIntoConstraints = false
        restartButton.addTarget(self, action: #selector(restartTapped), for: .touchUpInside)
        container.addSubview(restartButton)
        
        exitButton.setTitle("Exit", for: .normal)
        exitButton.backgroundColor = .systemGray5
        exitButton.setTitleColor(.darkGray, for: .normal)
        exitButton.titleLabel?.font = AppTheme.Fonts.rounded(ofSize: 18, weight: .bold)
        exitButton.layer.cornerRadius = 20
        exitButton.translatesAutoresizingMaskIntoConstraints = false
        exitButton.addTarget(self, action: #selector(exitTapped), for: .touchUpInside)
        container.addSubview(exitButton)
        
        NSLayoutConstraint.activate([
            container.centerXAnchor.constraint(equalTo: centerXAnchor),
            container.centerYAnchor.constraint(equalTo: centerYAnchor),
            container.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.8),
            container.heightAnchor.constraint(equalToConstant: 420),
            
            trophyLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 40),
            trophyLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            wellDoneLabel.topAnchor.constraint(equalTo: trophyLabel.bottomAnchor, constant: 10),
            wellDoneLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            scoreLabel.topAnchor.constraint(equalTo: wellDoneLabel.bottomAnchor, constant: 10),
            scoreLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            restartButton.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 40),
            restartButton.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            restartButton.widthAnchor.constraint(equalToConstant: 200),
            restartButton.heightAnchor.constraint(equalToConstant: 50),
            
            exitButton.topAnchor.constraint(equalTo: restartButton.bottomAnchor, constant: 15),
            exitButton.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            exitButton.widthAnchor.constraint(equalToConstant: 120),
            exitButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    @objc func restartTapped() { onRestart?() }
    @objc func exitTapped() { onExit?() }
    
    func show(score: Int, in view: UIView) {
        scoreLabel.text = "You scored \(score) points!"
        alpha = 0
        frame = view.bounds
        view.addSubview(self)
        UIView.animate(withDuration: 0.3) { self.alpha = 1 }
        
        // Add a little pop animation
        container.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        UIView.animate(withDuration: 0.5, delay: 0.1, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.3, options: .curveEaseOut) {
            self.container.transform = .identity
        }
    }
}

// MARK: - Base Game ViewController
class BaseGameViewController: UIViewController {
    let closeButton = UIButton(type: .system)
    let completionView = GameCompletionView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupCloseButton()
        
        completionView.onRestart = { [weak self] in
            self?.completionView.removeFromSuperview()
            self?.restartGame()
        }
        completionView.onExit = { [weak self] in
            self?.dismiss(animated: true)
        }
    }
    
    func setupCloseButton() {
        closeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        closeButton.tintColor = .systemGray
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)
        
        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            closeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            closeButton.widthAnchor.constraint(equalToConstant: 44),
            closeButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    @objc func closeTapped() { dismiss(animated: true) }
    func restartGame() { /* To be overridden */ }
    func showCompletion(score: Int) {
        completionView.show(score: score, in: self.view)
    }
}

// MARK: - 1. Balloon Pop
final class BalloonPopViewController: BaseGameViewController {
    private var score = 0
    private var balloonsPopped = 0
    private let targetScore = 15
    private let scoreLabel = UILabel()
    private var timer: Timer?
    private var popPlayer: AVAudioPlayer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.Colors.pastelBlue
        setupScoreLabel()
        setupAudio()
        
        // Add tap gesture for robust hit testing during animation
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleViewTap(_:)))
        view.addGestureRecognizer(tap)
        
        startGame()
    }
    
    private func setupAudio() {
        guard let url = Bundle.main.url(forResource: "pop", withExtension: "m4a") else { return }
        popPlayer = try? AVAudioPlayer(contentsOf: url)
        popPlayer?.prepareToPlay()
    }
    
    private func setupScoreLabel() {
        scoreLabel.font = AppTheme.Fonts.rounded(ofSize: 24, weight: .bold)
        scoreLabel.textColor = .white
        scoreLabel.text = "Score: 0 / \(targetScore)"
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scoreLabel)
        
        NSLayoutConstraint.activate([
            scoreLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            scoreLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    override func restartGame() {
        score = 0
        balloonsPopped = 0
        scoreLabel.text = "Score: 0 / \(targetScore)"
        // Remove any existing balloons
        for subview in view.subviews where subview.tag == 100 {
            subview.removeFromSuperview()
        }
        startGame()
    }
    
    private func startGame() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
            self?.spawnBalloon()
        }
    }
    
    private func spawnBalloon() {
        let colors: [UIColor] = [.systemRed, .systemBlue, .systemGreen, .systemYellow, .systemPurple, .systemOrange]
        let balloon = UIView()
        balloon.backgroundColor = colors.randomElement()
        balloon.tag = 100 // Use tag to identify balloons
        
        let width: CGFloat = 80 // Slightly larger for easier tapping
        let x = CGFloat.random(in: 20...(view.bounds.width - width - 20))
        balloon.frame = CGRect(x: x, y: view.bounds.height, width: width, height: width * 1.25)
        balloon.layer.cornerRadius = width / 2
        
        // Add balloon string
        let string = UIView(frame: CGRect(x: width/2 - 1, y: width*1.2, width: 2, height: 40))
        string.backgroundColor = .white.withAlphaComponent(0.5)
        balloon.addSubview(string)
        
        view.addSubview(balloon)
        
        UIView.animate(withDuration: 5.0, delay: 0, options: [.curveLinear, .allowUserInteraction]) {
            balloon.frame.origin.y = -200
        } completion: { _ in
            balloon.removeFromSuperview()
        }
    }
    
    @objc private func handleViewTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: view)
        
        // Hit test against the presentation layer of each balloon
        for subview in view.subviews where subview.tag == 100 {
            if let presentationFrame = subview.layer.presentation()?.frame {
                // Expand the hit area slightly for kid-friendly interaction
                let expandedFrame = presentationFrame.insetBy(dx: -15, dy: -15)
                
                if expandedFrame.contains(location) {
                    popBalloon(subview)
                    return // Only pop one balloon per tap
                }
            }
        }
    }
    
    private func popBalloon(_ balloon: UIView) {
        if balloonsPopped >= targetScore { return }
        
        balloonsPopped += 1
        score += 10
        scoreLabel.text = "Score: \(balloonsPopped) / \(targetScore)"
        
        // Play sound
        if let player = popPlayer {
            if player.isPlaying { player.stop() }
            player.currentTime = 0
            player.play()
        }
        
        // Pop animation
        UIView.animate(withDuration: 0.1, animations: {
            balloon.transform = CGAffineTransform(scaleX: 1.8, y: 1.8)
            balloon.alpha = 0
        }) { _ in
            balloon.removeFromSuperview()
        }
        
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        if balloonsPopped >= targetScore {
            timer?.invalidate()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.showCompletion(score: self.score)
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer?.invalidate()
    }
}

// MARK: - 2. Color Tap
final class ColorTapViewController: BaseGameViewController {
    private let targetLabel = UILabel()
    private let scoreLabel = UILabel()
    private let colorsGrid = UIStackView()
    
    // Curated vibrant colors for children
    private let colorData: [(name: String, color: UIColor)] = [
        ("Red", UIColor(red: 1.0, green: 0.35, blue: 0.35, alpha: 1.0)),
        ("Blue", UIColor(red: 0.35, green: 0.65, blue: 1.0, alpha: 1.0)),
        ("Green", UIColor(red: 0.35, green: 0.85, blue: 0.45, alpha: 1.0)),
        ("Yellow", UIColor(red: 1.0, green: 0.85, blue: 0.25, alpha: 1.0)),
        ("Purple", UIColor(red: 0.75, green: 0.45, blue: 1.0, alpha: 1.0)),
        ("Orange", UIColor(red: 1.0, green: 0.65, blue: 0.25, alpha: 1.0))
    ]
    
    private var currentTarget: (name: String, color: UIColor)!
    private var score = 0
    private var round = 0
    private let maxRounds = 10
    
    private var successPlayer: AVAudioPlayer?
    private var errorPlayer: AVAudioPlayer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Vibrant gradient-like background start
        view.backgroundColor = UIColor(red: 0.98, green: 0.94, blue: 1.0, alpha: 1.0)
        setupScoreUI()
        setupAudio()
        setupUI()
        restartGame()
    }
    
    private func setupAudio() {
        if let successUrl = Bundle.main.url(forResource: "memorymatch", withExtension: "mp3") {
            successPlayer = try? AVAudioPlayer(contentsOf: successUrl)
            successPlayer?.prepareToPlay()
        }
        if let errorUrl = Bundle.main.url(forResource: "error", withExtension: "mp3") {
            errorPlayer = try? AVAudioPlayer(contentsOf: errorUrl)
            errorPlayer?.prepareToPlay()
        }
    }
    
    private func setupScoreUI() {
        scoreLabel.font = AppTheme.Fonts.rounded(ofSize: 22, weight: .bold)
        scoreLabel.textColor = .darkGray
        scoreLabel.textAlignment = .center
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scoreLabel)
        
        targetLabel.font = AppTheme.Fonts.rounded(ofSize: 42, weight: .black)
        targetLabel.textAlignment = .center
        targetLabel.translatesAutoresizingMaskIntoConstraints = false
        targetLabel.layer.shadowColor = UIColor.black.cgColor
        targetLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        targetLabel.layer.shadowOpacity = 0.1
        targetLabel.layer.shadowRadius = 4
        view.addSubview(targetLabel)
        
        colorsGrid.axis = .vertical
        colorsGrid.distribution = .fillEqually
        colorsGrid.spacing = 20
        colorsGrid.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(colorsGrid)
        
        NSLayoutConstraint.activate([
            scoreLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            scoreLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            targetLabel.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 30),
            targetLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            targetLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            colorsGrid.topAnchor.constraint(equalTo: targetLabel.bottomAnchor, constant: 40),
            colorsGrid.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            colorsGrid.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.9),
            colorsGrid.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupUI() {
        colorsGrid.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        // Create 3 rows of 2 buttons for a more balanced grid
        for row in 0..<3 {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fillEqually
            rowStack.spacing = 20
            
            for col in 0..<2 {
                let index = row * 2 + col
                if index >= colorData.count { break }
                let data = colorData[index]
                
                let btn = UIButton()
                btn.backgroundColor = data.color
                btn.layer.cornerRadius = 25
                btn.tag = index
                
                // Fancy styling
                btn.layer.borderWidth = 5
                btn.layer.borderColor = UIColor.white.cgColor
                btn.layer.shadowColor = data.color.cgColor
                btn.layer.shadowOffset = CGSize(width: 0, height: 6)
                btn.layer.shadowOpacity = 0.4
                btn.layer.shadowRadius = 8
                
                // INCREASED HEIGHT for easier tapping
                btn.heightAnchor.constraint(equalToConstant: 120).isActive = true
                
                btn.addTarget(self, action: #selector(colorTapped(_:)), for: .touchUpInside)
                rowStack.addArrangedSubview(btn)
            }
            colorsGrid.addArrangedSubview(rowStack)
        }
    }
    
    override func restartGame() {
        score = 0
        round = 0
        updateScore()
        nextRound()
    }
    
    private func updateScore() {
        scoreLabel.text = "Goal: \(round)/\(maxRounds) | Score: \(score)"
    }
    
    private func nextRound() {
        if round >= maxRounds {
            showCompletion(score: score)
            return
        }
        
        round += 1
        updateScore()
        currentTarget = colorData.randomElement()
        
        let attributedTitle = NSMutableAttributedString(string: "Tap ", attributes: [.foregroundColor: UIColor.darkGray])
        attributedTitle.append(NSAttributedString(string: currentTarget.name, attributes: [.foregroundColor: currentTarget.color]))
        attributedTitle.append(NSAttributedString(string: "!", attributes: [.foregroundColor: UIColor.darkGray]))
        
        targetLabel.attributedText = attributedTitle
        
        // Vibrant appearance animation
        targetLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5).rotated(by: -0.1)
        UIView.animate(withDuration: 0.6, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.targetLabel.transform = .identity
        }
    }
    
    @objc private func colorTapped(_ sender: UIButton) {
        if colorData[sender.tag].name == currentTarget.name {
            score += 10
            
            if let player = successPlayer {
                player.currentTime = 0
                player.play()
            }
            
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            
            // Success animation
            UIView.animate(withDuration: 0.2, animations: {
                sender.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
                sender.layer.shadowOpacity = 0.8
            }) { _ in
                UIView.animate(withDuration: 0.2) {
                    sender.transform = .identity
                    sender.layer.shadowOpacity = 0.4
                }
                self.nextRound()
            }
        } else {
            score = max(0, score - 5)
            updateScore()
            
            if let player = errorPlayer {
                player.currentTime = 0
                player.play()
            }
            
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            
            // Error shake
            let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
            animation.values = [-15, 15, -10, 10, -5, 5, 0]
            animation.duration = 0.4
            sender.layer.add(animation, forKey: "shake")
        }
    }
}

// MARK: - 3. Memory Game
final class MemoryGameViewController: BaseGameViewController {
    private let emojis = ["🐱", "🐶", "🐭", "🐹", "🐰", "🦊", "🐻", "🐼", "🦁", "🐯"]
    private var cards: [String] = []
    private var flippedIndices: [Int] = []
    private var matchedIndices: Set<Int> = []
    private var cardButtons: [UIButton] = []
    
    private let gridStack = UIStackView()
    private let statusLabel = UILabel()
    private var moves = 0
    private var matchPlayer: AVAudioPlayer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.Colors.pastelYellow
        setupStatusLabel()
        setupAudio()
        setupGrid()
        restartGame()
    }
    
    private func setupAudio() {
        guard let url = Bundle.main.url(forResource: "memorymatch", withExtension: "mp3") else { return }
        matchPlayer = try? AVAudioPlayer(contentsOf: url)
        matchPlayer?.prepareToPlay()
    }
    
    private func setupStatusLabel() {
        statusLabel.font = AppTheme.Fonts.rounded(ofSize: 22, weight: .bold)
        statusLabel.textColor = .darkGray
        statusLabel.textAlignment = .center
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)
        
        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupGrid() {
        gridStack.axis = .vertical
        gridStack.distribution = .fillEqually
        gridStack.spacing = 10
        gridStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gridStack)
        
        NSLayoutConstraint.activate([
            gridStack.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 30),
            gridStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            gridStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            gridStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -80)
        ])
    }
    
    override func restartGame() {
        moves = 0
        matchedIndices.removeAll()
        flippedIndices.removeAll()
        updateStatus()
        
        // Prepare Expert 4x5 grid (20 cards = 10 pairs)
        cards = (emojis + emojis).shuffled()
        
        // Rebuild UI
        gridStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        cardButtons.removeAll()
        
        let rows = 5
        let cols = 4
        
        for r in 0..<rows {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fillEqually
            rowStack.spacing = 10
            
            for c in 0..<cols {
                let index = r * cols + c
                let btn = UIButton()
                btn.backgroundColor = .white
                btn.layer.cornerRadius = 12
                btn.titleLabel?.font = .systemFont(ofSize: 40)
                btn.tag = index
                btn.layer.shadowColor = UIColor.black.cgColor
                btn.layer.shadowOffset = CGSize(width: 0, height: 2)
                btn.layer.shadowOpacity = 0.1
                btn.layer.shadowRadius = 4
                btn.addTarget(self, action: #selector(cardTapped(_:)), for: .touchUpInside)
                
                rowStack.addArrangedSubview(btn)
                cardButtons.append(btn)
            }
            gridStack.addArrangedSubview(rowStack)
        }
    }
    
    private func updateStatus() {
        statusLabel.text = "Moves: \(moves) | Matched: \(matchedIndices.count/2)/10"
    }
    
    @objc private func cardTapped(_ sender: UIButton) {
        let index = sender.tag
        
        // Ignore if already flipped, matched, or if 2 cards are already being shown
        if flippedIndices.contains(index) || matchedIndices.contains(index) || flippedIndices.count >= 2 {
            return
        }
        
        flipCard(at: index, show: true)
        flippedIndices.append(index)
        
        if flippedIndices.count == 2 {
            moves += 1
            updateStatus()
            checkMatch()
        }
    }
    
    private func flipCard(at index: Int, show boolShow: Bool) {
        let btn = cardButtons[index]
        
        UIView.transition(with: btn, duration: 0.3, options: .transitionFlipFromLeft, animations: {
            if boolShow {
                btn.setTitle(self.cards[index], for: .normal)
                btn.backgroundColor = .systemBackground
            } else {
                btn.setTitle("", for: .normal)
                btn.backgroundColor = .white
            }
        }, completion: nil)
    }
    
    private func checkMatch() {
        let first = flippedIndices[0]
        let second = flippedIndices[1]
        
        if cards[first] == cards[second] {
            // Match!
            matchedIndices.insert(first)
            matchedIndices.insert(second)
            flippedIndices.removeAll()
            
            // Play sound
            if let player = matchPlayer {
                if player.isPlaying { player.stop() }
                player.currentTime = 0
                player.play()
            }
            
            // Success feedback
            let gen = UINotificationFeedbackGenerator()
            gen.notificationOccurred(.success)
            
            UIView.animate(withDuration: 0.3, animations: {
                self.cardButtons[first].transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
                self.cardButtons[second].transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
            }) { _ in
                UIView.animate(withDuration: 0.3) {
                    self.cardButtons[first].transform = .identity
                    self.cardButtons[second].transform = .identity
                    self.cardButtons[first].alpha = 0.6
                    self.cardButtons[second].alpha = 0.6
                }
            }
            
            if matchedIndices.count == cards.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.showCompletion(score: 100 - self.moves)
                }
            }
        } else {
            // No match
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.flipCard(at: first, show: false)
                self.flipCard(at: second, show: false)
                self.flippedIndices.removeAll()
            }
        }
    }
}

// MARK: - 4. Shape Match
final class ShapeMatchViewController: BaseGameViewController {
    private let shapes: [(name: String, icon: String)] = [
        ("Circle", "circle.fill"),
        ("Square", "square.fill"),
        ("Triangle", "triangle.fill"),
        ("Heart", "heart.fill")
    ]
    
    private var shapeViews: [UIView] = []
    private var targetViews: [UIView] = []
    private var originalCenters: [CGPoint] = []
    private var matchedCount = 0
    private let scoreLabel = UILabel()
    
    private var successPlayer: AVAudioPlayer?
    private var errorPlayer: AVAudioPlayer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.Colors.pastelPurple
        setupScoreUI()
        setupAudio()
        setupUI()
    }
    
    private func setupAudio() {
        if let successUrl = Bundle.main.url(forResource: "memorymatch", withExtension: "mp3") {
            successPlayer = try? AVAudioPlayer(contentsOf: successUrl)
            successPlayer?.prepareToPlay()
        }
        if let errorUrl = Bundle.main.url(forResource: "error", withExtension: "mp3") {
            errorPlayer = try? AVAudioPlayer(contentsOf: errorUrl)
            errorPlayer?.prepareToPlay()
        }
    }
    
    private func setupScoreUI() {
        scoreLabel.text = "Match all shapes!"
        scoreLabel.font = AppTheme.Fonts.rounded(ofSize: 24, weight: .bold)
        scoreLabel.textColor = .white
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scoreLabel)
        
        NSLayoutConstraint.activate([
            scoreLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            scoreLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupUI() {
        for v in shapeViews { v.removeFromSuperview() }
        for v in targetViews { v.removeFromSuperview() }
        shapeViews.removeAll()
        targetViews.removeAll()
        originalCenters.removeAll()
        matchedCount = 0
        
        let shuffledShapes = shapes.shuffled()
        let targetXIndices = Array(0..<shuffledShapes.count).shuffled()
        let draggerXIndices = Array(0..<shuffledShapes.count).shuffled()
        
        let targetY = view.bounds.height * 0.35
        let shapeY = view.bounds.height * 0.75
        let spacing = view.bounds.width / CGFloat(shuffledShapes.count + 1)
        
        // 1. Setup Targets
        for (index, shape) in shuffledShapes.enumerated() {
            let target = UIImageView(image: UIImage(systemName: shape.icon))
            target.tintColor = .white.withAlphaComponent(0.3)
            target.frame = CGRect(x: 0, y: 0, width: 85, height: 85)
            target.center = CGPoint(x: spacing * CGFloat(targetXIndices[index] + 1), y: targetY)
            target.tag = index
            view.addSubview(target)
            targetViews.append(target)
        }
        
        // 2. Setup Draggers (shuffled again)
        for (index, shape) in shuffledShapes.enumerated() {
            let dragger = UIView(frame: CGRect(x: 0, y: 0, width: 85, height: 85))
            let img = UIImageView(image: UIImage(systemName: shape.icon))
            img.tintColor = AppTheme.Colors.accent
            img.frame = dragger.bounds
            dragger.addSubview(img)
            
            let startPoint = CGPoint(x: spacing * CGFloat(draggerXIndices[index] + 1), y: shapeY)
            dragger.center = startPoint
            dragger.tag = index
            originalCenters.append(startPoint)
            
            let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
            dragger.addGestureRecognizer(pan)
            view.addSubview(dragger)
            shapeViews.append(dragger)
        }
    }
    
    override func restartGame() {
        setupUI()
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let dragger = gesture.view else { return }
        
        if gesture.state == .began {
            view.bringSubviewToFront(dragger)
            UIView.animate(withDuration: 0.1) { dragger.transform = CGAffineTransform(scaleX: 1.1, y: 1.1) }
        }
        
        let translation = gesture.translation(in: view)
        dragger.center = CGPoint(x: dragger.center.x + translation.x, y: dragger.center.y + translation.y)
        gesture.setTranslation(.zero, in: view)
        
        if gesture.state == .ended {
            UIView.animate(withDuration: 0.1) { dragger.transform = .identity }
            
            let target = targetViews[dragger.tag]
            let distance = hypot(dragger.center.x - target.center.x, dragger.center.y - target.center.y)
            
            if distance < 60 {
                dragger.center = target.center
                dragger.isUserInteractionEnabled = false
                target.tintColor = AppTheme.Colors.accent.withAlphaComponent(0.8)
                matchedCount += 1
                
                // Play success sound
                if let player = successPlayer {
                    player.currentTime = 0
                    player.play()
                }
                
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                
                if matchedCount == shapes.count {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        self.showCompletion(score: 100)
                    }
                }
            } else {
                // Play error sound
                if let player = errorPlayer {
                    player.currentTime = 0
                    player.play()
                }
                
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                
                UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.2, options: .curveEaseOut) {
                    dragger.center = self.originalCenters[dragger.tag]
                }
            }
        }
    }
}
