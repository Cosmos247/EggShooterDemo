//
//  UserDefaultManager.swift
//  EggShooter
//

import Foundation

class UserDefaultsManager {
    static let shared = UserDefaultsManager()

    private init() {}

    private enum Keys {
        static let soundEnabled = "soundEnabled"
        static let musicEnabled = "musicEnabled"
        static let notificationsEnabled = "notificationsEnabled"
        static let vibrationEnabled = "vibrationEnabled"
        static let playerName = "playerName"
        static let playerEmail = "playerEmail"
        static let selectedEggType = "selectedEggType"
        static let selectedAvatar = "selectedAvatar"
        static let coins = "coins"
        static let unlockedLevels = "unlockedLevels"
        static let levelScores = "levelScores"
        static let purchasedBonusEggs = "purchasedBonusEggs"
        static let leaderboardEntries = "leaderboardEntries"
    }

    var soundEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.soundEnabled) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.soundEnabled) }
    }

    var musicEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.musicEnabled) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.musicEnabled) }
    }

    var notificationsEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.notificationsEnabled) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.notificationsEnabled) }
    }

    var vibrationEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.vibrationEnabled) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.vibrationEnabled) }
    }

    var playerName: String {
        get { UserDefaults.standard.string(forKey: Keys.playerName) ?? "Player" }
        set { UserDefaults.standard.set(newValue, forKey: Keys.playerName) }
    }

    var playerEmail: String {
        get { UserDefaults.standard.string(forKey: Keys.playerEmail) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: Keys.playerEmail) }
    }

    var selectedEggType: Int {
        get { UserDefaults.standard.integer(forKey: Keys.selectedEggType) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.selectedEggType) }
    }

    var selectedAvatar: Int {
        get { UserDefaults.standard.integer(forKey: Keys.selectedAvatar) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.selectedAvatar) }
    }

    var coins: Int {
        get {
            let coins = UserDefaults.standard.integer(forKey: Keys.coins)
            if coins == 0 && !UserDefaults.standard.bool(forKey: "hasLaunchedBefore") {
                UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
                UserDefaults.standard.set(1000, forKey: Keys.coins)
                return 1000
            }
            return coins
        }
        set { UserDefaults.standard.set(newValue, forKey: Keys.coins) }
    }

    var unlockedLevels: [Int] {
        get { UserDefaults.standard.array(forKey: Keys.unlockedLevels) as? [Int] ?? [1] }
        set { UserDefaults.standard.set(newValue, forKey: Keys.unlockedLevels) }
    }

    func getScore(forLevel level: Int) -> Int {
        let scores = UserDefaults.standard.dictionary(forKey: Keys.levelScores) as? [String: Int] ?? [:]
        return scores["\(level)"] ?? 0
    }

    func setScore(_ score: Int, forLevel level: Int) {
        var scores = UserDefaults.standard.dictionary(forKey: Keys.levelScores) as? [String: Int] ?? [:]
        let currentBest = scores["\(level)"] ?? 0
        if score > currentBest {
            scores["\(level)"] = score
            UserDefaults.standard.set(scores, forKey: Keys.levelScores)
        }
    }

    var purchasedBonusEggs: [Int] {
        get { UserDefaults.standard.array(forKey: Keys.purchasedBonusEggs) as? [Int] ?? [] }
        set { UserDefaults.standard.set(newValue, forKey: Keys.purchasedBonusEggs) }
    }

    func purchaseBonusEgg(type: EggType) {
        guard type.isBonus else { return }
        var purchased = purchasedBonusEggs
        if !purchased.contains(type.rawValue) && coins >= type.price {
            purchased.append(type.rawValue)
            purchasedBonusEggs = purchased
            coins -= type.price
        }
    }

    func isBonusEggPurchased(type: EggType) -> Bool {
        return purchasedBonusEggs.contains(type.rawValue)
    }

    func canPurchase(eggType: EggType) -> Bool {
        return coins >= eggType.price && !isBonusEggPurchased(type: eggType)
    }

    func getAvailableBonusEggs() -> [EggType] {
        return purchasedBonusEggs.compactMap { EggType(rawValue: $0) }
    }

    func unlockLevel(_ level: Int) {
        var levels = unlockedLevels
        if !levels.contains(level) {
            levels.append(level)
            unlockedLevels = levels.sorted()
        }
    }

    func isLevelUnlocked(_ level: Int) -> Bool {
        return unlockedLevels.contains(level)
    }

    func addLeaderboardEntry(playerName: String, avatarIndex: Int, level: Int, score: Int) {
        guard score > 0 else { return }

        var entries = getLeaderboardEntries()

        if let existingIndex = entries.firstIndex(where: {
            $0["playerName"] as? String == playerName && $0["level"] as? Int == level
        }) {
            let existingScore = entries[existingIndex]["score"] as? Int ?? 0
            if score > existingScore {
                entries[existingIndex] = [
                    "playerName": playerName,
                    "avatarIndex": avatarIndex,
                    "level": level,
                    "score": score
                ]
                UserDefaults.standard.set(entries, forKey: Keys.leaderboardEntries)
            }
        } else {
            entries.append([
                "playerName": playerName,
                "avatarIndex": avatarIndex,
                "level": level,
                "score": score
            ])
            UserDefaults.standard.set(entries, forKey: Keys.leaderboardEntries)
        }
    }

    func getLeaderboardEntries() -> [[String: Any]] {
        return UserDefaults.standard.array(forKey: Keys.leaderboardEntries) as? [[String: Any]] ?? []
    }
}
