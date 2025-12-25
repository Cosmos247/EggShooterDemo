//
//  MenuViewModel.swift
//  EggShooter
//

import Foundation
import Combine

class MenuViewModel: ObservableObject {
    @Published var coins: Int = 0
    @Published var navigateToProfile = false
    @Published var navigateToSettings = false
    @Published var navigateToLeaderboard = false
    @Published var navigateToPrivacy = false
    @Published var navigateToTerms = false
    @Published var navigateToShop = false

    private let userDefaults: UserDefaultsManager

    init(userDefaults: UserDefaultsManager = .shared) {
        self.userDefaults = userDefaults
        loadCoins()
    }

    func loadCoins() {
        coins = userDefaults.coins
    }

    func onBackTapped() {
        AudioManager.shared.vibrate(.light)
    }

    func onShopTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToShop = true
    }

    func onProfileTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToProfile = true
    }

    func onSettingsTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToSettings = true
    }

    func onLeaderboardTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToLeaderboard = true
    }

    func onPrivacyTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToPrivacy = true
    }

    func onTermsTapped() {
        AudioManager.shared.vibrate(.light)
        navigateToTerms = true
    }
}
