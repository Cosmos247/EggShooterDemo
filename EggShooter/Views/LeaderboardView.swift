//
//  LeaderboardView.swift
//  EggShooter
//

import SwiftUI

struct LeaderboardView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = LeaderboardViewModel()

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
                    }
                    .padding(.horizontal, w * 0.05)
                    .padding(.top, h * 0.06)

                    Spacer().frame(height: h * 0.02)

                    ZStack {
                        Image("PurpleField")
                            .resizable()
                            .frame(width: w * 0.88, height: h * 0.7)

                        VStack(spacing: h * 0.015) {
                            Image("LeaderboardText")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.45)
                                .padding(.top, h * 0.025)

                            ScrollView {
                                VStack(spacing: h * 0.01) {
                                    ForEach(viewModel.leaderboardData) { entry in
                                        LeaderboardRow(entry: entry, avatarImages: viewModel.avatarImages, screenWidth: w)
                                    }
                                }
                                .padding(.horizontal, w * 0.04)
                                .padding(.top, h * 0.012)
                            }
                            .frame(height: h * 0.55)
                        }
                    }
                    .frame(height: h * 0.7)

                    Spacer()
                }
            }
            .ignoresSafeArea()
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.loadLeaderboard()
        }
    }
}

struct LeaderboardRow: View {
    let entry: LeaderboardEntry
    let avatarImages: [String]
    var screenWidth: CGFloat = 390

    var body: some View {
        let avatarSize: CGFloat = screenWidth * 0.14
        let avatarImageSize: CGFloat = screenWidth * 0.1
        let fieldWidth: CGFloat = screenWidth * 0.6
        let fieldHeight: CGFloat = screenWidth * 0.13

        HStack(spacing: 0) {
            ZStack {
                Image("LevelButton")
                    .resizable()
                    .scaledToFit()
                    .frame(width: avatarSize, height: avatarSize)

                Image(avatarImages[entry.avatarIndex % avatarImages.count])
                    .resizable()
                    .scaledToFit()
                    .frame(width: avatarImageSize, height: avatarImageSize)
            }

            Image("LeaderboardField")
                .resizable()
                .scaledToFit()
                .frame(width: fieldWidth, height: fieldHeight)
                .overlay(
                    HStack {
                        Text(entry.username)
                            .font(.system(size: screenWidth * 0.035, weight: .semibold))
                            .foregroundColor(entry.isCurrentPlayer ? .yellow : .white)
                            .lineLimit(1)

                        Spacer()

                        Text("\(entry.score)")
                            .font(.system(size: screenWidth * 0.04, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, screenWidth * 0.04)
                )
        }
        .frame(height: avatarSize)
    }
}
