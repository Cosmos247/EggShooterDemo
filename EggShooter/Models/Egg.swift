//
//  Egg.swift
//  EggShooter
//

import Foundation

struct Egg: Identifiable {
    let id = UUID()
    let type: EggType
    var gridPosition: GridPosition?

    init(type: EggType) {
        self.type = type
        self.gridPosition = nil
    }

    var isBasic: Bool {
        return !type.isBonus
    }
}

struct GridPosition: Equatable {
    let row: Int
    let col: Int
}
