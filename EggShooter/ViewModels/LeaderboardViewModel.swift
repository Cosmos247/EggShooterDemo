//
//  LeaderboardViewModel.swift
//  EggShooter
//

import Foundation
import Combine

class LeaderboardViewModel: ObservableObject {
    @Published var leaderboardData: [LeaderboardEntry] = []

    let avatarImages = ["Chicken1", "Chicken2"]

    private let userDefaults: UserDefaultsManager

    init(userDefaults: UserDefaultsManager = .shared) {
        self.userDefaults = userDefaults
    }

    func loadLeaderboard() {
        let currentPlayerName = userDefaults.playerName
        let storedEntries = userDefaults.getLeaderboardEntries()
        var entries: [LeaderboardEntry] = []

        for storedEntry in storedEntries {
            guard let playerName = storedEntry["playerName"] as? String,
                  let level = storedEntry["level"] as? Int,
                  let score = storedEntry["score"] as? Int,
                  let avatarIndex = storedEntry["avatarIndex"] as? Int else {
                continue
            }

            if score > 0 {
                entries.append(LeaderboardEntry(
                    rank: 0,
                    username: "\(playerName) - Lvl \(level)",
                    score: score,
                    avatarIndex: avatarIndex,
                    isCurrentPlayer: playerName == currentPlayerName
                ))
            }
        }

        entries.sort { $0.score > $1.score }

        for (index, _) in entries.enumerated() {
            entries[index] = LeaderboardEntry(
                rank: index + 1,
                username: entries[index].username,
                score: entries[index].score,
                avatarIndex: entries[index].avatarIndex,
                isCurrentPlayer: entries[index].isCurrentPlayer
            )
        }

        leaderboardData = entries
    }

    func onBackTapped() {
        AudioManager.shared.vibrate(.light)
    }
}
