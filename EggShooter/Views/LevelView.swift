//
//  LevelView.swift
//  EggShooter
//

import SwiftUI

struct LevelView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = LevelViewModel()

    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                Image("MenuBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(minWidth: w, minHeight: h + 100)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        Button(action: {
                            viewModel.onBackTapped()
                            dismiss()
                        }) {
                            Image("BackButton")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.15, height: w * 0.15)
                        }

                        Spacer()

                        Button(action: viewModel.onShopTapped) {
                            CoinCounter(coins: viewModel.coins, screenWidth: w)
                        }
                    }
                    .padding(.horizontal, w * 0.05)
                    .padding(.top, h * 0.06)

                    Spacer().frame(height: h * 0.025)

                    Image("ChangeLevelText")
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.7)
                        .padding(.bottom, h * 0.025)

                    VStack(spacing: w * 0.04) {
                        ForEach(0..<3, id: \.self) { row in
                            HStack(spacing: w * 0.04) {
                                ForEach(0..<3, id: \.self) { col in
                                    let levelNumber = row * 3 + col + 1
                                    if let level = viewModel.levels.first(where: { $0.number == levelNumber }) {
                                        LevelButton(level: level, screenWidth: w) {
                                            viewModel.onLevelTapped(level)
                                        }
                                    } else {
                                        Color.clear.frame(width: w * 0.25, height: w * 0.25)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, w * 0.08)

                    Spacer()
                }
            }
            .ignoresSafeArea()
        }
        .navigationBarBackButtonHidden(true)
        .navigationDestination(item: $viewModel.navigateToGame) { level in
            GameView(level: level)
        }
        .navigationDestination(isPresented: $viewModel.navigateToShop) {
            ShopView()
        }
        .onAppear {
            viewModel.loadLevels()
        }
    }
}

struct LevelButton: View {
    let level: Level
    var screenWidth: CGFloat = 390
    let action: () -> Void

    var body: some View {
        let size: CGFloat = screenWidth * 0.25

        Button(action: action) {
            ZStack {
                Image(level.isUnlocked ? "LevelButton" : "LockLevelButton")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)

                Image("Number\(level.number)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.4, height: size * 0.4)
                    .opacity(level.isUnlocked ? 1.0 : 0.5)
            }
        }
        .disabled(!level.isUnlocked)
    }
}
