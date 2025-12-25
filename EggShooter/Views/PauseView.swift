//
//  PauseView.swift
//  EggShooter
//

import SwiftUI

struct PauseView: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onHome: () -> Void

    var body: some View {
        PauseOverlay(
            onResume: onResume,
            onRestart: onRestart,
            onHome: onHome
        )
    }
}
