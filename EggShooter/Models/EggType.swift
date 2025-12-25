//
//  EggType.swift
//  EggShooter
//

import Foundation
import SwiftUI

enum EggType: Int, CaseIterable {

    case egg1 = 1
    case egg2 = 2
    case egg3 = 3
    case egg4 = 4

    case eggLine = 5
    case eggBlow = 6
    case eggColor = 7

    var isBonus: Bool {
        return self == .eggLine || self == .eggBlow || self == .eggColor
    }

    var name: String {
        switch self {
        case .egg1: return "Green Egg"
        case .egg2: return "Yellow Egg"
        case .egg3: return "Purple Egg"
        case .egg4: return "Red Egg"
        case .eggLine: return "Line Egg"
        case .eggBlow: return "Bomb Egg"
        case .eggColor: return "Color Egg"
        }
    }

    var imageName: String {
        switch self {
        case .egg1: return "Egg1"
        case .egg2: return "Egg2"
        case .egg3: return "Egg3"
        case .egg4: return "Egg4"
        case .eggLine: return "EggLine"
        case .eggBlow: return "EggBlow"
        case .eggColor: return "EggColor"
        }
    }

    var color: Color {
        switch self {
        case .egg1: return .green
        case .egg2: return .yellow
        case .egg3: return .purple
        case .egg4: return .red
        case .eggLine: return .cyan
        case .eggBlow: return .orange
        case .eggColor: return .white
        }
    }

    var price: Int {
        switch self {
        case .egg1, .egg2, .egg3, .egg4:
            return 0
        case .eggLine:
            return 10
        case .eggBlow:
            return 20
        case .eggColor:
            return 30
        }
    }

    var description: String {
        switch self {
        case .egg1, .egg2, .egg3, .egg4:
            return "Basic egg"
        case .eggLine:
            return "Destroys all eggs in a line"
        case .eggBlow:
            return "Explodes in 2-egg radius"
        case .eggColor:
            return "Removes all eggs of the same color"
        }
    }

    static var basicEggs: [EggType] {
        return [.egg1, .egg2, .egg3, .egg4]
    }

    static var bonusEggs: [EggType] {
        return [.eggLine, .eggBlow, .eggColor]
    }
}
