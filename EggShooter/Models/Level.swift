//
//  Level.swift
//  EggShooter
//

import Foundation

struct Level: Identifiable, Hashable {
    let id: Int
    let number: Int
    var isUnlocked: Bool
    var bestScore: Int
    var shotsBeforeDrop: Int
    var targetScore: Int

    init(number: Int) {
        self.id = number
        self.number = number
        self.isUnlocked = UserDefaultsManager.shared.isLevelUnlocked(number)
        self.bestScore = UserDefaultsManager.shared.getScore(forLevel: number)

        switch number {
        case 1...3:
            self.shotsBeforeDrop = 10
        case 4...6:
            self.shotsBeforeDrop = 8
        case 7...9:
            self.shotsBeforeDrop = 6
        default:
            self.shotsBeforeDrop = 5
        }

        self.targetScore = 200 + (number * 100)
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Level, rhs: Level) -> Bool {
        lhs.id == rhs.id
    }
}
