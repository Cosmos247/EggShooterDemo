//
//  GameView.swift
//  EggShooter
//

import SwiftUI
import SpriteKit

struct GameView: View {
    let level: Level
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: GameViewModel

    init(level: Level) {
        self.level = level
        _viewModel = StateObject(wrappedValue: GameViewModel(level: level))
    }

    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                SpriteView(scene: createGameScene(size: geometry.size))
                    .id(viewModel.gameId)
                    .ignoresSafeArea()

                VStack {
                    HStack {
                        CoinCounter(coins: viewModel.coins, screenWidth: w)

                        Spacer()

                        VStack(spacing: 2) {
                            Text("GOAL: \(level.targetScore)")
                                .font(.system(size: w * 0.025, weight: .medium))
                                .foregroundColor(.yellow.opacity(0.9))
                            Text("\(viewModel.score)")
                                .font(.system(size: w * 0.05, weight: .bold))
                                .foregroundColor(viewModel.score >= level.targetScore ? .green : .white)
                        }
                        .frame(width: w * 0.25)
                        .padding(.vertical, h * 0.01)
                        .background(
                            RoundedRectangle(cornerRadius: w * 0.025)
                                .fill(Color.black.opacity(0.5))
                        )

                        Spacer()

                        Button(action: viewModel.onPauseTapped) {
                            Image("MenuButton")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.14, height: w * 0.14)
                        }
                    }
                    .padding(.horizontal, w * 0.05)
                    .padding(.top, h * 0.012)

                    Spacer()

                    HStack {
                        VStack(spacing: 2) {
                            Text("LEVEL")
                                .font(.system(size: w * 0.025, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            Text("\(level.number)")
                                .font(.system(size: w * 0.05, weight: .bold))
                                .foregroundColor(.yellow)
                        }
                        .frame(width: w * 0.15)
                        .padding(.vertical, h * 0.01)
                        .background(
                            RoundedRectangle(cornerRadius: w * 0.025)
                                .fill(Color.black.opacity(0.5))
                        )

                        Spacer()

                        VStack(spacing: 2) {
                            Text("SHOTS")
                                .font(.system(size: w * 0.025, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            Text("\(viewModel.shotsUntilDrop)")
                                .font(.system(size: w * 0.05, weight: .bold))
                                .foregroundColor(viewModel.shotsUntilDrop <= 2 ? .red : .white)
                        }
                        .frame(width: w * 0.15)
                        .padding(.vertical, h * 0.01)
                        .background(
                            RoundedRectangle(cornerRadius: w * 0.025)
                                .fill(Color.black.opacity(0.5))
                        )
                    }
                    .padding(.horizontal, w * 0.05)
                    .padding(.bottom, h * 0.025)
                }

                if viewModel.showPause {
                    PauseOverlay(
                        screenWidth: w,
                        onResume: viewModel.onResume,
                        onRestart: viewModel.onRestart,
                        onHome: {
                            viewModel.onHome()
                            dismiss()
                        }
                    )
                }

                if viewModel.showWin {
                    WinOverlay(
                        screenWidth: w,
                        score: viewModel.score,
                        level: level.number,
                        onNextLevel: {
                            viewModel.onNextLevel()
                            dismiss()
                        },
                        onRestart: viewModel.onRestart,
                        onHome: {
                            viewModel.onHome()
                            dismiss()
                        }
                    )
                }

                if viewModel.showLose {
                    LoseOverlay(
                        screenWidth: w,
                        score: viewModel.score,
                        level: level.number,
                        onRestart: viewModel.onRestart,
                        onHome: {
                            viewModel.onHome()
                            dismiss()
                        }
                    )
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.loadCoins()
        }
    }

    private func createGameScene(size: CGSize) -> GameScene {
        let scene = GameScene(level: level, size: size)
        scene.scaleMode = .resizeFill
        scene.gameDelegate = GameDelegateHandler(viewModel: viewModel)
        return scene
    }
}

class GameDelegateHandler: GameSceneDelegate {
    private weak var viewModel: GameViewModel?

    init(viewModel: GameViewModel) {
        self.viewModel = viewModel
    }

    func gameDidWin(score: Int) {
        DispatchQueue.main.async { [weak self] in
            self?.viewModel?.handleWin(finalScore: score)
        }
    }

    func gameDidLose(score: Int) {
        DispatchQueue.main.async { [weak self] in
            self?.viewModel?.handleLose(finalScore: score)
        }
    }

    func scoreDidUpdate(score: Int) {
        DispatchQueue.main.async { [weak self] in
            self?.viewModel?.updateScore(score)
        }
    }

    func shotsDidUpdate(shots: Int) {
        DispatchQueue.main.async { [weak self] in
            self?.viewModel?.updateShots(shots)
        }
    }
}

struct PauseOverlay: View {
    var screenWidth: CGFloat = 390
    let onResume: () -> Void
    let onRestart: () -> Void
    let onHome: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: screenWidth * 0.065) {
                Spacer()

                Image("PausedText")
                    .resizable()
                    .scaledToFit()
                    .frame(width: screenWidth * 0.7)

                HStack(spacing: screenWidth * 0.08) {
                    Button(action: onHome) {
                        Image("HomeText")
                            .resizable()
                            .scaledToFit()
                            .frame(height: screenWidth * 0.08)
                    }

                    Button(action: onRestart) {
                        Image("RestartText")
                            .resizable()
                            .scaledToFit()
                            .frame(height: screenWidth * 0.08)
                    }
                }
                .padding(.top, screenWidth * 0.05)

                Button(action: onResume) {
                    Image("ButtonBackground")
                        .resizable()
                        .scaledToFit()
                        .frame(width: screenWidth * 0.6)
                        .overlay(
                            Image("PlayText")
                                .resizable()
                                .scaledToFit()
                                .frame(width: screenWidth * 0.25)
                        )
                }
                .padding(.top, screenWidth * 0.05)

                Spacer()
            }
            .padding(screenWidth * 0.1)
        }
    }
}

struct WinOverlay: View {
    var screenWidth: CGFloat = 390
    let score: Int
    let level: Int
    let onNextLevel: () -> Void
    let onRestart: () -> Void
    let onHome: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: screenWidth * 0.05) {
                Spacer()

                Image("YouWinText")
                    .resizable()
                    .scaledToFit()
                    .frame(width: screenWidth * 0.8)

                ScoreRowView(labelImage: "ScoreText", value: score, screenWidth: screenWidth)

                ScoreRowView(labelImage: "BestText", value: UserDefaultsManager.shared.getScore(forLevel: level), screenWidth: screenWidth)

                HStack(spacing: screenWidth * 0.08) {
                    Button(action: onHome) {
                        Image("HomeText")
                            .resizable()
                            .scaledToFit()
                            .frame(height: screenWidth * 0.08)
                    }

                    Button(action: onRestart) {
                        Image("RestartText")
                            .resizable()
                            .scaledToFit()
                            .frame(height: screenWidth * 0.08)
                    }
                }
                .padding(.top, screenWidth * 0.025)

                if level < 9 {
                    Button(action: onNextLevel) {
                        Image("ButtonBackground")
                            .resizable()
                            .scaledToFit()
                            .frame(width: screenWidth * 0.6)
                            .overlay(
                                Image("NextText")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: screenWidth * 0.25)
                            )
                    }
                    .padding(.top, screenWidth * 0.025)
                }

                Spacer()
            }
            .padding(screenWidth * 0.08)
        }
    }
}

struct LoseOverlay: View {
    var screenWidth: CGFloat = 390
    let score: Int
    let level: Int
    let onRestart: () -> Void
    let onHome: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: screenWidth * 0.05) {
                Spacer()

                Image("YouLoseText")
                    .resizable()
                    .scaledToFit()
                    .frame(width: screenWidth * 0.8)

                ScoreRowView(labelImage: "ScoreText", value: score, screenWidth: screenWidth)

                ScoreRowView(labelImage: "BestText", value: UserDefaultsManager.shared.getScore(forLevel: level), screenWidth: screenWidth)

                HStack(spacing: screenWidth * 0.08) {
                    Button(action: onHome) {
                        Image("HomeText")
                            .resizable()
                            .scaledToFit()
                            .frame(height: screenWidth * 0.08)
                    }

                    Button(action: onRestart) {
                        Image("RestartText")
                            .resizable()
                            .scaledToFit()
                            .frame(height: screenWidth * 0.08)
                    }
                }
                .padding(.top, screenWidth * 0.025)

                Button(action: onRestart) {
                    Image("ButtonBackground")
                        .resizable()
                        .scaledToFit()
                        .frame(width: screenWidth * 0.6)
                        .overlay(
                            Image("TryAgainText")
                                .resizable()
                                .scaledToFit()
                                .frame(width: screenWidth * 0.3)
                        )
                }
                .padding(.top, screenWidth * 0.025)

                Spacer()
            }
            .padding(screenWidth * 0.08)
        }
    }
}

struct ScoreRowView: View {
    let labelImage: String
    let value: Int
    var screenWidth: CGFloat = 390

    var body: some View {
        Image("ScoreRow")
            .resizable()
            .scaledToFit()
            .frame(width: screenWidth * 0.7)
            .overlay(
                HStack {
                    Image(labelImage)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenWidth * 0.06)

                    Spacer()

                    Text(String(format: "%04d", value))
                        .font(.system(size: screenWidth * 0.05, weight: .heavy))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, screenWidth * 0.08)
            )
    }
}
