//
//  ProfileViewModel.swift
//  EggShooter
//

import Foundation
import Combine

class ProfileViewModel: ObservableObject {
    @Published var playerName: String = ""
    @Published var playerEmail: String = ""
    @Published var selectedAvatar: Int = 0
    @Published var showingSaveConfirmation = false
    @Published var isEditingName = false
    @Published var isEditingEmail = false

    let avatarImages = ["Chicken1", "Chicken2"]

    private let userDefaults: UserDefaultsManager

    init(userDefaults: UserDefaultsManager = .shared) {
        self.userDefaults = userDefaults
    }

    func loadProfile() {
        playerName = userDefaults.playerName
        playerEmail = userDefaults.playerEmail
        selectedAvatar = userDefaults.selectedAvatar
    }

    func saveProfile(completion: @escaping () -> Void) {
        userDefaults.playerName = playerName.isEmpty ? "Player" : playerName
        userDefaults.playerEmail = playerEmail
        userDefaults.selectedAvatar = selectedAvatar

        showingSaveConfirmation = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.showingSaveConfirmation = false
            completion()
        }
    }

    func onBackTapped() {
        AudioManager.shared.vibrate(.light)
    }

    func onAvatarTapped() {
        AudioManager.shared.vibrate(.light)
        selectedAvatar = (selectedAvatar + 1) % avatarImages.count
    }

    func onSaveTapped(completion: @escaping () -> Void) {
        AudioManager.shared.vibrate(.light)
        saveProfile(completion: completion)
    }
}
