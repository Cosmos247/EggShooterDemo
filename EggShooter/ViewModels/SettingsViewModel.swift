//
//  SettingsViewModel.swift
//  EggShooter
//

import Foundation
import Combine

class SettingsViewModel: ObservableObject {
    @Published var soundEnabled: Bool = true
    @Published var notificationsEnabled: Bool = true
    @Published var vibrationEnabled: Bool = true

    private let userDefaults: UserDefaultsManager

    init(userDefaults: UserDefaultsManager = .shared) {
        self.userDefaults = userDefaults
        loadSettings()
    }

    func loadSettings() {
        soundEnabled = userDefaults.soundEnabled
        notificationsEnabled = userDefaults.notificationsEnabled
        vibrationEnabled = userDefaults.vibrationEnabled
    }

    func saveSettings() {
        let wasSoundEnabled = userDefaults.soundEnabled

        userDefaults.soundEnabled = soundEnabled
        userDefaults.notificationsEnabled = notificationsEnabled
        userDefaults.vibrationEnabled = vibrationEnabled

        if wasSoundEnabled && !soundEnabled {
            AudioManager.shared.stopBackgroundMusic()
        }
    }

    func onBackTapped() {
        AudioManager.shared.vibrate(.light)
    }

    func onSaveTapped(completion: @escaping () -> Void) {
        AudioManager.shared.vibrate(.light)
        saveSettings()
        completion()
    }
}
