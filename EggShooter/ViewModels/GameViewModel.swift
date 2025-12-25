//
//  GameViewModel.swift
//  EggShooter
//

import Foundation
import Combine

class GameViewModel: ObservableObject {
    @Published var score: Int = 0
    @Published var shotsUntilDrop: Int = 0
    @Published var coins: Int = 0
    @Published var showPause = false
    @Published var showWin = false
    @Published var showLose = false
    @Published var gameId = UUID()

    let level: Level

    private let userDefaults: UserDefaultsManager

    init(level: Level, userDefaults: UserDefaultsManager = .shared) {
        self.level = level
        self.userDefaults = userDefaults
        self.shotsUntilDrop = level.shotsBeforeDrop
        loadCoins()
    }

    func loadCoins() {
        coins = userDefaults.coins
    }

    func updateScore(_ newScore: Int) {
        score = newScore
    }

    func updateShots(_ shots: Int) {
        shotsUntilDrop = shots
    }

    func handleWin(finalScore: Int) {
        score = finalScore
        loadCoins()
        AudioManager.shared.pauseBackgroundMusic()
        showWin = true
    }

    func handleLose(finalScore: Int) {
        score = finalScore
        loadCoins()
        AudioManager.shared.pauseBackgroundMusic()
        showLose = true
    }

    func onPauseTapped() {
        AudioManager.shared.vibrate(.light)
        AudioManager.shared.pauseBackgroundMusic()
        showPause = true
    }

    func onResume() {
        AudioManager.shared.vibrate(.light)
        AudioManager.shared.resumeBackgroundMusic()
        showPause = false
    }

    func onRestart() {
        AudioManager.shared.vibrate(.light)
        showPause = false
        showWin = false
        showLose = false
        score = 0
        shotsUntilDrop = level.shotsBeforeDrop
        loadCoins()
        gameId = UUID()
    }

    func onHome() {
        AudioManager.shared.vibrate(.light)
        AudioManager.shared.stopBackgroundMusic()
    }

    func onNextLevel() {
        AudioManager.shared.vibrate(.light)
        AudioManager.shared.stopBackgroundMusic()
    }

    func getBestScore() -> Int {
        userDefaults.getScore(forLevel: level.number)
    }
}
