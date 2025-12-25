//
//  LevelViewModel.swift
//  EggShooter
//

import Foundation
import Combine

class LevelViewModel: ObservableObject {
    @Published var levels: [Level] = []
    @Published var coins: Int = 0
    @Published var navigateToGame: Level? = nil
    @Published var navigateToShop = false

    private let userDefaults: UserDefaultsManager

    init(userDefaults: UserDefaultsManager = .shared) {
        self.userDefaults = userDefaults
    }

    func loadLevels() {
        levels = (1...9).map { Level(number: $0) }
        coins = userDefaults.coins
    }

    func onBackTapped() {
        AudioManager.shared.vibrate(.light)
    }

    func onShopTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToShop = true
    }

    func onLevelTapped(_ level: Level) {
        AudioManager.shared.vibrate(.light)
        if level.isUnlocked {
            navigateToGame = level
        }
    }
}
