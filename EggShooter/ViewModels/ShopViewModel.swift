//
//  ShopViewModel.swift
//  EggShooter
//

import Foundation
import Combine

class ShopViewModel: ObservableObject {
    @Published var coins: Int = 0
    @Published var purchasedEggs: [Int] = []
    @Published var showPurchaseAlert = false
    @Published var alertMessage = ""
    @Published var isAlertSuccess = false

    private let userDefaults: UserDefaultsManager

    init(userDefaults: UserDefaultsManager = .shared) {
        self.userDefaults = userDefaults
    }

    func loadShopData() {
        coins = userDefaults.coins
        purchasedEggs = userDefaults.purchasedBonusEggs
    }

    func isPurchased(_ eggType: EggType) -> Bool {
        purchasedEggs.contains(eggType.rawValue)
    }

    func canAfford(_ eggType: EggType) -> Bool {
        coins >= eggType.price
    }

    func purchaseEgg(_ eggType: EggType) {
        AudioManager.shared.vibrate(.light)

        if purchasedEggs.contains(eggType.rawValue) {
            alertMessage = "Already Owned!"
            isAlertSuccess = false
            showAlert()
            return
        }

        if coins < eggType.price {
            alertMessage = "Not Enough Coins!"
            isAlertSuccess = false
            AudioManager.shared.vibrate(.error)
            showAlert()
            return
        }

        userDefaults.purchaseBonusEgg(type: eggType)
        coins = userDefaults.coins
        purchasedEggs = userDefaults.purchasedBonusEggs
        alertMessage = "Purchase Success!"
        isAlertSuccess = true
        AudioManager.shared.vibrate(.success)
        showAlert()
    }

    private func showAlert() {
        showPurchaseAlert = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.showPurchaseAlert = false
        }
    }

    func onBackTapped() {
        AudioManager.shared.vibrate(.light)
    }
}
