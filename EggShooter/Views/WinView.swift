//
//  WinView.swift
//  EggShooter
//

import SwiftUI

struct WinView: View {
    let score: Int
    let levelNumber: Int
    let onNextLevel: () -> Void
    let onRestart: () -> Void
    let onHome: () -> Void

    var body: some View {
        WinOverlay(
            score: score,
            level: levelNumber,
            onNextLevel: onNextLevel,
            onRestart: onRestart,
            onHome: onHome
        )
    }
}
