//
//  MenuView.swift
//  EggShooter
//

import SwiftUI

struct MenuView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = MenuViewModel()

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

                    Spacer()

                    ZStack {
                        Image("PurpleField")
                            .resizable()
                            .scaledToFit()
                            .frame(width: w * 0.92)

                        VStack(spacing: h * 0.015) {
                            Image("MenuText")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.3)
                                .padding(.top, h * 0.035)

                            Spacer().frame(height: h * 0.015)

                            VStack(spacing: h * 0.012) {
                                Button(action: viewModel.onProfileTapped) {
                                    Image("ProfileButton")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.65)
                                }

                                Button(action: viewModel.onSettingsTapped) {
                                    Image("SettingsButton")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.65)
                                }

                                Button(action: viewModel.onLeaderboardTapped) {
                                    Image("LeaderboardButton")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.65)
                                }

                                Button(action: viewModel.onPrivacyTapped) {
                                    Image("PrivacyButton")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.65)
                                }

                                Button(action: viewModel.onTermsTapped) {
                                    Image("TermButton")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.65)
                                }
                            }

                            Spacer()
                        }
                        .padding(.bottom, h * 0.025)
                    }
                    .frame(height: h * 0.7)

                    Spacer()
                }
            }
            .ignoresSafeArea()
        }
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $viewModel.navigateToProfile) {
            ProfileView()
        }
        .navigationDestination(isPresented: $viewModel.navigateToSettings) {
            SettingsView()
        }
        .navigationDestination(isPresented: $viewModel.navigateToLeaderboard) {
            LeaderboardView()
        }
        .navigationDestination(isPresented: $viewModel.navigateToPrivacy) {
            PrivacyView()
        }
        .navigationDestination(isPresented: $viewModel.navigateToTerms) {
            TermsView()
        }
        .navigationDestination(isPresented: $viewModel.navigateToShop) {
            ShopView()
        }
        .onAppear {
            viewModel.loadCoins()
        }
    }
}

struct CoinCounter: View {
    let coins: Int
    var screenWidth: CGFloat = 390

    var body: some View {
        let width: CGFloat = screenWidth * 0.38
        let height: CGFloat = screenWidth * 0.1
        let coinSize: CGFloat = screenWidth * 0.14
        let fontSize: CGFloat = screenWidth * 0.05
        let cornerRadius: CGFloat = screenWidth * 0.05

        ZStack(alignment: .trailing) {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [Color.orange.opacity(0.9), Color.orange],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width, height: height)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(Color.red, lineWidth: 3)
                )
                .overlay(alignment: .leading) {
                    Text("\(coins)")
                        .font(.system(size: fontSize, weight: .bold))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                        .padding(.leading, screenWidth * 0.03)
                }

            Image("Coin")
                .resizable()
                .scaledToFit()
                .frame(width: coinSize, height: coinSize)
                .offset(x: screenWidth * 0.025)
        }
    }
}
