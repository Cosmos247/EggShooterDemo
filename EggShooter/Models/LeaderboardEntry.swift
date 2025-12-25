//
//  LeaderboardEntry.swift
//  EggShooter
//

import Foundation

struct LeaderboardEntry: Identifiable {
    let id = UUID()
    let rank: Int
    let username: String
    let score: Int
    let avatarIndex: Int
    let isCurrentPlayer: Bool
}

extension LeaderboardEntry {
    static func generateMockData(currentPlayerName: String, currentPlayerScore: Int) -> [LeaderboardEntry] {
        var entries: [LeaderboardEntry] = [
            LeaderboardEntry(rank: 1, username: "User1", score: 8500, avatarIndex: 0, isCurrentPlayer: false),
            LeaderboardEntry(rank: 2, username: "User2", score: 6200, avatarIndex: 1, isCurrentPlayer: false),
            LeaderboardEntry(rank: 3, username: "User3", score: 4100, avatarIndex: 2, isCurrentPlayer: false),
        ]

        if currentPlayerScore > 0 {
            entries.append(
                LeaderboardEntry(
                    rank: entries.count + 1,
                    username: currentPlayerName,
                    score: currentPlayerScore,
                    avatarIndex: UserDefaultsManager.shared.selectedAvatar,
                    isCurrentPlayer: true
                )
            )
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

        return entries
    }
}
