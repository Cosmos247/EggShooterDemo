//
//  AudioManager.swift
//  EggShooter
//

import AVFoundation
import UIKit

class AudioManager {
    static let shared = AudioManager()

    private var soundPlayers: [String: AVAudioPlayer] = [:]
    private var backgroundMusicPlayer: AVAudioPlayer?

    private init() {
        setupAudioSession()
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }

    func playSound(_ sound: SoundEffect) {
        guard UserDefaultsManager.shared.soundEnabled else { return }

        switch sound {
        case .shoot:
            playSystemSound(1104)
        case .pop:
            playSystemSound(1306)
        case .match:
            playSystemSound(1057)
        case .win:
            playSystemSound(1025)
        case .lose:
            playSystemSound(1073)
        case .buttonTap:
            playSystemSound(1104)
        case .coinCollect:
            playSystemSound(1057)
        }
    }

    private func playSystemSound(_ soundID: SystemSoundID) {
        AudioServicesPlaySystemSound(soundID)
    }

    func vibrate(_ type: VibrationType) {
        guard UserDefaultsManager.shared.vibrationEnabled else { return }

        switch type {
        case .light:
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        case .medium:
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        case .heavy:
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.impactOccurred()
        case .success:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        case .error:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        case .warning:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.warning)
        }
    }

    func playBackgroundMusic() {
        guard UserDefaultsManager.shared.soundEnabled else { return }

        if backgroundMusicPlayer?.isPlaying == true { return }

        guard let url = Bundle.main.url(forResource: "Lance-Conrad-Instrumental", withExtension: "mp3") else {
            print("Background music file not found")
            return
        }

        do {
            backgroundMusicPlayer = try AVAudioPlayer(contentsOf: url)
            backgroundMusicPlayer?.numberOfLoops = -1
            backgroundMusicPlayer?.volume = 0.5
            backgroundMusicPlayer?.prepareToPlay()
            backgroundMusicPlayer?.play()
        } catch {
            print("Failed to play background music: \(error)")
        }
    }

    func stopBackgroundMusic() {
        backgroundMusicPlayer?.stop()
        backgroundMusicPlayer = nil
    }

    func pauseBackgroundMusic() {
        backgroundMusicPlayer?.pause()
    }

    func resumeBackgroundMusic() {
        guard UserDefaultsManager.shared.soundEnabled else { return }
        backgroundMusicPlayer?.play()
    }

    var isPlayingBackgroundMusic: Bool {
        return backgroundMusicPlayer?.isPlaying ?? false
    }
}

enum SoundEffect {
    case shoot
    case pop
    case match
    case win
    case lose
    case buttonTap
    case coinCollect
}

enum VibrationType {
    case light
    case medium
    case heavy
    case success
    case error
    case warning
}
