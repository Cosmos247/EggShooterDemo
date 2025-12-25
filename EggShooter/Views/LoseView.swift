//
//  LoseView.swift
//  EggShooter
//

import SwiftUI

struct LoseView: View {
    let score: Int
    let level: Int
    let onRestart: () -> Void
    let onHome: () -> Void

    var body: some View {
        LoseOverlay(
            score: score,
            level: level,
            onRestart: onRestart,
            onHome: onHome
        )
    }
}
