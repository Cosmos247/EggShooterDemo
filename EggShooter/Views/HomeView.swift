//
//  HomeView.swift
//  EggShooter
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                Image("MenuBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()

                VStack(spacing: 0) {
                    HStack {
                        Button(action: viewModel.onInfoTapped) {
                            Image("InfoButton")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.12, height: w * 0.12)
                        }

                        Spacer()

                        Button(action: viewModel.onShopTapped) {
                            CoinCounter(coins: viewModel.coins, screenWidth: w)
                        }

                        Spacer().frame(width: w * 0.02)

                        Button(action: viewModel.onMenuTapped) {
                            Image("MenuButton")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.12, height: w * 0.12)
                        }
                    }
                    .padding(.horizontal, w * 0.04)
                    .padding(.top, h * 0.02)

                    Spacer()

                    Image("Chicken1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.6)

                    Spacer()

                    Button(action: viewModel.onPlayTapped) {
                        Image("ButtonBackground")
                            .resizable()
                            .scaledToFit()
                            .frame(width: w * 0.5)
                            .overlay(
                                Image("PlayText")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: w * 0.22)
                            )
                    }
                    .padding(.bottom, h * 0.04)
                }
            }
            .navigationDestination(isPresented: $viewModel.navigateToInfo) {
                HowToPlayView()
            }
            .navigationDestination(isPresented: $viewModel.navigateToMenu) {
                MenuView()
            }
            .navigationDestination(isPresented: $viewModel.navigateToLevels) {
                LevelView()
            }
            .navigationDestination(isPresented: $viewModel.navigateToShop) {
                ShopView()
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.loadCoins()
        }
    }
}
