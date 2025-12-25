//
//  GameState.swift
//  EggShooter
//

import Foundation

enum GameStatus {
    case playing
    case paused
    case won
    case lost
}

struct GameState {
    var status: GameStatus = .playing
    var score: Int = 0
    var shotsRemaining: Int = 0
    var currentLevel: Int = 1
    var comboCount: Int = 0

    var isGameActive: Bool {
        return status == .playing
    }

    mutating func addScore(_ points: Int) {
        score += points
    }

    mutating func incrementCombo() {
        comboCount += 1
    }

    mutating func resetCombo() {
        comboCount = 0
    }

    mutating func useShot() {
        shotsRemaining -= 1
    }

    mutating func pause() {
        if status == .playing {
            status = .paused
        }
    }

    mutating func resume() {
        if status == .paused {
            status = .playing
        }
    }

    mutating func win() {
        status = .won
    }

    mutating func lose() {
        status = .lost
    }

    mutating func reset(level: Int, shots: Int) {
        status = .playing
        score = 0
        shotsRemaining = shots
        currentLevel = level
        comboCount = 0
    }
}
