//
//  PlayerProfile.swift
//  EggShooter
//

import Foundation

struct PlayerProfile {
    var name: String
    var avatarIndex: Int
    var totalCoins: Int
    var unlockedLevels: [Int]
    var levelScores: [Int: Int]
    var purchasedBonusEggs: [EggType]

    init() {
        self.name = UserDefaultsManager.shared.playerName
        self.avatarIndex = UserDefaultsManager.shared.selectedAvatar
        self.totalCoins = UserDefaultsManager.shared.coins
        self.unlockedLevels = UserDefaultsManager.shared.unlockedLevels
        self.levelScores = [:]
        self.purchasedBonusEggs = UserDefaultsManager.shared.getAvailableBonusEggs()

        for level in 1...9 {
            let score = UserDefaultsManager.shared.getScore(forLevel: level)
            if score > 0 {
                levelScores[level] = score
            }
        }
    }

    var bestScore: Int {
        return levelScores.values.max() ?? 0
    }

    var totalScore: Int {
        return levelScores.values.reduce(0, +)
    }

    var completedLevelsCount: Int {
        return levelScores.count
    }

    func hasCompletedLevel(_ level: Int) -> Bool {
        return levelScores[level] != nil && levelScores[level]! > 0
    }

    func isLevelUnlocked(_ level: Int) -> Bool {
        return unlockedLevels.contains(level)
    }

    func hasBonusEgg(_ type: EggType) -> Bool {
        return purchasedBonusEggs.contains(type)
    }
}
