//
//  HomeViewModel.swift
//  EggShooter
//

import Foundation
import Combine

class HomeViewModel: ObservableObject {
    @Published var coins: Int = 0
    @Published var navigateToInfo = false
    @Published var navigateToMenu = false
    @Published var navigateToLevels = false
    @Published var navigateToShop = false

    private let userDefaults: UserDefaultsManager

    init(userDefaults: UserDefaultsManager = .shared) {
        self.userDefaults = userDefaults
        loadCoins()
    }

    func loadCoins() {
        coins = userDefaults.coins
    }

    func onInfoTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToInfo = true
    }

    func onShopTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToShop = true
    }

    func onMenuTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToMenu = true
    }

    func onPlayTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToLevels = true
    }
}
